"""Email sign-in, two-factor codes, invitations, claim summaries and alerts (SMTP replaced by a fake)."""
import re

import pytest
from sqlalchemy import create_engine, inspect, text

from app.config import settings
from app.db import SessionLocal
from app.models import EmailEvent, User
from app.services import mailer, notify
from tests.test_api import make_claim, upload

PW = "test-pass-123"


@pytest.fixture
def outbox(monkeypatch):
    """Turn email on with a fake transport; alerts are sent synchronously so tests can read them."""
    sent = []
    monkeypatch.setattr(settings, "smtp_username", "sender@example.com")
    monkeypatch.setattr(settings, "smtp_password", "app-password")
    monkeypatch.setattr(settings, "email_alerts", True)
    monkeypatch.setattr(mailer, "_transport", lambda msg: sent.append(msg))
    monkeypatch.setattr(mailer, "send_later", lambda *a, **k: mailer.send(*a, **k))
    notify.reset_cooldowns()
    with SessionLocal() as db:
        for u in db.query(User):
            u.email = f"{u.username}@example.com"
        db.commit()
    return sent


def login(client, who, password=PW):
    return client.post("/auth/login", json={"username": who, "password": password})


def code_from(msg):
    return re.search(r"\b(\d{6})\b", msg["Subject"]).group(1)


def test_sign_in_with_email_address(client):
    del client.headers["Authorization"]
    r = login(client, "intake@claimsense.local")          # demo account email when no DEMO_EMAIL_BASE is set
    assert r.status_code == 200 and r.json()["user"]["role"] == "INTAKE"


def test_two_factor_for_reviewers(client, outbox):
    del client.headers["Authorization"]
    r = login(client, "reviewer01@example.com").json()
    assert r["two_factor_required"] and "access_token" not in r and r["sent_to"].endswith("@example.com")
    code = code_from(outbox[-1])
    assert client.post("/auth/verify-code", json={"challenge_id": r["challenge_id"], "code": "000000" if code != "000000"
                                                  else "111111"}).status_code == 401
    ok = client.post("/auth/verify-code", json={"challenge_id": r["challenge_id"], "code": code})
    assert ok.status_code == 200 and ok.json()["user"]["role"] == "REVIEWER"
    # a code works once
    assert client.post("/auth/verify-code", json={"challenge_id": r["challenge_id"], "code": code}).status_code == 401
    # the code is never stored in the email log
    with SessionLocal() as db:
        logged = db.query(EmailEvent).filter_by(kind="TWO_FACTOR").all()
        assert logged and all(code not in e.subject for e in logged)


def test_too_many_wrong_codes(client, outbox):
    del client.headers["Authorization"]
    r = login(client, "reviewer01@example.com").json()
    real = code_from(outbox[-1])
    wrong = "123456" if real != "123456" else "654321"
    for _ in range(5):
        client.post("/auth/verify-code", json={"challenge_id": r["challenge_id"], "code": wrong})
    assert client.post("/auth/verify-code", json={"challenge_id": r["challenge_id"], "code": real}).status_code == 429


def test_intake_signs_in_without_a_code(client, outbox):
    del client.headers["Authorization"]
    assert "access_token" in login(client, "intake01@example.com").json()


def test_invited_user_must_change_password(client, outbox):
    r = client.post("/admin/users", json={"full_name": "Test Teacher", "email": "teacher@example.org",
                                          "role": "INTAKE"})
    assert r.status_code == 201 and r.json()["invitation_sent"] and "temporary_password" not in r.json()
    invite = outbox[-1].get_body(("plain",)).get_content()
    temp = re.search(r"Temporary password: (\S+)", invite).group(1)
    del client.headers["Authorization"]
    token = login(client, "teacher@example.org", temp).json()["access_token"]
    client.headers["Authorization"] = f"Bearer {token}"
    assert client.get("/claims").status_code == 403                    # must set a new password first
    assert client.get("/auth/me").json()["must_change_password"] is True
    assert client.post("/auth/change-password", json={"current_password": temp,
                                                       "new_password": "a-new-pass-123"}).status_code == 200
    assert client.get("/claims").status_code == 200


