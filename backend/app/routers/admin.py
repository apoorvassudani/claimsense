"""Admin: manage staff accounts (invitations by email) and see the email log."""
import re
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, EmailStr, Field
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import settings
from ..db import get_db
from ..models import AuditEvent, EmailEvent, User
import threading

from ..db import SessionLocal
from ..models import Claim, Review
from ..services import mailer, rule_config, runtime
from ..services.pipeline import process_claim
from ..services.auth import hash_password, require_role, temp_password
from .auth import user_out

router = APIRouter(prefix="/admin", tags=["admin"])
ROLE_NAMES = {"INTAKE": "claims intake staff", "REVIEWER": "claims reviewer", "ADMIN": "operations admin"}


class NewUser(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    role: Literal["INTAKE", "REVIEWER", "ADMIN"]


class UserUpdate(BaseModel):
    role: Literal["INTAKE", "REVIEWER", "ADMIN"] | None = None
    is_active: bool | None = None


def _username_for(db: Session, email: str) -> str:
    base = re.sub(r"[^a-z0-9]", "", email.split("@")[0].lower())[:14] or "user"
    name, n = base, 1
    while db.scalar(select(User).where(User.username == name)):
        n += 1
        name = f"{base[:14]}{n}"
    return name


@router.get("/users")
def list_users(db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    return [user_out(u) | {"user_id": u.user_id, "is_active": u.is_active}
            for u in db.scalars(select(User).order_by(User.user_id))]


@router.post("/users", status_code=201)
def create_user(body: NewUser, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    email = body.email.lower()
    if db.scalar(select(User).where(User.email == email)):
        raise HTTPException(409, "A user with this email already exists.")
    password = temp_password()
    user = User(username=_username_for(db, email), email=email, full_name=body.full_name, role=body.role,
                password_hash=hash_password(password), must_change_password=True)
    db.add(user)
    db.flush()
    db.add(AuditEvent(actor_code=admin.username, entity_type="user", entity_id=str(user.user_id),
                      action=f"USER_CREATED_{body.role}"))
    db.commit()
    link = settings.app_base_url.rstrip("/")
    text = (f"Hello {body.full_name},\n\n{admin.full_name} added you to ClaimSense as {ROLE_NAMES[body.role]}.\n\n"
            f"Sign in at {link}\nEmail: {email}\nTemporary password: {password}\n\n"
            "You'll be asked to choose a new password the first time you sign in"
            + (", and reviewers and admins receive a sign-in code by email." if settings.two_factor_enabled else ".")
            + "\n\nEducational project on synthetic data.")
    html = mailer.wrap_html(
        "You've been added to ClaimSense",
        f"<p>Hello {body.full_name},</p><p>{admin.full_name} added you as <b>{ROLE_NAMES[body.role]}</b>.</p>"
        f'<p><a href="{link}">{link}</a><br/>Email: <b>{email}</b><br/>Temporary password: '
        f'<b style="font-family:monospace">{password}</b></p>'
        "<p>You'll choose a new password the first time you sign in.</p>")
    sent = mailer.send(email, "You've been added to ClaimSense", text, html, kind="INVITE", actor=admin.username)
    out = user_out(user) | {"user_id": user.user_id, "is_active": True, "invitation_sent": sent}
    if not sent:  # no email available: show the temporary password once so the admin can pass it on
        out["temporary_password"] = password
    return out


@router.patch("/users/{user_id}")
def update_user(user_id: int, body: UserUpdate, db: Session = Depends(get_db),
                admin: User = Depends(require_role("ADMIN"))):
    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(404, "user not found")
    if user.user_id == admin.user_id and (body.is_active is False or (body.role and body.role != "ADMIN")):
        raise HTTPException(400, "You can't deactivate or demote your own account.")
    if body.role:
        user.role = body.role
    if body.is_active is not None:
        user.is_active = body.is_active
    db.add(AuditEvent(actor_code=admin.username, entity_type="user", entity_id=str(user_id), action="USER_UPDATED"))
    db.commit()
    return user_out(user) | {"user_id": user.user_id, "is_active": user.is_active}


@router.get("/emails")
def email_log(limit: int = 50, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    rows = db.scalars(select(EmailEvent).order_by(EmailEvent.email_id.desc()).limit(min(limit, 200)))
    return [{"kind": e.kind, "recipient": e.recipient, "subject": e.subject, "status": e.status, "error_type": e.error_type,
             "actor": e.actor_code, "created_at": e.created_at} for e in rows]


@router.get("/settings")
def email_settings(admin: User = Depends(require_role("ADMIN"))):
    return {"email_enabled": settings.email_enabled, "two_factor": settings.two_factor_enabled,
            "sender": settings.smtp_username or None, "app_base_url": settings.app_base_url}


class SimulationIn(BaseModel):
    mode: Literal["", "timeout", "quota", "malformed", "slow"]


@router.get("/simulation")
def get_simulation(db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    return runtime.simulation(db)


@router.put("/simulation")
def put_simulation(body: SimulationIn, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    """Turn failure simulation on or off for live demos. Applied at once; stored and audited."""
    return runtime.set_simulation(db, body.mode, admin.username)


# ---------------------------------------------------------------- rules as configuration
class RulesIn(BaseModel):
    settings: rule_config.RuleSettings
    note: str = Field(min_length=3, max_length=300)


@router.get("/rules")
def get_rules(db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    current = rule_config.active(db)
    db.commit()
    return {"active_version": current.version, "settings": current.settings,
            "defaults": rule_config.default_settings(), "history": rule_config.history(db),
            "catalog": [{"code": c, "name": n, "group": g, "description": d, "params": p}
                        for c, n, g, d, p in rule_config.CATALOG],
            "params": {k: {"label": v[0], "min": v[1], "max": v[2]} for k, v in rule_config.PARAMS.items()},
            "claim_types": rule_config.CLAIM_TYPES, "doc_types": rule_config.DOC_TYPES}


@router.post("/rules", status_code=201)
def save_rules(body: RulesIn, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    """Save changed rule settings as a new version and make it active (applies to the next verification)."""
    try:
        rs = rule_config.save(db, body.settings, body.note, admin.username)
    except ValueError as exc:
        raise HTTPException(409, str(exc))
    return {"version": rs.version, "changes": rs.changes}


@router.post("/rules/{version}/activate")
def activate_rules(version: int, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    """Make an earlier version active again (version 1 restores the tuned defaults)."""
    try:
        rs = rule_config.activate(db, version, admin.username)
    except LookupError as exc:
        raise HTTPException(404, str(exc))
    return {"active_version": rs.version}


_reverify = {"running": False, "total": 0, "done": 0, "changed": 0, "version": None, "by": None}


def _open_claims(db: Session) -> list[int]:
    decided = select(Review.claim_id)
    return list(db.scalars(select(Claim.claim_id).where(Claim.status.in_(("NEEDS_REVIEW", "VALIDATED")),
                                                        Claim.claim_id.not_in(decided))
                           .order_by(Claim.claim_id)))


def _run_reverify(ids: list[int]) -> None:
    try:
        for cid in ids:
            with SessionLocal() as db:
                claim = db.get(Claim, cid)
                before = (claim.risk_score, claim.status)
                process_claim(db, claim, notify_alerts=False)
                db.commit()
                if (claim.risk_score, claim.status) != before:
                    _reverify["changed"] += 1
            _reverify["done"] += 1
    finally:
        _reverify["running"] = False


@router.post("/rules/reverify")
def reverify(wait: bool = False, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    """Re-verify claims that have no reviewer decision yet, under the active rule set (in the background)."""
    if _reverify["running"]:
        raise HTTPException(409, "Re-verification is already running.")
    ids = _open_claims(db)
    version = rule_config.active(db).version
    _reverify.update(running=True, total=len(ids), done=0, changed=0, version=version, by=admin.username)
    db.add(AuditEvent(actor_code=admin.username, entity_type="rule_set", entity_id=str(version),
                      action=f"REVERIFY_{len(ids)}_CLAIMS"))
    db.commit()
    if wait:
        _run_reverify(ids)
    else:
        threading.Thread(target=_run_reverify, args=(ids,), daemon=True).start()
    return dict(_reverify)


@router.get("/rules/reverify")
def reverify_status(admin: User = Depends(require_role("ADMIN"))):
    return dict(_reverify)


# ---------------------------------------------------------------- password reset by an admin
@router.post("/users/{user_id}/reset-password")
def reset_password(user_id: int, db: Session = Depends(get_db), admin: User = Depends(require_role("ADMIN"))):
    """Give a user a new temporary password; they must choose their own at the next sign-in."""
    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(404, "user not found")
    if user.user_id == admin.user_id:
        raise HTTPException(400, "Change your own password from your account instead.")
    password = temp_password()
    user.password_hash = hash_password(password)
    user.must_change_password = True
    from ..services.auth import _failures
    _failures.pop((user.email or "").lower(), None)
    _failures.pop(user.username, None)
    db.add(AuditEvent(actor_code=admin.username, entity_type="user", entity_id=str(user_id), action="PASSWORD_RESET"))
    db.commit()
    sent = False
    if user.email and not user.email.endswith("@claimsense.local"):
        link = settings.app_base_url.rstrip("/")
        sent = mailer.send(user.email, "Your ClaimSense password was reset",
                           f"Hello {user.full_name},\n\nAn admin reset your ClaimSense password.\n"
                           f"Sign in at {link}\nTemporary password: {password}\n\n"
                           "You'll choose a new password when you sign in.",
                           mailer.wrap_html("Your password was reset",
                                            f"<p>Hello {user.full_name},</p><p>An admin reset your password.</p>"
                                            f'<p><a href="{link}">{link}</a><br/>Temporary password: '
                                            f'<b style="font-family:monospace">{password}</b></p>'
                                            "<p>You'll choose a new password when you sign in.</p>"),
                           kind="PASSWORD_RESET", actor=admin.username)
    out = {"user_id": user_id, "email": user.email, "email_sent": sent}
    if not sent:
        out["temporary_password"] = password
    return out
