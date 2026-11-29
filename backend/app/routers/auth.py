"""Sign in (email + password, then an emailed code for reviewers and admins), and account basics."""
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from ..config import settings
from ..db import get_db
from ..models import AuditEvent, User
from ..services.auth import (authenticate, create_token, current_user_any, hash_password, mask_email,
                             needs_two_factor, start_two_factor, verify_password, verify_two_factor)

router = APIRouter(prefix="/auth", tags=["auth"])


class LoginIn(BaseModel):
    # "username" kept as the field name for compatibility; it accepts an email address or a username
    username: str = Field(min_length=2, max_length=200)
    password: str = Field(min_length=1, max_length=200)


class CodeIn(BaseModel):
    challenge_id: str = Field(min_length=10, max_length=36)
    code: str = Field(min_length=6, max_length=6, pattern=r"^\d{6}$")


class PasswordIn(BaseModel):
    current_password: str = Field(min_length=1, max_length=200)
    new_password: str = Field(min_length=10, max_length=200)


def user_out(u: User) -> dict:
    return {"username": u.username, "email": u.email, "full_name": u.full_name, "role": u.role,
            "must_change_password": bool(u.must_change_password)}


def _signed_in(u: User) -> dict:
    return {"access_token": create_token(u), "token_type": "bearer",
            "expires_in_minutes": settings.auth_token_minutes, "user": user_out(u)}


@router.post("/login")
def login(body: LoginIn, db: Session = Depends(get_db)):
    user = authenticate(db, body.username, body.password)
    if needs_two_factor(user):
        ch = start_two_factor(db, user)
        return {"two_factor_required": True, "challenge_id": ch.challenge_id, "sent_to": mask_email(user.email)}
    return _signed_in(user)


@router.post("/verify-code")
def verify_code(body: CodeIn, db: Session = Depends(get_db)):
    return _signed_in(verify_two_factor(db, body.challenge_id, body.code))


@router.get("/me")
def me(user: User = Depends(current_user_any)):
    return user_out(user)


@router.post("/change-password")
def change_password(body: PasswordIn, user: User = Depends(current_user_any), db: Session = Depends(get_db)):
    if not verify_password(body.current_password, user.password_hash):
        raise HTTPException(400, "Your current password isn't right.")
    if body.new_password == body.current_password:
        raise HTTPException(400, "Choose a new password that's different from the current one.")
    user.password_hash = hash_password(body.new_password)
    user.must_change_password = False
    db.add(AuditEvent(actor_code=user.username, entity_type="user", entity_id=str(user.user_id),
                      action="PASSWORD_CHANGED"))
    db.commit()
    return user_out(user)
