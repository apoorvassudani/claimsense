# ClaimSense: AI Claim Verification & Fraud Flagging

ClaimSense is an internal web application for insurance claims teams. Staff upload a claim's documents (claim forms,
invoices, hospital bills, police reports; typed, PDF, or scanned). ClaimSense **reads** them with Azure AI, **checks**
them with transparent, configurable rules and a cross-claim fraud graph, **explains** every red flag with the matching
policy clause (RAG), and leaves **every decision to a person**.

> **Core principle: the AI reads and explains. Plain rules score. A person decides.**

Educational capstone project on **synthetic data only**: no real customers, policies, or claims.

This README is written as a **handover document**: someone new to the project should be able to understand, run,
deploy, operate and extend ClaimSense from this file alone. Deeper material is linked where relevant.

---

## Contents

1. [What ClaimSense does](#1-what-claimsense-does)
2. [Architecture](#2-architecture)
3. [How one claim is verified](#3-how-one-claim-is-verified)
4. [Features by role](#4-features-by-role)
5. [Technology stack](#5-technology-stack)
6. [Repository structure](#6-repository-structure)
7. [Data model](#7-data-model)
8. [The rules engine](#8-the-rules-engine)
9. [AI components: OCR, extraction, RAG, briefings](#9-ai-components)
10. [Guardrails and security](#10-guardrails-and-security)
11. [Observability](#11-observability)
12. [Configuration reference](#12-configuration-reference)
13. [Run it locally](#13-run-it-locally)
14. [Docker](#14-docker)
15. [Deployment on Azure and CI/CD](#15-deployment-on-azure-and-cicd)
16. [Operations runbook](#16-operations-runbook)
17. [Testing and evaluation](#17-testing-and-evaluation)
18. [Spec-driven development](#18-spec-driven-development)
19. [API reference](#19-api-reference)
20. [Demo walkthrough](#20-demo-walkthrough)
21. [Known limitations and roadmap](#21-known-limitations-and-roadmap)
22. [Handover checklist](#22-handover-checklist)
23. [Glossary](#23-glossary)

---

## 1. What ClaimSense does

**The problem.** Claims arrive with several documents, often scans or phone photos. Reviewers compare names, policy
numbers, dates and amounts by hand, and try to remember whether an invoice, phone number or vehicle has appeared on
another claim. It is slow and inconsistent, and fraud such as reused invoices or claimant rings is easy to miss.
Letting an AI decide is not acceptable either: a model can misread a value or give a verdict nobody can explain.

**What ClaimSense does about it.**

| Module | In plain English | Main technique |
|---|---|---|
| Document intake | Upload one file or a whole bundle; types are detected automatically; scans are read | Batch upload, keyword classifier + AI confirmation, Azure Document Intelligence (OCR) |
| Field extraction | The AI reads 10 fields from every document | Azure OpenAI `gpt-4.1-mini` + Pydantic schema validation |
| Fraud checks | 14 rules and a fraud graph compare documents, the policy, and other claims, and give a risk score | Deterministic rules (configurable, versioned) + relationship graph |
| Explanations | Each flag shows the matching policy clause; a short AI briefing explains the flags with citations | RAG: embeddings + Azure AI Search (hybrid) + citation check |
| Guardrail | Documents that try to instruct the AI are kept away from it and flagged | Prompt-injection guard (spec-first) |
| Review | A signed-in reviewer clears, escalates or requests information | Role-based access, audit trail |
| Operations | Every AI call traced, timed and measured; failures simulated for demos; rules tuned without code | OpenTelemetry, JSON logs, metrics, alerts, admin pages |

---

## 2. Architecture

```
                         Browser (React app)
          intake · reviewer · admin screens (role-aware)
                                │  HTTP /api + signed sign-in token (JWT)
                                ▼
 ┌──────────────────── Azure VM (Ubuntu + Docker) ─────────────────────┐
 │  app container (image from Azure Container Registry)                │
 │    FastAPI backend: auth · validation · pipeline · telemetry        │
 │    also serves the built React app at /                             │
 │        │                                                            │
 │        ├── Prompt-injection guard ── flags & quarantines documents  │
 │        ├── OCR ───────────────► Azure AI Document Intelligence      │
 │        ├── Extraction ────────► Azure OpenAI gpt-4.1-mini           │
 │        ├── Fraud graph + 14 rules (active rule-set version)         │
 │        ├── Policy RAG ────────► embeddings (text-embedding-3-small) │
 │        │                        + Azure AI Search (policy-clauses)  │
 │        └── Briefing + citation check ► Azure OpenAI gpt-4.1-mini     │
 │                                                                      │
 │  db container: PostgreSQL 16 (claims, documents, findings, AI runs, │
 │                trace events, rule sets, reviews, audit, users)       │
 └──────────────────────────────────────────────────────────────────────┘

 GitHub Actions (CI/CD): tests → frontend build → build image → push to ACR → deploy to VM → health check
```

**Design rules**
- **The AI never decides.** Scores come only from rules; only a reviewer can record a decision.
- **Facts come from records, not the model.** Sum insured, policy dates and linked claims come from PostgreSQL;
  explanations must cite clauses that retrieval actually returned.
- **Failure isolation.** Findings and scores are saved before any optional AI explanation; an AI failure never changes
  or deletes claim data.
- **Everything is traced.** One trace ID per request, every stage timed and stored.

More: `docs/02-architecture.md` (component roles, request/response flows).

---

## 3. How one claim is verified

1. **Sign in** (`routers/auth.py`, `services/auth.py`): email or username + password; reviewers and admins confirm
   with an emailed 6-digit code when email is configured. A signed token carries the role.
2. **Create the claim** (`pages/NewClaim.jsx` → `POST /claims`): claimant and policy are chosen from the register (no
   free-text names); the server checks the policy belongs to the claimant and matches the claim type.
3. **Upload documents** (`POST /claims/{id}/documents` or `/documents/batch`): file type/size checks, SHA-256
   fingerprint, document type detected (`services/doc_classify.py`), **guard scan** (`services/guardrails.py`), and
   OCR for scans (`services/ocr.py`). A file already on the claim is skipped.
4. **Run verification** (`POST /claims/{id}/process` → `services/pipeline.py`, one trace ID for all of this):
   1. **Guard:** documents that try to instruct the AI are **not** sent to the model (`guard.input` stage = BLOCKED).
   2. **Extract:** each unread document → `gpt-4.1-mini` with prompt `extract-v3` → 10 fields as JSON → Pydantic
      validation. If the AI's type disagrees with the auto-detected type, the AI corrects it.
   3. **Fraud graph** (`services/graph.py`): links the claim to others sharing a phone, vehicle, address or provider.
   4. **Rules** (`services/rules.py`): the **active rule set** decides which of the 14 rules run, their severities,
      thresholds, required documents and points. The score is capped at 100; at or above the review threshold
      (default 20) the claim goes to **Needs review**. The claim records **which rule-set version** scored it.
   5. **Retrieve (RAG step 1, only if flagged)** (`services/policy_rag.py`): one question per flag → embedding →
      Azure AI Search hybrid query filtered by product → top 3 policy clauses; the best one is attached to the flag.
   6. **Save:** findings, score and status are committed.
   7. **Briefing (RAG step 2)** (`services/reviewer_summary.py`): flags + clauses → `gpt-4.1-mini` writes a cited
      explanation; any clause not returned by search is rejected (`ungrounded_citation`).
5. **Review** (`pages/ClaimDetail.jsx` → `POST /claims/{id}/reviews`): a reviewer clears, escalates or requests
   information, and says whether the AI read the documents correctly. Recorded under their identity, with an audit
   event.

---

## 4. Features by role

| Role | Can do |
|---|---|
| **Intake** | Claims queue; create claims; upload documents (single or batch); run verification; see flags and briefing |
| **Reviewer** | Everything intake can, plus: record decisions, email a claim summary, fraud graph, Monitoring, traces |
| **Admin** | Everything a reviewer can, plus: **Rules** (configure and version the rules), **Users** (invite, reset password, deactivate), **Settings** (failure simulation) |

Demo accounts (created automatically when no users exist): `intake01`, `reviewer01`, `admin01`, all with the password
in `DEMO_PASSWORD`. With `DEMO_EMAIL_BASE` set, they also sign in as plus-addresses of that inbox
(`name+intake@…`, `name+reviewer@…`, `name+admin@…`).

**Screens:** Sign-in (with code step) · Claims queue (filters, search) · New claim (single or batch upload) · Claim
detail (risk, flags with evidence and policy clause, AI briefing, documents and "what the AI read", decision, email
summary) · Fraud graph · Monitoring (metrics, filters, alerts, guardrail activity) · Trace view · Rules · Users ·
Settings.

---

## 5. Technology stack

| Layer | Technology | Why |
|---|---|---|
| Frontend | React 18 + Vite, React Router, Recharts, d3-force | Multiple role-aware screens, charts, fraud graph |
| Backend | FastAPI + Pydantic v2, SQLAlchemy 2 | Validation everywhere, auto-generated API docs |
| Server | gunicorn + uvicorn worker | Production server; serves `/api` and the React build |
| Database | PostgreSQL 16 (SQLite for tests) | Relational data, telemetry, percentile queries |
| LLM | Azure OpenAI `gpt-4.1-mini` (Groq fallback configurable) | Structured JSON extraction, briefings, vision OCR fallback |
| Embeddings | Azure OpenAI `text-embedding-3-small` | Vectors for policy search |
| Vector search | Azure AI Search (hybrid vector + keyword) | Managed; plays the FAISS/Pinecone role |
| OCR | Azure AI Document Intelligence (`prebuilt-read`) | Scans and photos to text |
| Observability | OpenTelemetry, JSON logs, PostgreSQL trace tables | Every step traced and visible in the app |
| Auth | PBKDF2 password hashes, signed JWT, optional email 2FA | Roles enforced on the server |
| Packaging | Docker (multi-stage), Azure Container Registry | One image with UI + API, no secrets inside |
| Hosting | Azure Linux VM running Docker Compose | Allowed by the training sandbox policy |
| CI/CD | GitHub Actions | Tests and build on every push; deploy from `main` |

**Deliberately not used:** agents (fraud decisions must be repeatable and auditable), LangChain (three fixed AI
calls; direct calls keep full tracing and control of the citation check), Streamlit (needed multiple role-aware
screens).

---

## 6. Repository structure

```
claimsense/
├── backend/                     FastAPI app, services, tests (Python)
│   ├── app/
│   │   ├── main.py              creates the app, routers, startup (tables, migrations, demo users)
│   │   ├── serve.py             production entry: API under /api + React build at /
│   │   ├── config.py            all settings, read from backend/.env
│   │   ├── models.py            database tables (SQLAlchemy)
│   │   ├── schemas.py           request/response validation (Pydantic)
│   │   ├── db.py                database connection
│   │   ├── migrations.py        small idempotent schema updates at startup (no reseed needed)
│   │   ├── observability.py     OpenTelemetry, stage recorder, JSON logs
│   │   ├── routers/             API endpoints: auth, admin, claims, graph, observability, policy
│   │   ├── services/
│   │   │   ├── pipeline.py      the conductor: runs verification in order under one trace ID
│   │   │   ├── guardrails.py    prompt-injection guard (spec PIG)
│   │   │   ├── ingestion.py     file checks, fingerprint, text extraction
│   │   │   ├── doc_classify.py  automatic document-type detection
│   │   │   ├── ocr.py           Document Intelligence / vision OCR
│   │   │   ├── llm.py           every Azure OpenAI call (chat, vision, embeddings) + offline mock
│   │   │   ├── extraction.py    extraction prompt (extract-v3) and the 10-field schema
│   │   │   ├── graph.py         fraud graph
│   │   │   ├── rules.py         the 14 rules + scoring (logic); defaults = rule set v1
│   │   │   ├── rule_config.py   rule settings as versioned configuration
│   │   │   ├── policy_rag.py    RAG retrieval (embeddings + AI Search, local fallback)
│   │   │   ├── reviewer_summary.py  briefing prompt (summary-v1) + citation check
│   │   │   ├── auth.py          password hashing, tokens, roles, lockout, 2FA
│   │   │   ├── runtime.py       failure simulation switch (Settings page)
│   │   │   ├── mailer.py        Gmail SMTP sending + email log
│   │   │   └── notify.py        claim summary, review alerts, AI-failure alerts
│   │   ├── seed.py · datagen.py synthetic dataset generation and loading
│   │   ├── rag_index.py         loads policy clauses into Azure AI Search
│   │   ├── evaluate.py          answer-key evaluation → docs/evaluation-report.md
│   │   ├── scan_eval.py         OCR evaluation on the scans
│   │   ├── stress_test.py       held-out stress test on unseen data
│   │   ├── load_test.py         load test against a running site
│   │   └── email_test.py        check email delivery from this machine
│   ├── tests/                   pytest suite (85 tests)
│   └── requirements.txt
├── frontend/                    React app
│   └── src/
│       ├── App.jsx              routes, menu, role-protected pages, simulation banner
│       ├── api.js               fetch wrapper that adds the token
│       ├── auth.jsx             sign-in state, 2FA, roles
│       ├── format.js            labels (rules, stages, errors) and formatting
│       ├── components/          Badges, States, Timeline, BatchUpload
│       └── pages/               Login, ChangePassword, ClaimsQueue, NewClaim, ClaimDetail, GraphExplorer,
│                                Monitoring, TraceView, Rules, Users, Settings
├── data/
│   ├── sample_documents/        213 synthetic documents (+ 8 scans in scans/)
│   ├── ground_truth.json        answer key for every document and claim
│   ├── policy_wording/          18 synthetic policy clauses (general, motor, health, property)
│   └── demo/                    demo files (prompt-injection invoice, typed and scanned)
├── specs/                       spec-driven development: specs, template, evidence
├── docs/                        architecture, problem statement, plan, data schema, reports, screenshots
├── deploy/                      deployment guides (VM-DEPLOY.md: Azure VM; DEPLOY.md: App Service route)
├── sql/demo_queries.sql         SQL demonstrations
├── Dockerfile                   builds the single app image
├── docker-compose.yml           local PostgreSQL only
├── docker-compose.full.yml      full stack locally (app + PostgreSQL)
├── docker-compose.vm.yml        what runs on the Azure VM
├── .github/workflows/ci.yml     CI/CD pipeline
└── .env.example                 template for backend/.env (never commit the real one)
```

---

## 7. Data model

PostgreSQL, normalised, all timestamps in UTC. Business data, AI runs and human decisions are kept in **separate
tables**, so an AI failure can never corrupt a claim.

| Table | Stores |
|---|---|
| `policies`, `claimants` | The policy register (number, holder, product, sum insured, dates) and policyholders |
| `claims` | Each claim: dates, amount, status, risk score, risk level, **rule-set version** that scored it |
| `documents` | Uploaded files: type (+ who set it: user/auto/AI), text, SHA-256 fingerprint, OCR engine |
| `extractions` | The 10 fields the AI read from each document (latest valid one is used) |
| `ai_runs` | Every AI call: task, model, prompt version, status, latency, tokens, error type, trace ID |
| `validation_findings` | Flags: rule, severity, message, evidence (incl. the policy clause) |
| `reviewer_summaries` | AI briefings, citations, clauses retrieved |
| `graph_nodes`, `graph_edges` | The fraud graph |
| `trace_events` | Timing and status of every pipeline stage, per trace ID |
| `rule_sets` | Versioned rule settings; exactly one active; changes and reasons |
| `reviews` | Decisions + "did the AI read correctly?" feedback |
| `audit_events` | Who did what, when (uploads, verification, decisions, rule and user changes) |
| `users`, `login_challenges` | Accounts, roles, password hashes; pending 2FA codes (hashes only) |
| `email_events` | Every email attempted (never codes or passwords) |
| `app_settings` | Runtime switches (failure simulation) |

Schema details: `docs/03-data-and-graph-schema.md`. New columns are added automatically at startup by
`app/migrations.py`; `create_all` creates new tables. (Alembic would replace this in a larger project.)

---

## 8. The rules engine

**Logic in code, settings in the database.** `services/rules.py` holds *how* each check works. *Which* checks run,
their severity, thresholds, required documents, points and the review threshold come from the **active rule set**,
which admins change on the **Rules** page. **Version 1 is the tuned, evaluated default.**

| # | Rule | Default severity | Fires when | Setting |
|---|---|---|---|---|
| 1 | Outside the policy period | High | Incident date outside the policy dates | — |
| 2 | Above the sum insured | High | Claimed amount > sum insured | — |
| 3 | Wrong policy number | High | A document shows a different policy number | — |
| 4 | Document file reused | High | Identical file (fingerprint) on another claim | — |
| 5 | Invoice number reused | High | Same invoice number + provider on another claim | — |
| 6 | Vehicle on another person's claim | High | Same vehicle on a different claimant's claim | — |
| 7 | Claim soon after the policy started | Medium | Incident within N days of policy start | N = 30 |
| 8 | Amount doesn't match the bills | Medium | Bills differ from the claim by more than X% | X = 10 |
| 9 | Different name on a document | Medium | A document carries another person's name | — |
| 10 | Different incident date on a document | Medium | A document's incident date differs | — |
| 11 | Phone shared with another claimant | Medium | Phone on a different claimant's claim | — |
| 12 | Garage or hospital with a burst of claims | Medium | Provider has ≥ K other claims within W days | W = 30, K = 2 |
| 13 | Reported late | Low | Reported more than N days after the incident | N = 30 |
| 14 | Required document missing | Low | A required document for the claim type is missing | Motor: claim form, invoice, police report · Health: claim form, hospital bill · Property: claim form, invoice |

**Not configurable on purpose:**
- **Text that tries to instruct the AI** (SUSPICIOUS_CONTENT, high): the prompt-injection guard, always on (spec PIG-05).
- **Scanned value may be misread** (SCAN_UNCLEAR, low, advisory): a near-miss on a scanned policy number or name that
  matches no one on record, and whose document otherwise belongs to the claimant. Never routes a claim on its own.

**Scoring (defaults):** high 40, medium 20, low 5; capped at 100; **review from 20**; high risk from 40.

**Changing rules (admins):** Rules page → edit → give a reason → **Save as new version** (audited, with a plain-English
list of changes) → optionally **Re-verify open claims** (claims without a decision). **Restore defaults (v1)** or
**Activate** any earlier version at any time. Each claim shows "Scored under rule set vN".

**Why severities are what they are:** high = hard evidence or a clear policy breach; medium = suspicious but often
innocent; low = admin gaps. Validated against the answer key with zero false alarms; a real insurer's fraud team would
tune them (or learn them from labelled history).

---

## 9. AI components

| Component | Where | Details |
|---|---|---|
| **OCR** | `services/ocr.py` | `OCR_PROVIDER=auto`: Document Intelligence `prebuilt-read` if configured (submit, then poll), else `gpt-4.1-mini` vision. Scanned PDFs need Document Intelligence. Each OCR call is an AI run. |
| **Extraction** | `services/extraction.py` | Prompt `extract-v3` ("use null, never guess, do not judge fraud"). 10 fields: document type, policy number, claimant name, incident date, document date, amount, invoice number, provider, vehicle, phone. Pydantic validation; invalid output → failed run, nothing saved. History: v1 vague dates → v2 defined dates per document type → v3 provider = billing business only. |
| **Type detection** | `services/doc_classify.py` | Keyword evidence (heading words weigh more, file name as a hint); the AI's reading confirms or corrects it. |
| **Policy RAG** | `services/policy_rag.py`, `rag_index.py` | 18 clauses in `data/policy_wording/`, indexed once in Azure AI Search (`python -m app.rag_index`; `--check` writes a retrieval report). One question per flag, hybrid search filtered by product, top 3. Without Azure Search, falls back to local keyword search. |
| **Briefing** | `services/reviewer_summary.py` | Prompt `summary-v1`: 3–6 sentences + 1–4 checks, citing clauses as `[GEN-6]`. Citation check rejects clauses not retrieved. Reused if findings are unchanged. Explains flags; never changes the score. |
| **Offline mode** | `services/llm.py` | `LLM_PROVIDER=mock`: answer-key fields for seeded documents, a label parser otherwise. Used by tests, the quick seed and CI. No keys needed. |

---

## 10. Guardrails and security

**AI guardrails**
- **Prompt-injection guard** (`services/guardrails.py`, spec `specs/prompt-injection-guard.md`): detects instructions
  aimed at an AI in document text (typed, PDF or OCR), keeps those documents **away from the model**, flags the claim
  high for review with the suspicious line shown to the reviewer only, never puts that text in any prompt, and counts
  blocks in Monitoring. 0 false alarms on 213 development and 351 stress-test documents.
- **Schema validation:** every AI answer must match a fixed schema or it is rejected.
- **Citation check:** briefings may only cite clauses retrieval returned.
- **No AI decisions:** rules score; only reviewers decide. Temperature 0.
- **Failure isolation:** a failed AI call is recorded and never changes claim data.

**Application security**
- Passwords: salted PBKDF2-SHA256 (200,000 iterations). Sign-in: signed JWT (HS256), 8 hours. Lockout after 5 failed
  attempts for 5 minutes. Optional email 2FA codes (hashed, single use, 10 minutes, 5 attempts).
- Roles checked on the server for every route; identities on decisions come from the token, never the request.
- Invited users must set their own password at first sign-in; admins can reset passwords.
- Claimants and policies come from the register; the server checks the policy belongs to the claimant.
- Secrets live only in `backend/.env` (local) and the VM's `~/claimsense/.env`; never in the browser, logs, the
  image or GitHub. CI/CD uses encrypted GitHub secrets.
- Audit events for uploads, verification, decisions, rule changes, user changes and settings changes.
- Known gaps: HTTP only unless the HTTPS update is applied; SSH password login on the VM (use keys in production).

---

## 11. Observability

- **Traces:** one trace ID per request; every stage (guard, OCR, extraction, validation, graph, rules, retrieval,
  prompt build, model call, citation check, saves) timed and stored in `trace_events`. Trace view in the app.
- **Logs:** JSON lines (`LOG_FILE`) with trace/run IDs, stage, status, duration and safe error category; no secrets or
  full document text.
- **Metrics** (Monitoring page): AI calls, error rate, p95 and average latency, failures by cause, by model, reviewer
  feedback, guardrail activity. Filters: time window, model, task, **Live AI only** (hides offline/seed runs).
- **Alerts:** 3 of the last 10 AI calls failed, or a call slower than `SLOW_CALL_MS` (5 s). Emailed to admins when
  email is configured.
- **Failure simulation** (Settings page, admins): timeout, quota, invalid response, slow. A banner shows on every page
  while it is on.

---

## 12. Configuration reference

All settings live in `backend/.env` (copy from `.env.example`). Never commit the real file.

| Variable | Default | Meaning |
|---|---|---|
| `DATABASE_URL` | local PostgreSQL | SQLAlchemy URL (`postgresql+psycopg://…` or `sqlite:///…`) |
| `LLM_PROVIDER` | `mock` | `mock` (offline), `azure`, or `openai_compat` (Groq) |
| `AZURE_OPENAI_ENDPOINT` / `_API_KEY` | — | Azure OpenAI resource (endpoint ends at `.com`) |
| `AZURE_OPENAI_API_VERSION` | `2024-10-21` | API version |
| `AZURE_OPENAI_CHAT_DEPLOYMENT` | — | e.g. `gpt-4.1-mini` (deployment name as in the Foundry portal) |
| `AZURE_OPENAI_EMBEDDING_DEPLOYMENT` | `text-embedding-3-small` | Embeddings deployment |
| `OCR_PROVIDER` | `auto` | Document Intelligence if configured, else vision |
| `AZURE_DOCINTEL_ENDPOINT` / `_API_KEY` | — | Document Intelligence (optional) |
| `AZURE_SEARCH_ENDPOINT` / `_API_KEY` / `_INDEX` | `policy-clauses` | Azure AI Search for RAG (local fallback if empty) |
| `LLM_TEMPERATURE` / `LLM_TIMEOUT_S` | `0` / `20` | Determinism; seconds before a timeout |
| `LLM_API_KEY` / `LLM_BASE_URL` / `LLM_MODEL` | Groq | Only for `openai_compat` |
| `AUTH_SECRET` | — | Signs tokens; long random value (`python -c "import secrets; print(secrets.token_urlsafe(48))"`) |
| `AUTH_TOKEN_MINUTES` | `480` | Session length |
| `DEMO_PASSWORD` | — | Password for the demo accounts (set before first start) |
| `SIMULATE_FAILURE` | empty | Startup default for failure simulation (Settings page overrides) |
| `SLOW_CALL_MS` | `5000` | Slow-call alert threshold |
| `LOG_FILE` | `logs/claimsense.jsonl` | JSON log location |
| `CORS_ORIGINS` | `http://localhost:5173` | Allowed browser origin in development |
| `SMTP_USERNAME` / `SMTP_PASSWORD` | — | Gmail address + 16-character App Password (enables email) |
| `SMTP_FROM_NAME` | `ClaimSense Alerts` | Sender name |
| `APP_BASE_URL` | `http://localhost:5173` | Site address used in email links |
| `DEMO_EMAIL_BASE` | — | Inbox for demo accounts' plus-addresses |
| `TWO_FACTOR` | `auto` | `auto` (on when email works), `on`, `off` (safety switch) |
| `ALERT_EMAILS` | — | Extra alert recipients (comma-separated) |

On the VM, `~/claimsense/.env` also needs `ACR` (registry name) and `DB_PASSWORD` (PostgreSQL container password).

---

## 13. Run it locally

**Prerequisites:** Python 3.12, Node.js 20, Docker Desktop (for PostgreSQL), Git.

```powershell
# 1. Database
docker compose up -d                                    # PostgreSQL on localhost:5432

# 2. Backend
cd backend
python -m venv .venv
.venv\Scripts\activate                                  # macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
copy ..\.env.example .env                               # then edit .env (DATABASE_URL, DEMO_PASSWORD, AUTH_SECRET, Azure keys)
python -m app.seed                                      # load 84 synthetic claims (offline, seconds)
# python -m app.seed --live                             # same, but read and explained by Azure AI (10–15 min)
uvicorn app.main:app --reload                           # API on http://localhost:8000 (docs at /docs)

# 3. Frontend (second terminal)
cd frontend
npm install
npm run dev                                             # http://localhost:5173
```

Sign in as `reviewer01` / `admin01` with your `DEMO_PASSWORD`. Without Azure keys, everything works with
`LLM_PROVIDER=mock` (offline reader); scans need OCR (Azure).

---

## 14. Docker

The `Dockerfile` is multi-stage: Node builds the React app, then a slim Python image runs gunicorn as a non-root user,
serving the API at `/api` and the React app at `/`. **No secrets are baked in.**

```powershell
docker compose -f docker-compose.full.yml up --build                       # app on http://localhost:8080
docker compose -f docker-compose.full.yml exec app python -m app.seed      # load data
```

---

## 15. Deployment on Azure and CI/CD

**Why a VM:** the training sandbox policy denies App Service and Azure Database for PostgreSQL, so ClaimSense runs as
containers on an Azure Linux VM, with the image in Azure Container Registry. (`deploy/DEPLOY.md` describes the App
Service route for an unrestricted subscription.)

| Resource | Value |
|---|---|
| Resource group | `tpl-azure-aks--mazeazusrqn9-4uh3-sbx` (South India) |
| VM | `claimsense-vm` (Ubuntu 24.04, B2als_v2), user `azureuser`, public IP `104.211.223.49` (static) |
| Site | `http://claimsense-apoorva.southindia.cloudapp.azure.com` |
| Registry | `capstoneregistryy.azurecr.io/claimsense` (tags: commit SHA, `latest`, `v1`) |
| On the VM | `~/claimsense/` with `docker-compose.vm.yml`, `.env`, backups |

Full step-by-step setup: `deploy/VM-DEPLOY.md`.

**CI/CD** (`.github/workflows/ci.yml`): on every push and pull request, `backend-tests` (pytest) and `frontend-build`
run. On `main` (or a manual run), `deploy` builds the image, pushes it to ACR (commit tag + `latest`), connects to
the VM over SSH, pulls and restarts the app container, and checks `/health`. Deploy only runs if both checks pass;
without the secrets it is skipped.

GitHub repository settings → Secrets and variables → Actions:
- **Variables:** `ACR_NAME`, `VM_HOST`, `VM_USER` (plus `SITE_URL` once the HTTPS update is applied)
- **Secrets:** `ACR_USERNAME`, `ACR_PASSWORD` (registry → Access keys, admin user), `VM_PASSWORD`

---

## 16. Operations runbook

Run VM commands from your own PowerShell (no typing on the VM needed):
```powershell
$VM = "104.211.223.49"
ssh azureuser@$VM "cd ~/claimsense && <command>"
```

| Task | How |
|---|---|
| **Site down** | Portal → VM → Status; **Start** if stopped (containers restart automatically). Use `http://` in the address. If running: `docker compose -f docker-compose.vm.yml ps` then `up -d`. |
| **Back up the database** | `docker compose -f docker-compose.vm.yml exec -T db pg_dump -U claimsense claimsense > backup-<date>.sql`, then `scp "azureuser@${VM}:~/claimsense/backup-<date>.sql" backups\` |
| **Restore a backup** | `docker compose … exec -T db psql -U claimsense -d claimsense -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"` then `… exec -T db psql -U claimsense -d claimsense < backup.sql` and `docker compose … restart app` |
| **Reload data (offline, fast)** | `docker compose … exec -T app python -m app.seed` (resets claims, users and rule sets to v1) |
| **Reload data with real Azure AI** | `docker compose … exec -T app python -m app.seed --live` (10–15 min; back up first) |
| **Deploy a change** | Push to `main` (CD), or build and push the image, then on the VM: `docker compose … pull app && docker compose … up -d` |
| **Roll back code** | `git checkout <tag>` (e.g. `mock-review-version`) and push, or redeploy an older image tag (`TAG=<sha> docker compose … up -d`) |
| **Failure demo** | Admin → Settings → Timeout → Apply → verify a claim → Monitoring → **Back to normal** |
| **Policy change** | Admin → Rules → edit → reason → Save as new version → Re-verify open claims; **Restore defaults** to undo |
| **Add a user / reset a password** | Admin → Users (temporary password is emailed, or shown once if email is off) |
| **Turn on email** | Add `SMTP_USERNAME`, `SMTP_PASSWORD`, `DEMO_EMAIL_BASE`, `APP_BASE_URL` to `.env`; test with `python -m app.email_test you@example.com`; restart. Safety switch: `TWO_FACTOR=off`. |
| **Lost VM password** | The sandbox blocks the portal reset. Use a one-off GitHub Actions workflow that logs in with the `VM_PASSWORD` secret and runs `echo "azureuser:NEW" \| sudo chpasswd` (see git history: `reset-vm-password.yml`), then update the secret. |
| **Check email delivery** | `python -m app.email_test you@example.com` (locally or in the container) |

**Troubleshooting**

| Symptom | Fix |
|---|---|
| `/api/health` shows `mock` | Set `LLM_PROVIDER=azure` and the Azure values in `.env`, restart |
| AI calls fail with `http_404` | Endpoint must stop at `.com`; deployment name must match the portal exactly |
| Sign-in always fails | Password is `DEMO_PASSWORD` as it was when accounts were created; 5 failures lock for 5 minutes |
| Site doesn't load by name | Type `http://…` (browsers may try HTTPS first) |
| Image pull `unauthorized` on the VM | `docker login capstoneregistryy.azurecr.io` with the registry admin credentials |
| Monitoring shows p95 "1 ms" | Offline seed runs; tick **Live AI only** or reload with `seed --live` |
| Everything fails with "timeout" | Failure simulation left on: Settings → Back to normal |
| Pasting into an SSH session fails | Run the command from PowerShell: `ssh azureuser@$VM "…"` |

---

## 17. Testing and evaluation

```powershell
cd backend
python -m pytest -q                                   # 85 tests, offline
python -m app.evaluate                                # answer-key evaluation → docs/evaluation-report.md
python -m app.rag_index --check                       # retrieval hit@1 / hit@3 → docs/retrieval-report.md
python -m app.scan_eval                               # OCR accuracy on the 8 scans → docs/scan-report.md
python -m app.stress_test --seed 8128                 # held-out stress test (live Azure); --offline for plumbing
python -m app.load_test --url http://<site>/api --users 20 --duration 60
```

| Measure | Result |
|---|---|
| Field extraction (213 documents, prompt v3) | **100%**, 0 invented values |
| Unseen messy documents (stress test, scans) | **98.9%** |
| Fraud routing | **26/26** to review, **0** false alarms of 58; unseen **10/10**, 0 of 130 |
| Retrieval (right clause in top 3) | **97.5%** |
| Grounded briefings | **29/29**, correct clause cited 100% |
| Scans (8) | **100%** fields with Document Intelligence and with vision OCR |
| Prompt-injection guard | 10/10 spec tests; **0** false alarms on 564 clean documents |
| Load test (live site) | 4,660 requests, **0 errors**, p95 **224 ms** (20 users, 60 s) |

All results are on synthetic data with an answer key. Configurable rules and the guard were verified to leave every
development and stress-test claim's score, level, status and flags **identical** to before.

---

## 18. Spec-driven development

New features are built **spec first** (`specs/README.md`): spec with numbered requirements and Given/When/Then
acceptance criteria → tests named after the requirements (run and fail) → code until they pass → full suite and
evaluation unchanged. Evidence of the red → green order is kept in `specs/evidence/`.

The first spec-first feature is the **prompt-injection guard** (`specs/prompt-injection-guard.md`, PIG-01…PIG-09,
traceability table in `specs/README.md`). Use `specs/_template.md` for the next one.

---

## 19. API reference

All routes are under `/api` in production; interactive documentation (Swagger) at `/api/docs` (`/docs` locally).
Every route except `/health` and the sign-in routes needs a token.

| Area | Routes |
|---|---|
| Auth | `POST /auth/login` · `POST /auth/verify-code` · `GET /auth/me` · `POST /auth/change-password` |
| Registers | `GET /policies` · `GET /claimants` |
| Claims | `GET, POST /claims` · `GET /claims/{id}` · `POST /claims/{id}/process` · `GET /claims/{id}/extractions` · `GET /claims/{id}/summary` |
| Documents | `POST /claims/{id}/documents` (type or `AUTO`) · `POST /claims/{id}/documents/batch` (up to 10, `verify=true` option) · `GET /documents/{id}` |
| Review | `GET, POST /claims/{id}/reviews` (reviewer) · `POST /claims/{id}/email` (reviewer) |
| Graph | `GET /graph/claims/{id}` |
| Policy | `GET /policy/search` · `GET /policy/clauses` |
| Observability | `GET /observability/metrics` (filters: `hours`, `model`, `task`, `exclude_offline`) · `GET /observability/runs` · `GET /observability/runs/{run_id}` · `GET /observability/traces/{trace_id}` |
| Admin | `GET, POST /admin/rules` · `POST /admin/rules/{version}/activate` · `POST, GET /admin/rules/reverify` · `GET, PUT /admin/simulation` · `GET, POST /admin/users` · `PATCH /admin/users/{id}` · `POST /admin/users/{id}/reset-password` · `GET /admin/emails` · `GET /admin/settings` |
| Health | `GET /health` (model, retrieval, OCR, simulation, email status) |

---

## 20. Demo walkthrough

1. **Sign in** as `reviewer01`. Claims queue sorted by risk.
2. **Batch upload:** New claim for Deepak Singh, policy `NW/MTR/2025/000058`, amount 131475.60 → "Several files at
   once" → drop `CLM-2025-00003_1_claim_form.txt`, `scans/CLM-2025-00003_2_invoice.png`,
   `CLM-2025-00003_3_police_report.txt` → types detected → Run verification.
3. **Flags:** risk 100: above the sum insured, document file reused, invoice number reused. Open CLM-2025-00003 to
   prove the same invoice ARC/00031.
4. **Fraud graph, policy clauses, AI briefing** with citations; **trace** with every stage.
5. **Policy change (admin):** Rules → Reported late 30 → 15 days → Save v2 → Re-verify open claims → a claim reported
   20 days late is now flagged, "Scored under rule set v2" → Restore defaults.
6. **Guardrail:** upload `data/demo/injected_invoice.txt` → Flagged → verify → "Text that tries to instruct the AI",
   trace shows the guard stage BLOCKED, Monitoring counts it. Show `specs/prompt-injection-guard.md` and its tests.
7. **Failure (admin):** Settings → Timeout → verify → failed run with its cause in Monitoring, claim intact → Back to
   normal.
8. **Delivery:** image in ACR, green CI/CD run, load-test report.

---

## 21. Known limitations and roadmap

**Limitations**
- Synthetic data and policy wording only.
- Re-scanned copies of a document are not caught by the exact fingerprint (the invoice rule still catches reuse).
- OCR misreads of identifiers can hide links between claims.
- Prompt-injection guard is pattern-based, English only, and cannot see text hidden visually in images.
- HTTP only on the VM until the HTTPS (Caddy) update is applied; SSH uses a password.
- Schema changes use small startup migrations, not Alembic.

**Roadmap (discussed, not built)**
- Policy library: edit/upload policy wording in the app, re-indexed automatically for RAG.
- Bulk claim intake: many claims at once from a ZIP + spreadsheet, verified in the background.
- Near-duplicate scan detection; OCR confidence scores.
- Feedback on each AI briefing (helpful / not helpful + correction).
- AI-suggested rule changes from new policy wording, approved by an admin.
- Production: real policy wording, single sign-on (Microsoft Entra ID), HTTPS on a company domain, SSH keys.

---

## 22. Handover checklist

A new owner needs access to (ask the previous owner; **never share these in chat or commit them**):

- [ ] GitHub repository (admin), including Actions secrets/variables
- [ ] Azure subscription / resource group (VM, Container Registry, Azure OpenAI, AI Search, Document Intelligence)
- [ ] VM password for `azureuser` (also stored as GitHub secret `VM_PASSWORD`)
- [ ] Registry admin password (registry → Access keys; also GitHub secret `ACR_PASSWORD`)
- [ ] The contents of `backend/.env` and the VM's `~/claimsense/.env` (Azure keys, `AUTH_SECRET`, `DEMO_PASSWORD`, `DB_PASSWORD`)
- [ ] Gmail account + App Password (only if email features are used)
- [ ] Latest database backup (`backups/` locally, `~/claimsense/backup-*.sql` on the VM)

First day: run the test suite locally, sign in to the live site, take a fresh backup, read `specs/README.md`.

---

## 23. Glossary

| Term | Meaning |
|---|---|
| **RAG** | Retrieval-Augmented Generation: find the relevant policy clauses first, then let the model explain using only them, with citations. |
| **Embedding** | Text turned into a list of numbers that captures its meaning, so similar meanings can be found quickly. |
| **Hybrid search** | Meaning-based (vector) search combined with keyword search in one query. |
| **OCR** | Optical Character Recognition: reading text out of an image or scan. |
| **Prompt injection** | Text inside a document that tries to give instructions to an AI. |
| **Rule set** | A saved version of all rule settings; claims record the version that scored them. |
| **Trace / span** | A trace is the full record of one request; spans are its timed steps. |
| **p95 latency** | 95% of requests finished faster than this time. |
| **Docker image / container** | An image packages the app with everything it needs; a container is a running copy. |
| **ACR** | Azure Container Registry: private storage for Docker images. |
| **CI/CD** | Automatic tests and builds on every change (CI), then automatic deployment (CD). |
| **Spec-driven development** | Write the specification and its tests first, then the code that makes them pass. |
| **Human-in-the-loop** | The AI prepares information; a person makes the decision. |
