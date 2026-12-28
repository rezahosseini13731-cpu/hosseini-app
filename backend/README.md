# HOSSEINI backend (FastAPI) — stage 1 skeleton

This directory holds the server-side application for HOSSEINI REAL ESTATE. It is
a **stage 1 skeleton only**: configuration, application factory, request
correlation and the error envelope. There is no database connection, no ORM
model, no migration, no business endpoint and no authentication yet.

Stage 1 of `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md` is "isolated development
environment". Details, decisions and test evidence are recorded in
`docs/BACKEND_STAGE1_ENVIRONMENT_AND_SKELETON_2026-12-25.md`.

## Hard rules this skeleton enforces

- **No default database.** `DATABASE_URL` is required; a missing value stops
  startup instead of falling back to a local file.
- **PostgreSQL only.** SQLite targets are rejected outright.
- **The canonical store is unreachable.** Any target naming `hosseini_ai.db`, or
  a backup of it, is refused at configuration time.
- **No DDL and no connection.** Nothing creates tables, and nothing connects at
  import or startup. `tests/test_isolation.py` scans for violations.
- **No credentials in output.** `Settings` excludes the DSN from `repr`; use
  `safe_database_target()` for diagnostics.
- **No business endpoint.** Read projections wait for an approved contract;
  writes wait for the idempotency stage.

## Requirements

- Python 3.14 (verified on 3.14.8; the pinned version is a proposed decision
  awaiting owner confirmation)
- A PostgreSQL development or test database. Nothing here connects to it yet.

## Setup

```bash
cd backend
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt
cp .env.example .env   # edit locally; .env is never committed
```

## Run

Use the factory flag so configuration is validated at startup:

```bash
export DATABASE_URL="postgresql+psycopg://hosseini_app:change-me@127.0.0.1:5432/hosseini_dev"
.venv/bin/python -m uvicorn app.main:create_app --factory --port 8080
curl http://127.0.0.1:8080/health
```

## Test

```bash
cd backend
.venv/bin/python -m pytest
```

## Configuration

| Variable | Required | Default | Meaning |
|---|---|---|---|
| `DATABASE_URL` | yes | none | Explicit PostgreSQL development/test target |
| `BACKEND_ENVIRONMENT` | no | `development` | One of `development`, `test`, `staging`, `production` |
| `BACKEND_API_PREFIX` | no | `/api/v1` | Versioned route namespace |
| `BACKEND_ENABLE_DOCS` | no | `false` | Serves `/api/v1/docs` and the OpenAPI schema |

## Surface

| Route | Purpose |
|---|---|
| `GET /health` | Liveness only; no database probe, no configuration echo |
| `/api/v1/*` | Empty router, reserved for approved read-only routes |
| `/api/v1/docs` | Only when `BACKEND_ENABLE_DOCS=true` |

Errors always return the envelope proposed in
`docs/READ_ONLY_API_CONTRACT_PROPOSAL_v1_2026-12-20.md` section 7, with a
server-generated `request_id` matching the `X-Request-ID` response header.

## Not implemented, on purpose

Authentication, sessions, authorization, domain models, migrations, read
projections, write endpoints, synchronization, media, customer share links and
AI tooling. Each requires its own approved stage.
