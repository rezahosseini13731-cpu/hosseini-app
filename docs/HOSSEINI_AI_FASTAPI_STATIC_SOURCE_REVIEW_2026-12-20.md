# HOSSEINI AI — FastAPI Static Source Review

**Review date:** 2026-12-20  
**Review type:** Static, read-only source inspection  
**Status:** REVIEW COMPLETED WITH BLOCKERS — NOT PRODUCTION-READY  
**Owner-authorized scope:** Work Package A; no execution, database access, migration, test, or code modification.

## 1. Sources and repository baseline

### FastAPI source archive inspected

- Owner-uploaded archive: `3638617099621506817hosseini_ai_v01.zip`
- SHA-256: `610cbd07e1814a646013bff172dc333455b41c06b308f7704790f3b624f1e11e`
- ZIP integrity: readable; 2,982 entries.
- Source root: `hosseini_ai_v01/hosseini_ai_v01/`
- Static source files inspected:
  - `app/main.py`
  - `app/models.py`
  - `app/schemas.py`
  - `app/database.py`
  - `app/matching.py`
  - `app/matching_backup.py`
  - `requirements.txt`
  - `README_FA.md`
  - `migrate_offers.py`
  - `migrate_admin_use.py`
  - `upgrade_db.py`
  - `.env.example`

The archive also contains a large local `.venv` and four SQLite database files. Their contents were deliberately not opened or queried. No row-level business data was inspected.

### Second uploaded archive

- Owner-uploaded backup archive: `2054709290691272451hosseini_ai_v01_BACKUP_MATCHING_BEFORE_CHANGES_20261202 (2).zip`
- The file begins with a ZIP local-file header but has no readable end-of-central-directory record. Both Python ZIP inspection and `unzip -t` failed.
- It was not repaired, extracted, or inspected. Its contents and relationship to the current source are unknown. Request a fresh export if this backup is needed for a future comparison.

### GitHub repository checked

- Repository: `rezahosseini13731-cpu/hosseini-app`
- Research branch: `research/hosseini-ai-tool-contracts-20261220`
- Pre-audit branch head: `c9c9256e96adcd55e630c9d1b05ddb082e9bf645`
- Repository guidance (`AGENTS.md`) and `docs/SOURCE_READINESS.md` confirm this repo contains the Flutter prototype, not the FastAPI backend. The backend archive is a separate source lineage.
- At review time, PRs #1, #3, #4 and #5 were Draft/Open/Unmerged. No PR was changed or merged.

## 2. Executive result

The archive contains a real FastAPI/SQLAlchemy prototype that can inform a future adapter, but it is **not safe to connect to HOSSEINI AI or real business data as-is**.

The three selected v1 capabilities have different readiness:

| V1 capability | Existing starting point | Readiness |
|---|---|---|
| Property search/retrieval | `GET /properties`, `GET /properties/{id}`; property and offer models | PARTIAL — basic filters exist; no auth, pagination, robust Persian normalization, or explicit field-level policy |
| Owner/customer search | `GET /clients`, `GET /clients/{id}`; Client model | BLOCKED for owner/person scope — only Client exists; no canonical Person/Owner model or ownership relationships |
| Matching and explanation | `GET /matching/offer/{id}`, `GET /matching/property/{id}`; `matching.py` | BLOCKED pending domain-rule reconciliation — current numeric score and fixed rent/deposit conversion conflict with approved HOSSEINI rules |

**No AI integration should be implemented against these routes until the security and domain blockers below are resolved under separate approvals.**

## 3. What exists in the source

### API route families found in `app/main.py`

- Properties: create, list/search, get, update, delete.
- Offers: create, list, get, update, delete.
- Clients: create, list/search, get, update, delete.
- Rent-conversion setting: get and update.
- Matching: match one offer to clients; match one property to clients.
- Ad drafts: generate, list, approve.

The API is a private real-estate management prototype, version `0.8.0`, using FastAPI, SQLAlchemy 2 and Pydantic 2.

### Domain models found in `app/models.py`

- `Property`: physical property fields, legacy transaction/price columns, and owner name/phone strings.
- `Offer`: separate sale/rent offer linked to one property.
- `Client`: a client identity plus one set of criteria.
- `AdDraft`: draft linked to property and optionally offer.
- `AppSetting`: key/value settings.

The separation of physical Property and Offer is a useful existing direction and aligns with the approved product model.

## 4. Critical blockers and domain conflicts

### A. Authentication and authorization — CRITICAL

- The inspected route handlers use database dependencies but no visible authenticated actor, permission dependency, role check, or customer-share capability check.
- No server-enforced owner/customer data scope is present in the inspected route layer.
- List/get endpoints return records directly from the database query path.
- Consequently, these routes must be treated as untrusted internal prototype endpoints, not as an AI tool surface.

**Result: FAIL for any real-data or customer-facing connection.** A prompt instruction or Flutter-side hiding is not a substitute for server authorization.

### B. Import-time database DDL — CRITICAL

- `app/main.py` imports the engine and runs `Base.metadata.create_all(bind=engine)` at module import.
- The adjacent comment says structural changes should be applied through migrations, but the import-time call still exists.
- This is a startup side effect and must be addressed before any safe application startup/import workflow is considered.

This review did not import or execute the application.

### C. Owner and Person domain — BLOCKER

- There is no canonical `Person`, `Owner`, or ownership-association model in the inspected source.
- Owner name and phone are stored as fields on Property.
- This cannot safely represent one person with multiple roles, multiple owners per property, one owner across multiple properties, representation distinct from ownership, or phone-number history.
- The current Client model is not a replacement for the approved canonical Person model.

