# Specs: how we build features (spec first)

ClaimSense adopted **spec-driven development** after the mock review. Every new feature follows the same order, and
the spec is the source of truth: if the code and the spec disagree, the code is wrong (or the spec is updated first).

## The process

1. **Write the spec** in this folder, from `_template.md`: the problem, numbered requirements (`XYZ-01`, `XYZ-02`, …),
   Given/When/Then acceptance criteria, and what is out of scope. Get it reviewed. Commit it **before any code**.
2. **Write the tests from the spec**, one or more per requirement, named after it (`test_XYZ_01_…`). Run them and
   confirm they **fail** (nothing is built yet). Save the run in `evidence/XYZ-1-red-before-code.txt`.
3. **Build** until every spec test passes. Save the run in `evidence/XYZ-2-green-after-code.txt`.
4. **Check nothing else moved:** run the full test suite and the evaluation (`python -m app.evaluate`); the
   development results must stay at 26/26 routed correctly with 0 false alarms unless the spec says otherwise.
5. **Update the spec's status** to *Implemented*, and the traceability table below.

## Specs

| Spec | Feature | Status | Tests | Evidence |
|---|---|---|---|---|
| [PIG](prompt-injection-guard.md) | Prompt-injection guard for uploaded documents | Implemented | `backend/tests/test_prompt_injection_guard.py` (10 tests, PIG-01…PIG-09) | [red](evidence/PIG-1-red-before-code.txt) → [green](evidence/PIG-2-green-after-code.txt) |

## Traceability: PIG

| Requirement | Test |
|---|---|
| PIG-01 Detect | `test_PIG_01_detects_each_category`, `test_PIG_01_ignores_normal_claim_wording` |
| PIG-02 Flag | `test_PIG_02_claim_is_flagged_high_for_review` |
| PIG-03 Quarantine | `test_PIG_03_flagged_document_never_reaches_the_model` |
| PIG-04 No leakage | `test_PIG_04_suspicious_text_never_enters_a_prompt` |
| PIG-05 Always on | `test_PIG_05_cannot_be_switched_off_by_rule_settings` |
| PIG-06 No false alarms | `test_PIG_06_no_detections_on_development_documents` (+ 351 stress documents checked: 0 detections) |
| PIG-07 Observable | `test_PIG_07_blocked_documents_are_counted_in_monitoring` |
| PIG-08 Upload feedback | `test_PIG_08_upload_marks_suspicious_documents` |
| PIG-09 The rest still works | `test_PIG_09_clean_documents_on_the_same_claim_are_read` |

Features built before this process (pipeline, rules, RAG, OCR, batch upload, configurable rules) are documented in
`README.md` and `docs/`, and are covered by the test suite and the evaluation reports.