def test_invite_without_email_shows_temporary_password_once(client):
    r = client.post("/admin/users", json={"full_name": "No Mail", "email": "nomail@example.org", "role": "INTAKE"})
    assert r.status_code == 201 and not r.json()["invitation_sent"] and r.json()["temporary_password"]


def test_only_admins_manage_users(client):
    del client.headers["Authorization"]
    client.headers["Authorization"] = "Bearer " + login(client, "reviewer01").json()["access_token"]
    assert client.post("/admin/users", json={"full_name": "X Y", "email": "x@example.org",
                                             "role": "ADMIN"}).status_code == 403


def test_email_claim_summary(client, outbox):
    cid = make_claim(client)
    upload(client, cid)
    assert client.post(f"/claims/{cid}/email", json={"to": "teacher@example.org"}).status_code == 409  # not verified
    client.post(f"/claims/{cid}/process")
    r = client.post(f"/claims/{cid}/email", json={"to": "teacher@example.org"})
    assert r.status_code == 200
    msg = outbox[-1]
    assert msg["To"] == "teacher@example.org" and "CLM-T1" in msg["Subject"]
    assert "Open the claim" in msg.get_body(("plain",)).get_content()


def test_review_alert_once_per_transition(client, outbox):
    cid = make_claim(client, amount=900000)                             # above the sum insured: HIGH risk
    upload(client, cid)
    client.post(f"/claims/{cid}/process")                               # becomes NEEDS_REVIEW
    alerts = [m for m in outbox if m["Subject"].startswith("Needs review")]
    assert alerts and {m["To"] for m in alerts} >= {"reviewer01@example.com", "admin01@example.com"}
    n = len(outbox)
    client.post(f"/claims/{cid}/process")                               # still NEEDS_REVIEW: no new alert
    assert not [m for m in outbox[n:] if m["Subject"].startswith("Needs review")]


def test_bulk_jobs_send_no_alerts(client, outbox, monkeypatch):
    monkeypatch.setattr(settings, "email_alerts", False)
    cid = make_claim(client, amount=900000)
    upload(client, cid)
    client.post(f"/claims/{cid}/process")
    assert not [m for m in outbox if m["Subject"].startswith("Needs review")]


def test_ai_failure_alert_with_cooldown(client, outbox, monkeypatch):
    monkeypatch.setattr(settings, "simulate_failure", "timeout")
    for i in range(3):
        cid = make_claim(client, number=f"CLM-F{i}")
        upload(client, cid, name=f"f{i}.txt", text=f"INVOICE F{i}\\nTotal: {i}00")
        client.post(f"/claims/{cid}/process")
    alerts = [m for m in outbox if m["Subject"].startswith("ClaimSense alert: high failure rate")]
    assert len(alerts) == 1                                             # one email despite repeated failures


def test_migration_adds_columns_to_an_old_database(tmp_path, monkeypatch):
    from app import migrations
    eng = create_engine(f"sqlite:///{tmp_path / 'old.db'}")
    with eng.begin() as c:
        c.execute(text("CREATE TABLE users (user_id INTEGER PRIMARY KEY, username VARCHAR(20), full_name VARCHAR(100),"
                       " role VARCHAR(10), password_hash VARCHAR(200), is_active BOOLEAN, created_at TIMESTAMP)"))
        c.execute(text("INSERT INTO users (username, full_name, role, password_hash, is_active) "
                       "VALUES ('reviewer01', 'R', 'REVIEWER', 'x', 1)"))
    monkeypatch.setattr(settings, "demo_email_base", "someone@gmail.com")
    migrations.apply(eng)
    migrations.apply(eng)                                               # safe to run twice
    cols = {c["name"] for c in inspect(eng).get_columns("users")}
    assert {"email", "must_change_password"} <= cols
    with eng.connect() as c:
        assert c.execute(text("SELECT email FROM users")).scalar() == "someone+reviewer@gmail.com"
