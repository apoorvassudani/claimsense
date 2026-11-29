"""End-to-end verification: extract (AI) -> build graph -> deterministic rules -> risk score.
One trace ID covers the whole request."""
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import settings
from ..models import Claim, Claimant, Document, Extraction, Finding, Policy, TraceEvent
from ..observability import StageRecorder, current_trace_id, log_event, tracer
from . import policy_rag
from .extraction import extract_document
from .graph import build_claim_graph, linked_claims, norm
from .reviewer_summary import summarize_claim
from . import guardrails, notify, rule_config
from .rules import ClaimContext, _code, evaluate, score


def _latest_valid(db: Session, document_id: int) -> Extraction | None:
    return db.scalar(select(Extraction).where(Extraction.document_id == document_id, Extraction.is_valid)
                     .order_by(Extraction.extraction_id.desc()).limit(1))


def _valid_extractions(db: Session, claim: Claim, skip: set[int] = frozenset()) -> list[Extraction]:
    """Latest valid extraction per document; documents the guard quarantined are left out (PIG-03)."""
    return [e for d in claim.documents if d.document_id not in skip and (e := _latest_valid(db, d.document_id))]


def process_claim(db: Session, claim: Claim, summarize: bool = True, notify_alerts: bool = True) -> dict:
    with tracer.start_as_current_span("claim.process") as span:
        span.set_attribute("claimsense.claim_id", claim.claim_id)
        trace_id = current_trace_id()
        status_before = claim.status
        runs = []
        rec = StageRecorder(trace_id)
        injections = []
        for doc in claim.documents:
            found = guardrails.scan(doc.text_content)
            if found:  # PIG-03: never send a document that tries to instruct the AI to the model
                with rec.stage("guard.input"):
                    rec.outcome = "BLOCKED"
                    log_event("guard_blocked", trace_id=trace_id, claim_id=claim.claim_id,
                              document_id=doc.document_id, categories=guardrails.categories(found))
                injections.append({"document": doc.filename, "document_id": doc.document_id,
                                   "categories": guardrails.categories(found), "excerpt": found[0].excerpt})
                continue
            if _latest_valid(db, doc.document_id) is None:
                runs.append(extract_document(db, claim, doc, trace_id))
        db.refresh(claim)

        with rec.stage("graph.build"):
            quarantined = {i["document_id"] for i in injections}
            exts = _valid_extractions(db, claim, quarantined)
            build_claim_graph(db, claim, exts)
        with rec.stage("rules.evaluate"):
            fields = [dict(e.fields, _scanned=bool(e.document.ocr_engine)) for e in exts]
            hashes = [d.sha256 for d in claim.documents]
            dup_docs = db.scalars(select(Claim.claim_number).join(Document)
                                  .where(Document.sha256.in_(hashes), Claim.claim_id != claim.claim_id)).all()
            dup_inv = set()
            mine = {(norm("PROVIDER", f.get("provider_name") or ""), (f.get("invoice_number") or "").strip().lower())
                    for f in fields if f.get("invoice_number")}
            if mine:
                for other in db.scalars(select(Extraction).join(Document)
                                        .where(Document.claim_id != claim.claim_id, Extraction.is_valid)):
                    of = other.fields
                    key = (norm("PROVIDER", of.get("provider_name") or ""), (of.get("invoice_number") or "").strip().lower())
                    if of.get("invoice_number") and key in mine:
                        dup_inv.add(other.document.claim.claim_number)
            links = {}
            for ident, numbers in linked_claims(db, claim).items():
                rows = db.execute(select(Claim.claim_number, Claimant.claimant_code, Claim.incident_date)
                                  .join(Claimant, Claimant.claimant_id == Claim.claimant_id)
                                  .where(Claim.claim_number.in_(numbers))).all()
                links[ident] = [{"claim_number": n, "claimant_code": cc, "incident_date": d} for n, cc, d in rows]
            ctx = ClaimContext(
                claim_number=claim.claim_number, claim_type=claim.claim_type,
                policy_number=claim.policy.policy_number, policy_start=claim.policy.start_date,
                policy_end=claim.policy.end_date, sum_insured=float(claim.policy.sum_insured),
                claimant_name=claim.claimant.full_name, incident_date=claim.incident_date,
                reported_date=claim.reported_date, claimed_amount=float(claim.claimed_amount),
                doc_types={d.doc_type for d in claim.documents}, extractions=fields,
                duplicate_docs=sorted(set(dup_docs)), duplicate_invoices=sorted(dup_inv),
                claimant_code=claim.claimant.claimant_code, links=links,
                known_policies={_code(p) for p in db.scalars(select(Policy.policy_number))},
                known_people=list(db.scalars(select(Claimant.full_name))),
                injections=[{k: v for k, v in i.items() if k != "document_id"} for i in injections])
            rule_set = rule_config.active(db)
            hits = evaluate(ctx, rule_set.settings)
        rag_mode, rag_error, clauses_by_rule = "none", None, {}
        if hits:
            try:
                with rec.stage("rag.retrieve"):
                    for h in hits:
                        top, rag_mode = policy_rag.clauses_for_rule(h.rule_code, claim.claim_type, k=3)
                        clauses_by_rule[h.rule_code] = top
                        if top:  # best clause is shown under the flag; all three go to the briefing
                            h.evidence = {**h.evidence, "policy_clause": top[0]}
            except Exception as exc:  # retrieval is evidence only: never block the rules or the score
                rag_error = getattr(exc, "category", type(exc).__name__)
                clauses_by_rule = {}
        with rec.stage("db.save_findings"):
            claim.findings.clear()
            for h in hits:
                claim.findings.append(Finding(rule_code=h.rule_code, severity=h.severity,
                                              message=h.message, evidence=h.evidence))
            claim.risk_score, claim.risk_level = score(hits, rule_set.settings)
            claim.rule_set_version = rule_set.version
            claim.status = "VALIDATED" if claim.risk_level == "LOW" else "NEEDS_REVIEW"
        for ev in rec.events:
            db.add(TraceEvent(**ev))
        db.commit()
        if summarize and hits:
            finding_dicts = [{"rule_code": h.rule_code, "severity": h.severity, "message": h.message,
                              "evidence": h.evidence} for h in hits]
            summary_run = summarize_claim(db, claim, finding_dicts, clauses_by_rule, trace_id)
            if summary_run:
                runs.append(summary_run)
        try:  # emails are best effort and never affect the claim
            if notify_alerts and claim.status == "NEEDS_REVIEW" and status_before != "NEEDS_REVIEW":
                notify.review_alert(db, claim)
            if any(r.status == "FAILED" or (r.latency_ms or 0) > settings.slow_call_ms for r in runs):
                notify.ai_alert_check(db)
        except Exception as exc:
            log_event("notify_error", error=type(exc).__name__)
        log_event("claim_processed", trace_id=trace_id, claim_id=claim.claim_id, risk_score=claim.risk_score,
                  risk_level=claim.risk_level, findings=len(hits), failed_runs=sum(r.status == "FAILED" for r in runs),
                  retrieval_mode=rag_mode, retrieval_error=rag_error)
        return {
            "claim_id": claim.claim_id, "trace_id": trace_id, "risk_score": claim.risk_score,
            "risk_level": claim.risk_level, "status": claim.status,
            "runs": [{"run_id": r.run_id, "task": r.task, "document_id": r.document_id, "status": r.status,
                      "error_type": r.error_type, "latency_ms": r.latency_ms} for r in runs],
            "findings": [{"rule_code": h.rule_code, "severity": h.severity, "message": h.message,
                          "evidence": h.evidence} for h in hits],
            "missing_extractions": len(claim.documents) - len(exts),
        }
