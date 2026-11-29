"""What ClaimSense emails, and to whom.

- Claim summary: a reviewer sends one claim's result (flags, briefing, policy clauses) to any address.
- Review alert: when a claim newly needs review, reviewers and admins are told.
- AI alert: when 3 of the last 10 AI calls failed, or a call was slower than SLOW_CALL_MS, admins are told
  (at most once per 15 minutes per alert type).
Alerts go out in the background and never affect the claim. Bulk jobs (seed, stress test) switch them off.
"""
import html as h
import time

from sqlalchemy import select
from sqlalchemy.orm import Session

from ..config import settings
from ..models import AIRun, Claim, User
from . import mailer
from .reviewer_summary import latest_summary

COOLDOWN_S = 15 * 60
_last_alert: dict[str, float] = {}
SEVERITY_ORDER = {"HIGH": 0, "MEDIUM": 1, "LOW": 2}


def _has_inbox(email: str | None) -> bool:
    return bool(email) and not email.endswith("@claimsense.local")


def alert_recipients(db: Session, roles=("REVIEWER", "ADMIN")) -> list[str]:
    emails = {u.email for u in db.scalars(select(User).where(User.is_active, User.role.in_(roles)))
              if _has_inbox(u.email)}
    emails |= {e.strip().lower() for e in settings.alert_emails.split(",") if e.strip()}
    return sorted(emails)


def _link(claim: Claim) -> str:
    return f"{settings.app_base_url.rstrip('/')}/claims/{claim.claim_id}"


def claim_summary(db: Session, claim: Claim) -> tuple[str, str, str]:
    """(subject, plain text, html) describing one claim's verification result."""
    findings = sorted(claim.findings, key=lambda f: SEVERITY_ORDER.get(f.severity, 3))
    brief = latest_summary(db, claim.claim_id)
    subject = f"Claim {claim.claim_number}: risk {claim.risk_score if claim.risk_score is not None else '-'} " \
              f"({(claim.risk_level or 'not verified').lower()})"
    lines = [f"Claim {claim.claim_number} · {claim.claim_type.lower()} · claimant {claim.claimant.full_name}",
             f"Claimed ₹{claim.claimed_amount:,.2f} · status {claim.status.replace('_', ' ').lower()}",
             f"Risk score {claim.risk_score} ({claim.risk_level})", ""]
    rows = []
    for f in findings:
        clause = (f.evidence or {}).get("policy_clause")
        cl = f" [policy {clause['clause_id']}: {clause['title']}]" if clause else ""
        lines.append(f"- {f.severity}: {f.message}{cl}")
        rows.append(f'<tr><td style="padding:4px 8px;font-weight:600">{h.escape(f.severity)}</td>'
                    f'<td style="padding:4px 8px">{h.escape(f.message)}'
                    + (f'<br/><span style="color:#6b7686">Policy {h.escape(clause["clause_id"])}: '
                       f'{h.escape(clause["title"])}</span>' if clause else "") + "</td></tr>")
    if not findings:
        lines.append("No red flags.")
    if brief:
        lines += ["", "AI reviewer briefing:", brief.summary] + [f"* {s}" for s in brief.next_steps]
    lines += ["", f"Open the claim: {_link(claim)}", "", "AI drafts on synthetic data; a person makes the decision."]
    body = (f"<p><b>{h.escape(claim.claim_number)}</b> · {h.escape(claim.claim_type.lower())} · "
            f"{h.escape(claim.claimant.full_name)}<br/>Claimed ₹{claim.claimed_amount:,.2f} · "
            f"status {h.escape(claim.status.replace('_', ' ').lower())}</p>"
            f'<p style="font-size:22px;font-weight:700;margin:6px 0">Risk {claim.risk_score} · '
            f"{h.escape(claim.risk_level or '-')}</p>"
            + (f'<table style="border-collapse:collapse;font-size:14px">{"".join(rows)}</table>' if rows
               else "<p>No red flags.</p>")
            + (f'<h3 style="font-size:15px;margin:16px 0 6px">AI reviewer briefing</h3><p>{h.escape(brief.summary)}</p>'
               + "".join(f"<li>{h.escape(s)}</li>" for s in brief.next_steps) if brief else "")
            + f'<p style="margin-top:16px"><a href="{_link(claim)}">Open the claim in ClaimSense</a></p>')
    return subject, "\n".join(lines), mailer.wrap_html("Claim verification result", body)


def send_claim_summary(db: Session, claim: Claim, to: str, actor: str) -> bool:
    subject, text, html = claim_summary(db, claim)
    return mailer.send(to, subject, text, html, kind="CLAIM_SUMMARY", actor=actor)


def review_alert(db: Session, claim: Claim) -> int:
    """Tell reviewers a claim newly needs review. Returns how many emails were queued."""
    if not (settings.email_alerts and settings.email_enabled):
        return 0
    subject, text, html = claim_summary(db, claim)
    subject = f"Needs review: {subject}"
    to = alert_recipients(db)
    for addr in to:
        mailer.send_later(addr, subject, text, html, kind="REVIEW_ALERT")
    return len(to)


def ai_alert_check(db: Session) -> list[str]:
    """Email admins when the monitoring alerts fire (with a cooldown). Returns the alert codes sent."""
    if not (settings.email_alerts and settings.email_enabled):
        return []
    last10 = list(db.scalars(select(AIRun).order_by(AIRun.created_at.desc()).limit(10)))
    fired = []
    failed = [r for r in last10 if r.status == "FAILED"]
    if len(failed) >= 3:
        fired.append(("HIGH_FAILURE_RATE", f"{len(failed)} of the last 10 AI calls failed "
                      f"({', '.join(sorted({r.error_type or 'unknown' for r in failed}))})."))
    slow = [r for r in last10[:3] if (r.latency_ms or 0) > settings.slow_call_ms]
    if slow:
        fired.append(("SLOW_CALL", f"{len(slow)} recent AI call(s) took longer than {settings.slow_call_ms} ms "
                      f"(slowest {max(r.latency_ms for r in slow)} ms)."))
    sent = []
    now = time.monotonic()
    for code, message in fired:
        if now - _last_alert.get(code, -COOLDOWN_S) < COOLDOWN_S:
            continue
        _last_alert[code] = now
        link = f"{settings.app_base_url.rstrip('/')}/monitoring"
        for addr in alert_recipients(db, roles=("ADMIN",)):
            mailer.send_later(addr, f"ClaimSense alert: {code.replace('_', ' ').lower()}",
                              f"{message}\n\nMonitoring: {link}",
                              mailer.wrap_html("AI monitoring alert", f"<p>{h.escape(message)}</p>"
                                               f'<p><a href="{link}">Open monitoring</a></p>'), kind="AI_ALERT")
        sent.append(code)
    return sent


def reset_cooldowns() -> None:
    _last_alert.clear()