### D. Matching rules — BLOCKER

The current `matching.py`:
- calculates and returns a numeric score;
- uses fixed point weights for budget, location, area, deed/use and features;
- sorts results by score;
- uses a default rent-to-deposit multiplier of 30.0;
- treats several zero/default values as if they were meaningful values;
- applies its own status/type eligibility assumptions.

These behaviors conflict with the approved HOSSEINI rules:
- hard criteria determine eligibility;
- optional preferences may explain/rank but must not silently become hard exclusions;
- Unknown is not zero, false, or a mismatch;
- no numeric score or fixed weights before validation;
- no fixed rent/deposit conversion ratio.

The existing matching implementation is evidence of current prototype behavior only. It must not be wrapped and presented as the approved HOSSEINI matching engine.

### E. Search quality and boundedness — PARTIAL

- Property search supports basic substring matching for title/features and neighborhood, plus several exact/range filters.
- Client search supports basic name/phone substring search and selected criteria filters.
- No pagination or explicit maximum page size is present in the inspected list endpoints.
- No explicit Persian/Arabic digit normalization, Tehran neighborhood alias normalization, or typed natural-language criteria parser is present in these files.
- Transaction prices belong to Offer, not Property; an AI property-search adapter must query and authorize related offers deliberately rather than assume property-level price fields are authoritative.

### F. Data completeness semantics — RISK

- Several schema/model fields default to numeric zero or empty strings.
- The source does not consistently distinguish unknown, not supplied, false, not applicable, and actual zero.
- AI contracts must not expose these defaults as verified facts without a provenance/completeness layer.

### G. Destructive operations and lifecycle — RISK

- Property, Offer and Client DELETE routes physically delete records.
- There is no inspected archive/trash/recovery/audit enforcement around these routes.
- This conflicts with the approved retention, archive, recovery and immutable audit direction.
- These mutation routes must not be exposed as AI tools.

### H. Database and deployment posture — NOT READY

- `app/database.py` points to a local SQLite database file.
- README explicitly describes the backend as an initial private version and says authentication, permissions, backup and deployment are not yet present.
- The target product direction is PostgreSQL and server-authoritative data, but no migration or conversion was performed or proposed as an automatic action.
- The archive's `.venv` is local environment material and should not be copied into GitHub.

## 5. Migration files — static observations only

The following files were read as text only and were not executed:

- `migrate_offers.py`: creates an offers table, adds offer linkage to ad drafts, and migrates legacy property transaction data. It copies a local database backup before modifying the database.
- `migrate_admin_use.py`: reads and rewrites property administrative-use values using a whitelist of accepted strings.
- `upgrade_db.py`: adds property/client columns and creates a settings table; it seeds the rent/deposit multiplier as `30`.

These scripts are historical migration artifacts, not authorization to run them. Their compatibility with the approved reference database, current schema, and future PostgreSQL target has not been established.

## 6. Recommended v1 AI integration boundary

Do not connect the model directly to this FastAPI app yet.

After separate approval and remediation, the intended narrow read-only surface should be:

1. Property search/get, with related Offer facts returned only under explicit rules.
2. People search/get, only after canonical Person/Owner/Client relationships and field-level permissions exist.
3. Matching evaluation, only after deterministic eligibility rules implement the approved hard-filter / optional-preference / unknown semantics.

The model should only interpret Persian language, ask for clarification when material information is ambiguous, call allowlisted typed tools, and explain evidence returned by deterministic services. It must not write SQL, access the database, infer permissions, or create/update/delete records.

## 7. Findings by severity

| Severity | Finding | Gate |
|---|---|---|
| Critical | No visible authentication/authorization/share-scope enforcement | Blocks all real-data AI access |
| Critical | Import-time `create_all` DDL | Blocks safe startup/import until corrected |
| High | No canonical Person/Owner/ownership relationships | Blocks owner/person search |
| High | Numeric matching score and fixed conversion ratio | Blocks matching reuse |
| High | Physical DELETE routes without archive/audit model | Exclude all mutation tools |
| Medium | SQLite prototype configuration | Not production-ready |
| Medium | No pagination/bounded list contract | Must be addressed before tool exposure |
| Medium | Weak unknown/zero/false semantics | Must be normalized before AI use |
| Medium | Basic substring search only | Requires Persian-aware typed search layer |

## 8. Review limits and actions not taken

- No application import, startup, execution, or server launch.
- No database or backup file opened, queried, migrated, or modified.
- No migration, test, seed, or shell command from the project was executed.
- No source code, configuration, dependency, secret, environment, database, schema, or migration was changed.
- No synthetic fixtures, parser, adapter, provider connection, or AI integration was created.
- No APK/IPA build, release, merge, or deployment was performed.
- No row-level real business data was viewed.

This is a static source review, not a penetration test, full security audit, production readiness certification, or proof that no additional routes exist outside the inspected archive.

## 9. Next step

Prepare a short remediation and contract-reconciliation proposal for Owner review, prioritized in this order:

1. Establish a safe FastAPI startup boundary and remove import-time schema mutation through a separately approved code change.
2. Design server-side authentication, authorization, owner scope, and customer share enforcement before any AI data access.
3. Define canonical Person/Owner/Client and ownership relationships against the approved domain decisions.
4. Replace the prototype matching behavior with the approved deterministic eligibility semantics.
5. Define bounded, typed, paginated, provenance-aware read contracts for the three v1 capabilities.

This report does not authorize any of those code, schema, database, migration, provider, or infrastructure changes.
