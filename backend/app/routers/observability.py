from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import settings
from ..db import get_db
from ..models import AIRun, Finding, Review, TraceEvent
from ..schemas import RunOut, TraceEventOut

router = APIRouter(prefix="/observability", tags=["observability"])


def p95(values: list[int]) -> int | None:
    if not values:
        return None
    s = sorted(values)
    return s[max(0, int(round(0.95 * len(s) + 0.5)) - 1)]  # nearest-rank


OFFLINE = "mock%"  # the offline extractor used for seeding and tests


def _has_live_runs(db: Session) -> bool:
    return db.scalar(select(AIRun.run_id).where(AIRun.model_id.not_like(OFFLINE)).limit(1)) is not None


def _offline_excluded(db: Session, exclude_offline: str) -> bool:
    """auto = hide offline/seed runs whenever real model runs exist, so metrics show real AI numbers."""
    if exclude_offline in ("1", "true", "yes"):
        return True
    if exclude_offline in ("0", "false", "no"):
        return False
    return _has_live_runs(db)


def _scoped(q, db: Session, model: str | None, hours: int | None, task: str | None, exclude_offline: str):
    if model:
        q = q.where(AIRun.model_id == model)
    if hours:
        q = q.where(AIRun.created_at >= datetime.now(timezone.utc) - timedelta(hours=hours))
    if task:
        q = q.where(AIRun.task == task)
    if _offline_excluded(db, exclude_offline):
        q = q.where(AIRun.model_id.not_like(OFFLINE))
    return q


@router.get("/runs", response_model=list[RunOut])
def list_runs(status: str | None = None, model: str | None = None, hours: int | None = None,
              task: str | None = None, exclude_offline: str = "auto", claim_id: int | None = None,
              limit: int = 50, db: Session = Depends(get_db)):
    q = select(AIRun).order_by(AIRun.created_at.desc()).limit(min(limit, 500))
    if claim_id:  # a claim's own runs are always shown in full
        q = q.where(AIRun.claim_id == claim_id)
    else:
        q = _scoped(q, db, model, hours, task, exclude_offline)
    if status:
        q = q.where(AIRun.status == status)
    return db.scalars(q).all()


def _guardrails(db: Session) -> dict:
    """Documents the prompt-injection guard currently keeps away from the AI (spec PIG-07)."""
    flagged = db.scalars(select(Finding).where(Finding.rule_code == "SUSPICIOUS_CONTENT")).all()
    docs = sum(len((f.evidence or {}).get("documents") or [1]) for f in flagged)  # one document unless several listed
    return {"blocked_documents": docs, "flagged_claims": len(flagged)}


@router.get("/metrics")
def metrics(model: str | None = None, hours: int | None = None, task: str | None = None,
            exclude_offline: str = "auto", db: Session = Depends(get_db)):
    """Metrics for the selected scope. Alerts always look at the whole system's latest calls."""
    base = select(AIRun).where(AIRun.status != "RUNNING").order_by(AIRun.created_at.desc())
    runs = db.scalars(_scoped(base, db, model, hours, task, exclude_offline)).all()
    everything = db.scalars(base.limit(10)).all()
    total = len(runs)
    failed = sum(r.status == "FAILED" for r in runs)
    lat = [r.latency_ms for r in runs if r.latency_ms is not None]
    last10 = everything
    by_model: dict[str, dict] = {}
    for r in runs:
        m = by_model.setdefault(r.model_id, {"total": 0, "failed": 0})
        m["total"] += 1
        m["failed"] += r.status == "FAILED"
    errors: dict[str, int] = {}
    for r in runs:
        if r.error_type:
            errors[r.error_type] = errors.get(r.error_type, 0) + 1
    alerts = []
    if sum(r.status == "FAILED" for r in last10) >= 3:
        alerts.append({"code": "HIGH_FAILURE_RATE", "message": "3 or more of the last 10 AI calls failed"})
    slow = [r.run_id for r in last10 if (r.latency_ms or 0) > settings.slow_call_ms]
    if slow:
        alerts.append({"code": "SLOW_CALL", "message": f"{len(slow)} recent call(s) exceeded "
                                                       f"{settings.slow_call_ms} ms", "run_ids": slow})
    reviews = db.scalars(select(Review)).all()
    feedback = {"reviews": len(reviews), "helpful": sum(r.ai_helpful is True for r in reviews),
                "not_helpful": sum(r.ai_helpful is False for r in reviews)}
    return {"total_runs": total, "success": total - failed, "failed": failed,
            "error_rate": round(failed / total, 3) if total else 0.0,
            "p95_latency_ms": p95(lat), "avg_latency_ms": round(sum(lat) / len(lat)) if lat else None,
            "by_model": by_model, "errors_by_type": errors, "alerts": alerts, "feedback": feedback,
            "slow_call_ms": settings.slow_call_ms,
            "scope": {"model": model, "hours": hours, "task": task,
                      "offline_excluded": _offline_excluded(db, exclude_offline)},
            "all_models": sorted(db.scalars(select(AIRun.model_id).distinct())),
            "has_live_runs": _has_live_runs(db), "simulation": settings.simulate_failure or None,
            "guardrails": _guardrails(db)}


@router.get("/runs/{run_id}")
def run_detail(run_id: str, db: Session = Depends(get_db)):
    run = db.get(AIRun, run_id)
    if not run:
        raise HTTPException(404, "run not found")
    events = db.scalars(select(TraceEvent).where(TraceEvent.run_id == run_id).order_by(TraceEvent.event_id)).all()
    return {"run": RunOut.model_validate(run), "events": [TraceEventOut.model_validate(e) for e in events]}


@router.get("/traces/{trace_id}")
def trace_detail(trace_id: str, db: Session = Depends(get_db)):
    events = db.scalars(select(TraceEvent).where(TraceEvent.trace_id == trace_id).order_by(TraceEvent.event_id)).all()
    if not events:
        raise HTTPException(404, "trace not found")
    return {"trace_id": trace_id, "events": [TraceEventOut.model_validate(e) for e in events]}
