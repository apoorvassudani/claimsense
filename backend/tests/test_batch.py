"""Batch upload: several documents at once, types detected automatically, verification once for the bundle."""
from app.db import SessionLocal
from app.models import Document
from app.services.doc_classify import detect
from tests.test_api import make_claim

INVOICE = "ARCLIGHT CAR CLINIC\nTAX INVOICE\nInvoice No: ARC/00099\nGSTIN: 07AABKT1703K1Z1\nLabour charges 2,000\nTotal: 40000"
POLICE = ("ACCIDENT REPORT - TRAFFIC POLICE, NEW DELHI\nRPT NO: TR/NEW/2025/6332\nTHANK YOU FOR YOUR BUSINESS!\n"
          "REMARKS: SIDE COLLISION WHILE TURNING.")
FORM = "MOTOR CLAIM FORM\nClaimant declaration\nNature of loss: collision\nPolicy No: POL-M-001"
BILL = "CITY HOSPITAL\nFINAL BILL\nPatient: A. Rao\nAdmission: 02 Feb 2026\nDischarge: 05 Feb 2026\nPharmacy 1,200"


def test_detects_document_types():
    assert detect(INVOICE)[0] == "INVOICE"
    assert detect(POLICE)[0] == "POLICE_REPORT"          # the stray invoice-style line doesn't fool it
    assert detect(FORM)[0] == "CLAIM_FORM"
    assert detect(BILL)[0] == "MEDICAL_BILL"
    assert detect("Lorem ipsum dolor sit amet")[0] == "OTHER"
    assert detect("Scan 1", "CLM-1_2_invoice.png")[0] == "INVOICE"   # the file name helps when text is thin


def files(*items):
    return [("files", (name, text.encode(), "text/plain")) for name, text in items]


def test_batch_upload_and_verify_once(client):
    cid = make_claim(client)
    r = client.post(f"/claims/{cid}/documents/batch", data={"verify": "true"},
                    files=files(("a.txt", INVOICE), ("b.txt", POLICE), ("c.txt", FORM), ("virus.exe", "x"),
                                ("a-copy.txt", INVOICE)))
    assert r.status_code == 200, r.text
    body = r.json()
    status = {x["filename"]: x["status"] for x in body["results"]}
    assert status == {"a.txt": "uploaded", "b.txt": "uploaded", "c.txt": "uploaded", "virus.exe": "failed",
                      "a-copy.txt": "skipped"}                     # one bad file doesn't stop the others
    types = {x["filename"]: x["document"]["doc_type"] for x in body["results"] if x["status"] == "uploaded"}
    assert types == {"a.txt": "INVOICE", "b.txt": "POLICE_REPORT", "c.txt": "CLAIM_FORM"}
    assert all(x["document"]["type_source"] == "AUTO" for x in body["results"] if x["status"] == "uploaded")
    assert body["verification"] and body["verification"]["risk_level"] in ("LOW", "MEDIUM", "HIGH")
    rules = {f["rule_code"] for f in client.get(f"/claims/{cid}").json()["findings"]}
    assert "MISSING_DOCUMENT" not in rules                         # all three motor documents arrived together


def test_batch_limits_and_repeat_upload(client):
    cid = make_claim(client)
    too_many = files(*[(f"f{i}.txt", f"INVOICE {i}\nTotal: {i}") for i in range(11)])
    assert client.post(f"/claims/{cid}/documents/batch", files=too_many).status_code == 422
    client.post(f"/claims/{cid}/documents/batch", files=files(("a.txt", INVOICE)))
    again = client.post(f"/claims/{cid}/documents/batch", files=files(("again.txt", INVOICE))).json()
    assert again["skipped"] == 1 and again["uploaded"] == 0


def test_single_upload_can_detect_or_keep_the_chosen_type(client):
    cid = make_claim(client)
    auto = client.post(f"/claims/{cid}/documents", files={"file": ("p.txt", POLICE.encode(), "text/plain")})
    assert auto.status_code == 201 and auto.json()["doc_type"] == "POLICE_REPORT"
    chosen = client.post(f"/claims/{cid}/documents", data={"doc_type": "OTHER"},
                         files={"file": ("q.txt", INVOICE.encode(), "text/plain")})
    assert chosen.json()["doc_type"] == "OTHER" and chosen.json()["type_source"] == "USER"


def test_ai_reading_corrects_a_guessed_type(client):
    cid = make_claim(client)
    with SessionLocal() as db:
        db.add(Document(claim_id=cid, doc_type="OTHER", filename="x.txt", sha256="f" * 64, type_source="AUTO",
                        text_content="Document type: Invoice\nInvoice number: Z/1\nAmount: 500\nProvider name: Arclight"))
        db.commit()
    client.post(f"/claims/{cid}/process")
    with SessionLocal() as db:
        d = db.query(Document).filter_by(claim_id=cid).one()
        assert (d.doc_type, d.type_source) == ("INVOICE", "AI")
