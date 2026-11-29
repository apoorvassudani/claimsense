import hashlib
from pydantic import BaseModel, EmailStr
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import settings
from ..db import get_db
from sqlalchemy.orm import selectinload

from ..models import AIRun, AuditEvent, Claim, Claimant, Document, Policy, Review, RuleSet, User
from ..services.auth import current_user, require_role
from ..schemas import (ClaimantOut, ClaimCreate, ClaimDetail, ClaimOut, DocumentOut, PolicyOut, ReviewCreate,
                       ReviewOut)
from ..services import ocr
from ..services.ingestion import IngestionError, NeedsOCR, extract_text
from ..services.pipeline import process_claim
from ..services.reviewer_summary import latest_summary
from ..services import doc_classify, guardrails, notify

router = APIRouter(tags=["claims"])
DOC_TYPES = {"CLAIM_FORM", "INVOICE", "POLICE_REPORT", "MEDICAL_BILL", "OTHER"}
DECISION_STATUS = {"CLEAR": "CLEARED", "ESCALATE": "ESCALATED", "REQUEST_INFO": "INFO_REQUESTED"}


def _audit(db: Session, entity: str, entity_id, action: str, actor: str):
    db.add(AuditEvent(actor_code=actor, entity_type=entity, entity_id=str(entity_id), action=action))


def _get_claim(db: Session, claim_id: int) -> Claim:
    claim = db.get(Claim, claim_id)
    if not claim:
        raise HTTPException(404, "claim not found")
    return claim


@router.get("/policies", response_model=list[PolicyOut])
def list_policies(db: Session = Depends(get_db)):
    return db.scalars(select(Policy).order_by(Policy.policy_id)).all()


@router.get("/claimants", response_model=list[ClaimantOut])
def list_claimants(db: Session = Depends(get_db)):
    return db.scalars(select(Claimant).order_by(Claimant.full_name)).all()


@router.get("/claims", response_model=list[ClaimOut])
def list_claims(status: str | None = None, risk_level: str | None = None, db: Session = Depends(get_db)):
    q = (select(Claim).options(selectinload(Claim.claimant), selectinload(Claim.policy), selectinload(Claim.findings))
         .order_by(Claim.incident_date.desc(), Claim.claim_id.desc()))
    if status:
        q = q.where(Claim.status == status)
    if risk_level:
        q = q.where(Claim.risk_level == risk_level)
    return db.scalars(q).all()


@router.post("/claims", response_model=ClaimOut, status_code=201)
def create_claim(body: ClaimCreate, db: Session = Depends(get_db), user: User = Depends(current_user)):
    policy = db.scalar(select(Policy).where(Policy.policy_number == body.policy_number))
    claimant = db.scalar(select(Claimant).where(Claimant.claimant_code == body.claimant_code))
    if not policy or not claimant:
        raise HTTPException(422, "unknown policy_number or claimant_code")
    if policy.holder_code != claimant.claimant_code:  # the browser filters this too, but the server enforces it
        raise HTTPException(422, f"policy {policy.policy_number} does not belong to claimant {claimant.claimant_code}")
    if policy.product_type != body.claim_type:
        raise HTTPException(422, f"claim_type must match policy product ({policy.product_type})")
    if db.scalar(select(Claim).where(Claim.claim_number == body.claim_number)):
        raise HTTPException(409, "claim_number already exists")
    claim = Claim(claim_number=body.claim_number, policy_id=policy.policy_id, claimant_id=claimant.claimant_id,
                  claim_type=body.claim_type, incident_date=body.incident_date, reported_date=body.reported_date,
                  claimed_amount=body.claimed_amount, description=body.description)
    db.add(claim)
    db.flush()
    _audit(db, "claim", claim.claim_id, "CREATE", actor=user.username)
    db.commit()
    return claim


@router.get("/claims/{claim_id}", response_model=ClaimDetail)
def get_claim(claim_id: int, db: Session = Depends(get_db)):
    c = _get_claim(db, claim_id)
    rs = db.get(RuleSet, c.rule_set_version) if c.rule_set_version else None
    scoring = ({"version": rs.version, "weights": rs.settings["weights"], "review_from": rs.settings["review_from"],
                "high_from": rs.settings["high_from"]} if rs else None)
    return ClaimDetail.model_validate({**ClaimOut.model_validate(c).model_dump(), "description": c.description,
                                       "documents": c.documents, "findings": c.findings, "scoring": scoring})


@router.get("/documents/{document_id}")
def get_document(document_id: int, db: Session = Depends(get_db)):
    d = db.get(Document, document_id)
    if not d:
        raise HTTPException(404, "document not found")
    return {"document_id": d.document_id, "claim_id": d.claim_id, "doc_type": d.doc_type, "filename": d.filename,
            "text": d.text_content, "ocr_engine": d.ocr_engine}


