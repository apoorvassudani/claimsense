"""Rule settings as versioned configuration: admins tune the rules without code changes.

- Version 1 is the tuned, evaluated default (rules.DEFAULT_SETTINGS) and is created automatically.
- Saving a change creates a new version and makes it active; older versions are kept and can be re-activated.
- Every verification records the active version on the claim, so any past score can be explained.
- Every change is audited, with a short human-readable summary of what changed.
"""
from datetime import datetime, timezone
from typing import Literal

from pydantic import BaseModel, Field, model_validator
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..models import AuditEvent, RuleSet
from ..observability import log_event
from .rules import RULE_CODES, default_settings

DOC_TYPES = ["CLAIM_FORM", "INVOICE", "POLICE_REPORT", "MEDICAL_BILL"]
CLAIM_TYPES = ["MOTOR", "HEALTH", "PROPERTY"]
Severity = Literal["HIGH", "MEDIUM", "LOW"]

# What the Rules page shows: plain names, groups, and which parameters belong to which rule.
CATALOG = [
    ("POLICY_PERIOD", "Outside the policy period", "Policy checks", "Incident date is outside the policy's dates.", []),
    ("OVER_SUM_INSURED", "Above the sum insured", "Policy checks", "Claimed amount is more than the sum insured.", []),
    ("POLICY_NUMBER_MISMATCH", "Wrong policy number", "Policy checks",
     "A document shows a different policy number.", []),
    ("EARLY_CLAIM", "Claim soon after the policy started", "Policy checks",
     "Incident happens within a set number of days of the policy start.", ["early_claim_days"]),
    ("AMOUNT_MISMATCH", "Amount doesn't match the bills", "Document consistency",
     "Claimed amount differs from the bills by more than the tolerance.", ["amount_tolerance_pct"]),
    ("NAME_MISMATCH", "Different name on a document", "Document consistency",
     "A document carries a different person's name.", []),
    ("DATE_MISMATCH", "Different incident date on a document", "Document consistency",
     "A document's incident date differs from the claim's.", []),
    ("DUPLICATE_DOCUMENT", "Document file reused", "Across claims",
     "The identical file is already on another claim.", []),
    ("DUPLICATE_INVOICE", "Invoice number reused", "Across claims",
     "Same invoice number and garage or hospital on another claim.", []),
    ("SHARED_VEHICLE", "Vehicle on another person's claim", "Across claims",
     "The same vehicle appears on a different claimant's claim.", []),
    ("SHARED_PHONE", "Phone shared with another claimant", "Across claims",
     "The contact phone appears on a different claimant's claim.", []),
    ("PROVIDER_CLUSTER", "Garage or hospital with a burst of claims", "Across claims",
     "One provider handled several other claims within a short window.", ["cluster_window_days", "cluster_min_others"]),
    ("LATE_REPORTING", "Reported late", "Admin checks",
     "Reported more than a set number of days after the incident.", ["late_reporting_days"]),
    ("MISSING_DOCUMENT", "Required document missing", "Admin checks",
     "A document required for the claim type is missing (see required documents).", []),
]
PARAMS = {
    "early_claim_days": ("Days after policy start", 0, 365),
    "late_reporting_days": ("Days allowed to report", 1, 365),
    "amount_tolerance_pct": ("Tolerance (%)", 0, 100),
    "cluster_window_days": ("Window (days)", 1, 365),
    "cluster_min_others": ("Other claims needed", 1, 20),
}
NAMES = {c[0]: c[1] for c in CATALOG}


class RuleSwitch(BaseModel):
    enabled: bool
    severity: Severity


class Params(BaseModel):
    early_claim_days: int = Field(ge=0, le=365)
    late_reporting_days: int = Field(ge=1, le=365)
    amount_tolerance_pct: float = Field(ge=0, le=100)
    cluster_window_days: int = Field(ge=1, le=365)
    cluster_min_others: int = Field(ge=1, le=20)


class Weights(BaseModel):
    HIGH: int = Field(ge=0, le=100)
    MEDIUM: int = Field(ge=0, le=100)
    LOW: int = Field(ge=0, le=100)


