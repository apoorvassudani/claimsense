"""Detect a document's type from its text (and file name), so a bundle can be uploaded without labelling each file.

Deterministic and instant: keyword evidence, with words in the document's heading counting more. The AI's
reading later confirms the type or corrects it (see extraction), so a wrong guess is fixed automatically.
"""
import re

TYPES = ("CLAIM_FORM", "INVOICE", "POLICE_REPORT", "MEDICAL_BILL")
KEYWORDS = {
    "CLAIM_FORM": ["claim form", "claim intimation", "claimant declaration", "nature of loss", "claim_form"],
    "POLICE_REPORT": ["police", "accident report", "fir no", "traffic", "station house", "police_report"],
    "MEDICAL_BILL": ["hospital", "discharge", "patient", "medical", "pharmacy", "admission", "ward", "medical_bill"],
    "INVOICE": ["tax invoice", "invoice", "gstin", "workshop", "garage", "repair", "labour charges", "estimate"],
}


def detect(text: str, filename: str = "") -> tuple[str, str]:
    """Return (doc_type, reason). OTHER when nothing is convincing."""
    body = (text or "").lower()
    heading = " ".join(body.splitlines()[:4])
    name = (filename or "").lower().replace("-", "_")
    scores = {t: 0 for t in TYPES}
    for t, words in KEYWORDS.items():
        for w in words:
            if w in heading:
                scores[t] += 3
            scores[t] += min(len(re.findall(re.escape(w), body)), 3)
            if w.replace(" ", "_") in name:
                scores[t] += 2
    best = max(scores, key=scores.get)
    if scores[best] < 2:
        return "OTHER", "no clear signs of a claim form, invoice, police report or hospital bill"
    runner_up = sorted(scores.values())[-2]
    confidence = "clear" if scores[best] >= runner_up + 3 else "likely"
    return best, f"{confidence} match from the document's wording"
