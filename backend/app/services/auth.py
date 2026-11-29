"""Login, tokens and roles.

- Passwords: salted PBKDF2-SHA256 (Python standard library), never stored or logged in plain text.
- Tokens: signed JWTs (HS256) with the username, role and an expiry; the server trusts nothing else.
- Lockout: 5 wrong passwords lock an account for 5 minutes (per server process).
- Roles: INTAKE (create, upload, verify), REVIEWER (+ decisions, fraud graph, monitoring), ADMIN (everything).

In production this would sit behind the company's identity provider (e.g. Microsoft Entra ID single sign-on),
with roles from directory groups; the role checks below stay the same.
"""
import base64
import hashlib
import hmac
import os
import secrets
import time
from datetime import datetime, timedelta, timezone

import jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import settings
from ..db import get_db
from ..models import LoginChallenge, User
from ..observability import log_event
from . import mailer

ITERATIONS = 200_000
CODE_MINUTES, CODE_ATTEMPTS = 10, 5
MAX_FAILURES, LOCK_SECONDS = 5, 300
ROLES = ("INTAKE", "REVIEWER", "ADMIN")
DEMO_USERS = [("intake01", "Priya Nair (intake)", "INTAKE"),
              ("reviewer01", "Rahul Verma (claims reviewer)", "REVIEWER"),
              ("admin01", "Anita Rao (admin)", "ADMIN")]

_bearer = HTTPBearer(auto_error=False)
_failures: dict[str, list[float]] = {}
_dev_secret = secrets.token_urlsafe(32)  # used only when AUTH_SECRET is not set (tokens die on restart)


# ---------------------------------------------------------------- passwords
def hash_password(password: str) -> str:
    salt = os.urandom(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, ITERATIONS)
    return f"pbkdf2_sha256${ITERATIONS}${base64.b64encode(salt).decode()}${base64.b64encode(digest).decode()}"


def verify_password(password: str, stored: str) -> bool:
    try:
        _, iters, salt, digest = stored.split("$")
        check = hashlib.pbkdf2_hmac("sha256", password.encode(), base64.b64decode(salt), int(iters))
        return hmac.compare_digest(check, base64.b64decode(digest))
    except (ValueError, TypeError):
        return False


# ---------------------------------------------------------------- tokens
def _secret() -> str:
    return settings.auth_secret or _dev_secret


def create_token(user: User) -> str:
    now = datetime.now(timezone.utc)
    claims = {"sub": user.username, "role": user.role, "name": user.full_name,
              "iat": now, "exp": now + timedelta(minutes=settings.auth_token_minutes)}
    return jwt.encode(claims, _secret(), algorithm="HS256")


def _unauthorized(detail: str = "Please sign in.") -> HTTPException:
    return HTTPException(401, detail, headers={"WWW-Authenticate": "Bearer"})


def _user_from_token(creds: HTTPAuthorizationCredentials | None, db: Session) -> User:
    if creds is None:
        raise _unauthorized()
    try:
        claims = jwt.decode(creds.credentials, _secret(), algorithms=["HS256"])
    except jwt.ExpiredSignatureError:
        raise _unauthorized("Your session has expired. Please sign in again.")
    except jwt.InvalidTokenError:
        raise _unauthorized("Invalid sign-in token.")
    user = db.scalar(select(User).where(User.username == claims.get("sub")))
    if user is None or not user.is_active:
        raise _unauthorized("This account is not active.")
    return user


def current_user(creds: HTTPAuthorizationCredentials | None = Depends(_bearer),
                 db: Session = Depends(get_db)) -> User:
    """FastAPI dependency: the signed-in user, or 401. Users with a temporary password must change it first."""
    user = _user_from_token(creds, db)
    if user.must_change_password:
        raise HTTPException(403, "Please set a new password before continuing.")
    return user


def current_user_any(creds: HTTPAuthorizationCredentials | None = Depends(_bearer),
                     db: Session = Depends(get_db)) -> User:
    """Signed-in user even if a password change is pending (for /auth/me and /auth/change-password)."""
    return _user_from_token(creds, db)


def require_role(*roles: str):
    """FastAPI dependency factory: allow only these roles (ADMIN is always allowed)."""
    def check(user: User = Depends(current_user)) -> User:
        if user.role != "ADMIN" and user.role not in roles:
            raise HTTPException(403, f"Your role ({user.role.lower()}) can't do this.")
        return user
    return check


# ---------------------------------------------------------------- login
def _locked(username: str) -> bool:
    now = time.monotonic()
    recent = [t for t in _failures.get(username, []) if now - t < LOCK_SECONDS]
    _failures[username] = recent
    return len(recent) >= MAX_FAILURES