class RuleSettings(BaseModel):
    rules: dict[str, RuleSwitch]
    params: Params
    required_docs: dict[str, list[Literal["CLAIM_FORM", "INVOICE", "POLICE_REPORT", "MEDICAL_BILL"]]]
    weights: Weights
    review_from: int = Field(ge=1, le=100)
    high_from: int = Field(ge=1, le=100)

    @model_validator(mode="after")
    def check(self):
        if set(self.rules) != set(RULE_CODES):
            raise ValueError(f"rules must list exactly these codes: {', '.join(RULE_CODES)}")
        if set(self.required_docs) != set(CLAIM_TYPES):
            raise ValueError(f"required_docs must cover {', '.join(CLAIM_TYPES)}")
        if self.high_from < self.review_from:
            raise ValueError("'High from' must be at least the review threshold")
        return self

    def normalised(self) -> dict:
        d = self.model_dump()
        d["required_docs"] = {k: sorted(set(v)) for k, v in d["required_docs"].items()}
        p = d["params"]
        if float(p["amount_tolerance_pct"]).is_integer():
            p["amount_tolerance_pct"] = int(p["amount_tolerance_pct"])
        return d


def ensure_default(db: Session) -> RuleSet:
    """Create rule set v1 (the tuned defaults) if no rule set exists yet."""
    current = db.scalar(select(RuleSet).where(RuleSet.is_active))
    if current is not None:
        return current
    if db.get(RuleSet, 1) is None:
        db.add(RuleSet(version=1, settings=default_settings(), note="Default rules (tuned and evaluated)",
                       changes=[], is_active=True, created_by="system"))
    else:
        db.get(RuleSet, 1).is_active = True
    db.flush()
    return db.scalar(select(RuleSet).where(RuleSet.is_active))


def active(db: Session) -> RuleSet:
    return ensure_default(db)


def describe_changes(old: dict, new: dict) -> list[str]:
    """Plain-English differences between two rule settings."""
    out = []
    for code in RULE_CODES:
        a, b = old["rules"][code], new["rules"][code]
        if a["enabled"] != b["enabled"]:
            out.append(f"{NAMES[code]}: {'turned on' if b['enabled'] else 'turned off'}")
        if a["severity"] != b["severity"]:
            out.append(f"{NAMES[code]}: severity {a['severity'].lower()} → {b['severity'].lower()}")
    for key, (label, *_rest) in PARAMS.items():
        if old["params"][key] != new["params"][key]:
            out.append(f"{label}: {old['params'][key]} → {new['params'][key]}")
    for ct in CLAIM_TYPES:
        a, b = set(old["required_docs"][ct]), set(new["required_docs"][ct])
        for d in sorted(b - a):
            out.append(f"{ct.title()} claims now require {d.replace('_', ' ').lower()}")
        for d in sorted(a - b):
            out.append(f"{ct.title()} claims no longer require {d.replace('_', ' ').lower()}")
    for sev in ("HIGH", "MEDIUM", "LOW"):
        if old["weights"][sev] != new["weights"][sev]:
            out.append(f"Points for {sev.lower()}: {old['weights'][sev]} → {new['weights'][sev]}")
    if old["review_from"] != new["review_from"]:
        out.append(f"Review threshold: {old['review_from']} → {new['review_from']}")
    if old["high_from"] != new["high_from"]:
        out.append(f"High risk from: {old['high_from']} → {new['high_from']}")
    return out


def save(db: Session, settings: RuleSettings, note: str, actor: str) -> RuleSet:
    current = active(db)
    new = settings.normalised()
    changes = describe_changes(current.settings, new)
    if not changes:
        raise ValueError("Nothing changed compared with the active rule set.")
    version = (db.scalar(select(func.max(RuleSet.version))) or 0) + 1
    current.is_active = False
    rs = RuleSet(version=version, settings=new, note=note.strip()[:300], changes=changes, is_active=True,
                 created_by=actor, created_at=datetime.now(timezone.utc))
    db.add(rs)
    db.add(AuditEvent(actor_code=actor, entity_type="rule_set", entity_id=str(version),
                      action=f"RULES_SAVED_V{version}"))
    db.commit()
    log_event("rules_changed", version=version, actor=actor, changes=len(changes))
    return rs


def activate(db: Session, version: int, actor: str) -> RuleSet:
    target = db.get(RuleSet, version)
    if target is None:
        raise LookupError(f"rule set v{version} not found")
    for rs in db.scalars(select(RuleSet).where(RuleSet.is_active)):
        rs.is_active = False
    target.is_active = True
    db.add(AuditEvent(actor_code=actor, entity_type="rule_set", entity_id=str(version),
                      action=f"RULES_ACTIVATED_V{version}"))
    db.commit()
    log_event("rules_activated", version=version, actor=actor)
    return target


def history(db: Session) -> list[dict]:
    return [{"version": r.version, "note": r.note, "changes": r.changes or [], "is_active": r.is_active,
             "created_by": r.created_by, "created_at": r.created_at}
            for r in db.scalars(select(RuleSet).order_by(RuleSet.version.desc()))]
