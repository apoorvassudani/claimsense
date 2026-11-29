"""Sending email through Gmail SMTP (App Password), with every attempt logged.

- Never blocks or breaks the main flow: alerts are sent in a background thread; failures are recorded.
- Never logs secret contents (codes, passwords): only kind, recipient, subject, status and error category.
- Without SMTP settings, nothing is sent and the attempt is recorded as FAILED (email_not_configured).
"""
import smtplib
import ssl
import threading
from email.message import EmailMessage
from email.utils import formataddr

from ..config import settings
from ..db import SessionLocal
from ..models import EmailEvent
from ..observability import log_event



class EmailError(Exception):
    category = "email_error"


def _transport(msg: EmailMessage) -> None:
    """Real delivery. Tests swap this function out."""
    ctx = ssl.create_default_context()
    with smtplib.SMTP(settings.smtp_host, settings.smtp_port, timeout=15) as smtp:
        if settings.smtp_starttls:
            smtp.starttls(context=ctx)
            smtp.login(settings.smtp_username, settings.smtp_password)
        smtp.send_message(msg)


def _record(kind: str, to: str, subject: str, status: str, error: str | None, actor: str | None) -> None:
    try:
        with SessionLocal() as db:
            db.add(EmailEvent(kind=kind, recipient=to, subject=subject[:200], status=status, error_type=error,
                              actor_code=actor))
            db.commit()
    except Exception:  # logging an email must never break anything
        pass
    log_event("email", kind=kind, recipient=to, status=status, error_category=error)


def send(to: str, subject: str, text: str, html: str | None = None, kind: str = "OTHER",
         actor: str | None = None, log_subject: str | None = None) -> bool:
    """Send one email now. Returns True if delivered to the SMTP server.
    log_subject replaces the subject in the log when the real subject contains a secret (a sign-in code)."""
    logged = log_subject or subject
    if not settings.email_enabled:
        _record(kind, to, logged, "FAILED", "email_not_configured", actor)
        return False
    msg = EmailMessage()
    msg["From"] = formataddr((settings.smtp_from_name, settings.smtp_username))
    msg["To"] = to
    msg["Subject"] = subject
    msg.set_content(text)
    if html:
        msg.add_alternative(html, subtype="html")
    try:
        _transport(msg)
    except smtplib.SMTPAuthenticationError:
        _record(kind, to, logged, "FAILED", "smtp_auth", actor)
        return False
    except (smtplib.SMTPException, OSError) as exc:
        _record(kind, to, logged, "FAILED", f"smtp_{type(exc).__name__}"[:60], actor)
        return False
    _record(kind, to, logged, "SENT", None, actor)
    return True


def send_later(to: str, subject: str, text: str, html: str | None = None, kind: str = "OTHER",
               actor: str | None = None) -> None:
    """Send in a background thread so the request returns immediately."""
    threading.Thread(target=send, args=(to, subject, text, html, kind, actor), daemon=True).start()


def wrap_html(title: str, body_html: str) -> str:
    """A simple, consistent email layout."""
    return f"""<div style="font-family:Segoe UI,Arial,sans-serif;max-width:620px;margin:auto;color:#1b2a41">
<div style="background:#1b2a41;color:#fff;padding:14px 18px;font-weight:600">ClaimSense</div>
<div style="padding:18px;border:1px solid #d7dde6;border-top:0">
<h2 style="margin:0 0 12px;font-size:18px">{title}</h2>{body_html}
<p style="color:#6b7686;font-size:12px;margin-top:22px">Educational project on synthetic data. People make the
decisions.</p></div></div>"""