class UploadFailed(Exception):
    def __init__(self, status: int, message: str):
        super().__init__(message)
        self.status, self.message = status, message


MAX_BATCH_FILES = 10


def _ingest(db: Session, claim: Claim, filename: str, data: bytes, doc_type: str, actor: str) -> Document:
    """Shared by single and batch upload: validate, read (OCR for scans), detect the type if asked, save, audit."""
    if doc_type != "AUTO" and doc_type not in DOC_TYPES:
        raise UploadFailed(422, f"doc_type must be AUTO or one of {sorted(DOC_TYPES)}")
    ocr_run, engine_used = None, None
    try:
        text, sha = extract_text(filename or "upload", data, settings.max_upload_bytes)
    except IngestionError as exc:
        raise UploadFailed(422, str(exc))
    except NeedsOCR as need:  # photo, scan or image-only PDF: read it with OCR first
        sha = need.sha
        result, ocr_run = ocr.read_for_upload(db, claim.claim_id, data, need.mime)
        if result is None:
            db.commit()  # keep the failed run for monitoring
            raise UploadFailed(422 if ocr_run.error_type == "ocr_error" else 502,
                               f"Could not read the scanned document ({ocr_run.error_type}). "
                               + ("OCR is not configured." if ocr.engine() is None
                                  else "Try again or upload a text/PDF copy."))
        text, engine_used = result.text, ocr_run.model_id
    same = next((d for d in claim.documents if d.sha256 == sha), None)
    if same is not None:
        raise UploadFailed(409, f"Same file as {same.filename}, already on this claim.")
    source = "USER"
    if doc_type == "AUTO":
        doc_type, _ = doc_classify.detect(text, filename)
        source = "AUTO"
    doc = Document(claim_id=claim.claim_id, doc_type=doc_type, filename=filename, sha256=sha,
                   text_content=text, ocr_engine=engine_used, type_source=source)
    db.add(doc)
    db.flush()
    found = guardrails.scan(text)                      # PIG-08: tell the uploader straight away
    doc.suspicious, doc.guard_categories = bool(found), guardrails.categories(found)
    if ocr_run:
        ocr_run.document_id = doc.document_id
    _audit(db, "document", doc.document_id, "UPLOAD", actor=actor)
    db.commit()
    return doc


@router.post("/claims/{claim_id}/documents", response_model=DocumentOut, status_code=201)
async def upload_document(claim_id: int, doc_type: str = Form("AUTO"), file: UploadFile = File(...),
                          db: Session = Depends(get_db), user: User = Depends(current_user)):
    """Upload one document. doc_type is chosen by the user, or AUTO to detect it from the content."""
    claim = _get_claim(db, claim_id)
    try:
        return _ingest(db, claim, file.filename, await file.read(), doc_type, user.username)
    except UploadFailed as exc:
        raise HTTPException(exc.status, exc.message)


@router.post("/claims/{claim_id}/documents/batch")
async def upload_batch(claim_id: int, files: list[UploadFile] = File(...), verify: bool = Form(False),
                       db: Session = Depends(get_db), user: User = Depends(current_user)):
    """Upload several documents at once (up to 10). Types are detected automatically; one bad file doesn't stop the
    others. With verify=true, verification runs once for the whole bundle."""
    claim = _get_claim(db, claim_id)
    if len(files) > MAX_BATCH_FILES:
        raise HTTPException(422, f"Upload at most {MAX_BATCH_FILES} files at once.")
    known = {d.sha256: d.filename for d in claim.documents}
    results = []
    for f in files:
        data = await f.read()
        sha = hashlib.sha256(data).hexdigest()
        if sha in known:
            results.append({"filename": f.filename, "status": "skipped",
                            "error": f"Same file as {known[sha]}, already on this claim."})
            continue
        try:
            doc = _ingest(db, claim, f.filename, data, "AUTO", user.username)
            known[doc.sha256] = doc.filename
            results.append({"filename": f.filename, "status": "uploaded",
                            "document": DocumentOut.model_validate(doc).model_dump(mode="json")})
        except UploadFailed as exc:
            results.append({"filename": f.filename, "status": "failed", "error": exc.message})
    uploaded = sum(r["status"] == "uploaded" for r in results)
    _audit(db, "claim", claim_id, f"BATCH_UPLOAD_{uploaded}_OF_{len(files)}", actor=user.username)
    db.commit()
    verification = None
    if verify and uploaded:
        db.refresh(claim)
        verification = process_claim(db, claim)
        _audit(db, "claim", claim_id, "PROCESS", actor=user.username)
        db.commit()
    return {"uploaded": uploaded, "failed": sum(r["status"] == "failed" for r in results),
            "skipped": sum(r["status"] == "skipped" for r in results), "results": results,
            "verification": verification}


