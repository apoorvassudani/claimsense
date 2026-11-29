"""Runtime switches an admin can flip from the Settings page, without editing .env or restarting.

Failure simulation makes AI calls fail on purpose so a live demo can show failed runs, error metrics and alerts.
The choice is stored in the database (survives restarts), applied to the running app at once, and audited.
The app runs a single worker on the VM, so the in-memory setting is the one every request sees.
"""
from datetime import datetime, timezone

from sqlalchemy.orm import Session

from ..config import settings
from ..models import AppSetting, AuditEvent
from ..observability import log_event

SIMULATION_KEY = "simulate_failure"
SIMULATION_MODES = {
    "": "Normal: AI calls run as usual",
    "timeout": "Timeout: the AI provider doesn't answer in time",
    "quota": "Quota: the provider's rate limit is reached",
    "malformed": "Invalid response: the AI's answer can't be used",
    "slow": "Slow: every AI call takes longer than the slow-call alert threshold",
}


def load(db: Session) -> None:
    """At startup: apply the stored simulation (if any) to the running app."""
    row = db.get(AppSetting, SIMULATION_KEY)
    if row is not None:
        settings.simulate_failure = row.value


def simulation(db: Session) -> dict:
    row = db.get(AppSetting, SIMULATION_KEY)
    return {"mode": settings.simulate_failure, "label": SIMULATION_MODES.get(settings.simulate_failure, ""),
            "updated_by": row.updated_by if row else None, "updated_at": row.updated_at if row else None,
            "modes": [{"mode": k, "label": v} for k, v in SIMULATION_MODES.items()]}


def set_simulation(db: Session, mode: str, actor: str) -> dict:
    if mode not in SIMULATION_MODES:
        raise ValueError(f"unknown simulation mode {mode!r}")
    row = db.get(AppSetting, SIMULATION_KEY)
    if row is None:
        row = AppSetting(key=SIMULATION_KEY)
        db.add(row)
    row.value, row.updated_by, row.updated_at = mode, actor, datetime.now(timezone.utc)
    db.add(AuditEvent(actor_code=actor, entity_type="settings", entity_id=SIMULATION_KEY,
                      action=f"SIMULATION_{(mode or 'off').upper()}"))
    db.commit()
    settings.simulate_failure = mode
    log_event("simulation_changed", actor=actor, mode=mode or "off")
    return simulation(db)
