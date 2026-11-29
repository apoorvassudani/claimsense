"""Failure simulation switched at runtime by admins, and scoped monitoring metrics."""
from datetime import datetime, timedelta, timezone

from app.config import settings
from app.db import SessionLocal
from app.models import AIRun, AppSetting, AuditEvent
from app.services import llm, runtime
from tests.test_api import make_claim, upload


def test_admin_switches_failure_simulation(client):
    r = client.put("/admin/simulation", json={"mode": "timeout"})
    assert r.status_code == 200 and r.json()["mode"] == "timeout"
    assert client.get("/health").json()["simulation"] == "timeout"
    cid = make_claim(client)
    upload(client, cid)
    body = client.post(f"/claims/{cid}/process").json()
    ext = next(x for x in body["runs"] if x["task"] == "EXTRACTION")
    assert ext["status"] == "FAILED" and ext["error_type"] == "timeout"
    assert client.get("/observability/metrics").json()["simulation"] == "timeout"
    client.put("/admin/simulation", json={"mode": ""})                  # back to normal
    assert client.get("/health").json()["simulation"] is None
    body = client.post(f"/claims/{cid}/process").json()                  # the failed document is retried
    assert any(x["task"] == "EXTRACTION" and x["status"] == "SUCCESS" for x in body["runs"])
    with SessionLocal() as db:
        assert db.get(AppSetting, runtime.SIMULATION_KEY).value == ""
        actions = {a.action for a in db.query(AuditEvent).filter_by(entity_type="settings")}
        assert {"SIMULATION_TIMEOUT", "SIMULATION_OFF"} <= actions


def test_only_admins_and_known_modes(client):
    assert client.put("/admin/simulation", json={"mode": "explode"}).status_code == 422
    del client.headers["Authorization"]
    tok = client.post("/auth/login", json={"username": "reviewer01", "password": "test-pass-123"}).json()["access_token"]
    client.headers["Authorization"] = f"Bearer {tok}"
    assert client.put("/admin/simulation", json={"mode": "timeout"}).status_code == 403


def test_simulation_survives_a_restart(client):
    client.put("/admin/simulation", json={"mode": "quota"})
    settings.simulate_failure = ""                                       # as if the process restarted
    with SessionLocal() as db:
        runtime.load(db)
    assert settings.simulate_failure == "quota"
    settings.simulate_failure = ""


def test_invalid_response_simulation_works_with_the_live_provider(monkeypatch):
    monkeypatch.setattr(settings, "llm_provider", "azure")
    monkeypatch.setattr(settings, "simulate_failure", "malformed")
    called = []
    monkeypatch.setattr(llm.httpx, "post", lambda *a, **k: called.append(1))
    assert llm.complete_json("s", "u", "d").text == "{not valid json" and not called


def _run(db, model, task="EXTRACTION", status="SUCCESS", ms=100, age_h=0, claim_id=None):
    db.add(AIRun(claim_id=claim_id, task=task, trace_id="t" * 32, model_id=model, prompt_version="v", status=status, latency_ms=ms,
                 created_at=datetime.now(timezone.utc) - timedelta(hours=age_h)))


def test_metrics_follow_the_scope(client):
    cid = make_claim(client)
    with SessionLocal() as db:
        for _ in range(5):
            _run(db, "mock:offline-extractor", ms=1, claim_id=cid)
        _run(db, "azure:gpt-4.1-mini", ms=2500, claim_id=cid)
        _run(db, "azure:gpt-4.1-mini", task="SUMMARY", ms=3000, status="FAILED", claim_id=cid)
        _run(db, "azure:gpt-4.1-mini", ms=2000, age_h=48, claim_id=cid)
        db.commit()
    auto = client.get("/observability/metrics").json()                  # live runs exist: offline hidden
    assert auto["scope"]["offline_excluded"] and auto["total_runs"] == 3 and auto["p95_latency_ms"] >= 2500
    everything = client.get("/observability/metrics", params={"exclude_offline": "0"}).json()
    assert everything["total_runs"] == 8 and "mock:offline-extractor" in everything["all_models"]
    day = client.get("/observability/metrics", params={"hours": 24}).json()
    assert day["total_runs"] == 2 and day["failed"] == 1
    briefings = client.get("/observability/metrics", params={"task": "SUMMARY"}).json()
    assert briefings["total_runs"] == 1 and briefings["error_rate"] == 1.0
    runs = client.get("/observability/runs", params={"hours": 24, "limit": 50}).json()
    assert {r["model_id"] for r in runs} == {"azure:gpt-4.1-mini"} and len(runs) == 2