@router.post("/claims/{claim_id}/process")
def process(claim_id: int, db: Session = Depends(get_db), user: User = Depends(current_user)):
    claim = _get_claim(db, claim_id)
    if not claim.documents:
        raise HTTPException(422, "upload at least one document first")
    result = process_claim(db, claim)
    _audit(db, "claim", claim_id, "PROCESS", actor=user.username)
    db.commit()
    return result


@router.get("/claims/{claim_id}/extractions")
def get_extractions(claim_id: int, db: Session = Depends(get_db)):
    claim = _get_claim(db, claim_id)
    return [{"document_id": d.document_id, "doc_type": d.doc_type,
             "extractions": [{"run_id": e.run_id, "fields": e.fields, "is_valid": e.is_valid} for e in d.extractions]}
            for d in claim.documents]


@router.get("/claims/{claim_id}/reviews", response_model=list[ReviewOut])
def list_reviews(claim_id: int, db: Session = Depends(get_db)):
    _get_claim(db, claim_id)
    return db.scalars(select(Review).where(Review.claim_id == claim_id).order_by(Review.reviewed_at.desc())).all()


@router.post("/claims/{claim_id}/reviews", response_model=ReviewOut, status_code=201)
def create_review(claim_id: int, body: ReviewCreate, db: Session = Depends(get_db),
                  user: User = Depends(require_role("REVIEWER"))):
    """Human decision by a signed-in reviewer. The only way a claim leaves NEEDS_REVIEW; AI and rules never
    decide. The reviewer's identity comes from their sign-in token, never from the request body."""
    claim = _get_claim(db, claim_id)
    if claim.risk_level is None:
        raise HTTPException(422, "run verification before recording a decision")
    latest = db.scalar(select(AIRun).where(AIRun.claim_id == claim_id, AIRun.status == "SUCCESS")
                       .order_by(AIRun.created_at.desc()).limit(1))
    review = Review(claim_id=claim_id, run_id=latest.run_id if latest else None, reviewer_code=user.username,
                    decision=body.decision, ai_helpful=body.ai_helpful, comment=body.comment.strip())
    db.add(review)
    claim.status = DECISION_STATUS[body.decision]
    db.flush()
    _audit(db, "claim", claim_id, f"REVIEW_{body.decision}", actor=user.username)
    db.commit()
    return review


@router.get("/claims/{claim_id}/summary")
def get_summary(claim_id: int, db: Session = Depends(get_db)):
    """Latest AI reviewer briefing (RAG). Null if the claim has no flags or no briefing succeeded yet."""
    if db.get(Claim, claim_id) is None:
        raise HTTPException(404, "claim not found")
    s = latest_summary(db, claim_id)
    if s is None:
        last = db.scalar(select(AIRun).where(AIRun.claim_id == claim_id, AIRun.task == "SUMMARY")
                         .order_by(AIRun.created_at.desc()).limit(1))
        return {"summary": None, "last_error": last.error_type if last and last.status == "FAILED" else None}
    run = db.get(AIRun, s.run_id)
    return {"summary": s.summary, "next_steps": s.next_steps, "citations": s.citations, "clauses": s.clauses,
            "model": run.model_id if run else None, "prompt_version": run.prompt_version if run else None,
            "run_id": s.run_id, "created_at": s.created_at}


class EmailSummaryIn(BaseModel):
    to: EmailStr


_email_sends: dict[str, list[float]] = {}


@router.post("/claims/{claim_id}/email")
def email_summary(claim_id: int, body: EmailSummaryIn, db: Session = Depends(get_db),
                  user: User = Depends(require_role("REVIEWER"))):
    """Email this claim's verification result (flags, briefing, policy clauses) to any address."""
    import time
    claim = db.get(Claim, claim_id)
    if claim is None:
        raise HTTPException(404, "claim not found")
    if claim.risk_level is None:
        raise HTTPException(409, "Run verification before emailing a summary.")
    now = time.monotonic()
    recent = [t for t in _email_sends.get(user.username, []) if now - t < 3600]
    if len(recent) >= 20:
        raise HTTPException(429, "Email limit reached (20 per hour). Try again later.")
    _email_sends[user.username] = recent + [now]
    sent = notify.send_claim_summary(db, claim, body.to.lower(), actor=user.username)
    _audit(db, "claim", claim_id, "EMAIL_SUMMARY", actor=user.username)
    db.commit()
    if not sent:
        raise HTTPException(503, "The email couldn't be sent. Check the email settings or try again.")
    return {"sent": True, "to": body.to.lower()}