def find_user(db: Session, login: str) -> User | None:
    """Sign in with an email address (or, as a fallback, the username)."""
    login = login.strip().lower()
    if "@" in login:
        return db.scalar(select(User).where(User.email == login))
    return db.scalar(select(User).where(User.username == login))


def authenticate(db: Session, login: str, password: str) -> User:
    key = login.strip().lower()
    if _locked(key):
        log_event("login_locked", login=key)
        raise HTTPException(429, "Too many failed attempts. Try again in 5 minutes.")
    user = find_user(db, key)
    if user is None or not user.is_active or not verify_password(password, user.password_hash):
        _failures.setdefault(key, []).append(time.monotonic())
        log_event("login_failed", login=key)
        raise _unauthorized("Wrong email or password.")
    _failures.pop(key, None)
    log_event("login_password_ok", username=user.username, role=user.role)
    return user


def needs_two_factor(user: User) -> bool:
    return settings.two_factor_enabled and user.role in ("REVIEWER", "ADMIN")


def mask_email(email: str) -> str:
    local, _, domain = email.partition("@")
    return local[:2] + "•••" + "@" + domain


def _code_hash(challenge_id: str, code: str) -> str:
    return hmac.new(_secret().encode(), f"{challenge_id}:{code}".encode(), hashlib.sha256).hexdigest()


def start_two_factor(db: Session, user: User) -> LoginChallenge:
    """Create a challenge and email a 6-digit code. The code itself is never stored or logged."""
    if not user.email:
        raise HTTPException(409, "This account has no email address for sign-in codes. Ask an admin.")
    code = f"{secrets.randbelow(10**6):06d}"
    ch = LoginChallenge(user_id=user.user_id, code_hash="",
                        expires_at=datetime.now(timezone.utc) + timedelta(minutes=CODE_MINUTES))
    db.add(ch)
    db.flush()
    ch.code_hash = _code_hash(ch.challenge_id, code)
    db.commit()
    text = (f"Your ClaimSense sign-in code is {code}.\n\nIt expires in {CODE_MINUTES} minutes. "
            "If you didn't try to sign in, you can ignore this email.")
    html = mailer.wrap_html("Your sign-in code",
                            f'<p>Use this code to finish signing in:</p><p style="font-size:30px;letter-spacing:6px;'
                            f'font-weight:700;margin:10px 0">{code}</p><p>It expires in {CODE_MINUTES} minutes. '
                            "If you didn't try to sign in, you can ignore this email.</p>")
    if not mailer.send(user.email, f"ClaimSense sign-in code: {code}", text, html, kind="TWO_FACTOR",
                       actor=user.username, log_subject="ClaimSense sign-in code"):
        raise HTTPException(503, "We couldn't send your sign-in code by email. Try again shortly.")
    log_event("two_factor_sent", username=user.username)
    return ch


def verify_two_factor(db: Session, challenge_id: str, code: str) -> User:
    ch = db.get(LoginChallenge, challenge_id)
    now = datetime.now(timezone.utc)
    expires = ch.expires_at if ch and ch.expires_at.tzinfo else (
        ch.expires_at.replace(tzinfo=timezone.utc) if ch else now)
    if ch is None or ch.used or expires < now:
        raise _unauthorized("This code has expired. Please sign in again.")
    if ch.attempts >= CODE_ATTEMPTS:
        raise HTTPException(429, "Too many wrong codes. Please sign in again.")
    ch.attempts += 1
    if not hmac.compare_digest(ch.code_hash, _code_hash(ch.challenge_id, code.strip())):
        db.commit()
        log_event("two_factor_failed", user_id=ch.user_id)
        raise _unauthorized("That code isn't right.")
    ch.used = True
    db.commit()
    user = db.get(User, ch.user_id)
    if user is None or not user.is_active:
        raise _unauthorized("This account is not active.")
    log_event("login", username=user.username, role=user.role, two_factor=True)
    return user


def temp_password() -> str:
    return "-".join(secrets.token_urlsafe(4)[:4] for _ in range(3)) + str(secrets.randbelow(10))


def reset_lockouts() -> None:
    _failures.clear()


def ensure_demo_users(db: Session) -> None:
    """Create the three demo accounts if there are no users yet (fresh database)."""
    if db.scalar(select(User).limit(1)) is not None:
        return
    password = settings.demo_password
    if not password:
        password = "ClaimSense@2026"
        log_event("demo_password_default", warning="DEMO_PASSWORD not set; using the documented default. "
                                                   "Set DEMO_PASSWORD in .env before deploying.")
    from ..migrations import demo_email
    for username, name, role in DEMO_USERS:
        db.add(User(username=username, email=demo_email(username), full_name=name, role=role,
                    password_hash=hash_password(password)))
    db.commit()
