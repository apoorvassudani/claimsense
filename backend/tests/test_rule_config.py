"""Rules as versioned configuration: admins change settings, claims record the version that scored them."""
import copy

from app.db import SessionLocal
from app.models import AuditEvent, Claim
from app.services.rules import DEFAULT_SETTINGS
from tests.test_api import make_claim, upload


def rules(client):
    return client.get("/admin/rules").json()


def save(client, settings, note="test change"):
    return client.post("/admin/rules", json={"settings": settings, "note": note})


def late_claim(client, number):
    """A claim reported 20 days after the incident: late only if the deadline is under 20 days."""
    r = client.post("/claims", json={"claim_number": number, "policy_number": "POL-M-001", "claimant_code": "C001",
                                     "claim_type": "MOTOR", "incident_date": "2026-02-10",
                                     "reported_date": "2026-03-02", "claimed_amount": 40000})
    cid = r.json()["claim_id"]
    upload(client, cid)
    return cid


def flags(client, cid):
    return {f["rule_code"] for f in client.get(f"/claims/{cid}").json()["findings"]}


def test_version_one_is_the_tuned_default(client):
    r = rules(client)
    assert r["active_version"] == 1 and r["settings"] == DEFAULT_SETTINGS
    assert len(r["catalog"]) == 14 and r["history"][0]["note"].startswith("Default")


def test_policy_change_applies_and_is_recorded(client):
    cid = late_claim(client, "CLM-L1")
    client.post(f"/claims/{cid}/process")
    assert "LATE_REPORTING" not in flags(client, cid)                       # 20 days is within 30
    new = copy.deepcopy(rules(client)["settings"])
    new["params"]["late_reporting_days"] = 15
    r = save(client, new, "Policy change: report within 15 days")
    assert r.status_code == 201 and r.json()["version"] == 2
    assert r.json()["changes"] == ["Days allowed to report: 30 → 15"]
    body = client.post(f"/claims/{cid}/process").json()
    assert "LATE_REPORTING" in flags(client, cid)                           # now late under v2
    detail = client.get(f"/claims/{cid}").json()
    assert detail["rule_set_version"] == 2
    finding = next(f for f in detail["findings"] if f["rule_code"] == "LATE_REPORTING")
    assert "15 days" in finding["message"]
    # restore the defaults: version 1 again, and the flag goes away on re-verification
    assert client.post("/admin/rules/1/activate").json()["active_version"] == 1
    client.post(f"/claims/{cid}/process")
    assert "LATE_REPORTING" not in flags(client, cid)
    assert client.get(f"/claims/{cid}").json()["rule_set_version"] == 1
    with SessionLocal() as db:
        actions = {a.action for a in db.query(AuditEvent).filter_by(entity_type="rule_set")}
        assert {"RULES_SAVED_V2", "RULES_ACTIVATED_V1"} <= actions


def test_turning_a_rule_off_and_changing_severity_change_the_score(client):
    cid = make_claim(client, amount=900000)                                 # above the sum insured: HIGH, 40
    upload(client, cid)
    base = client.post(f"/claims/{cid}/process").json()["risk_score"]
    s = copy.deepcopy(rules(client)["settings"])
    s["rules"]["OVER_SUM_INSURED"]["severity"] = "MEDIUM"
    save(client, s, "Over sum insured is medium")
    assert client.post(f"/claims/{cid}/process").json()["risk_score"] == base - 20
    s["rules"]["OVER_SUM_INSURED"]["enabled"] = False
    save(client, s, "Over sum insured off")
    client.post(f"/claims/{cid}/process")
    assert "OVER_SUM_INSURED" not in flags(client, cid)


def test_required_documents_and_threshold_are_configurable(client):
    cid = make_claim(client)
    upload(client, cid)                                                     # invoice only
    client.post(f"/claims/{cid}/process")
    assert "MISSING_DOCUMENT" in flags(client, cid)
    s = copy.deepcopy(rules(client)["settings"])
    s["required_docs"]["MOTOR"] = ["INVOICE"]
    save(client, s, "Invoice is enough for motor")
    assert "MISSING_DOCUMENT" not in (client.post(f"/claims/{cid}/process") and flags(client, cid))


def test_invalid_or_unchanged_settings_are_rejected(client):
    s = copy.deepcopy(rules(client)["settings"])
    assert save(client, s).status_code == 409                               # nothing changed
    bad = copy.deepcopy(s); bad["high_from"] = 10
    assert save(client, bad).status_code == 422                             # high below the review threshold
    bad = copy.deepcopy(s); bad["required_docs"]["MOTOR"] = ["PASSPORT"]
    assert save(client, bad).status_code == 422
    bad = copy.deepcopy(s); del bad["rules"]["SHARED_PHONE"]
    assert save(client, bad).status_code == 422
    bad = copy.deepcopy(s); bad["params"]["late_reporting_days"] = 0
    assert save(client, bad).status_code == 422


def test_only_admins_manage_rules(client):
    del client.headers["Authorization"]
    tok = client.post("/auth/login", json={"username": "reviewer01", "password": "test-pass-123"}).json()["access_token"]
    client.headers["Authorization"] = f"Bearer {tok}"
    assert client.get("/admin/rules").status_code == 403
    assert client.post("/admin/rules/1/activate").status_code == 403


def test_reverify_open_claims_under_new_rules(client):
    cid = late_claim(client, "CLM-L2")
    client.post(f"/claims/{cid}/process")
    s = copy.deepcopy(rules(client)["settings"])
    s["params"]["late_reporting_days"] = 10
    save(client, s, "Report within 10 days")
    r = client.post("/admin/rules/reverify", params={"wait": "true"}).json()
    assert r["total"] >= 1 and r["done"] == r["total"] and r["changed"] >= 1 and r["version"] == 2
    assert "LATE_REPORTING" in flags(client, cid)
    with SessionLocal() as db:
        assert db.get(Claim, cid).rule_set_version == 2


def test_admin_resets_a_password(client):
    users = client.get("/admin/users").json()
    reviewer = next(u for u in users if u["username"] == "reviewer01")
    r = client.post(f"/admin/users/{reviewer['user_id']}/reset-password").json()
    temp = r["temporary_password"]
    del client.headers["Authorization"]
    login = client.post("/auth/login", json={"username": "reviewer01", "password": temp}).json()
    client.headers["Authorization"] = f"Bearer {login['access_token']}"
    assert client.get("/auth/me").json()["must_change_password"] is True
    assert client.get("/claims").status_code == 403
