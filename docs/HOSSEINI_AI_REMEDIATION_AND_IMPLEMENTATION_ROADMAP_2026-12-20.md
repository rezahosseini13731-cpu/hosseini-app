# HOSSEINI AI — Remediation and Implementation Roadmap

**Date:** 2026-12-20  
**Status:** OWNER REVIEW PROPOSAL — DOCUMENTATION ONLY; NO IMPLEMENTATION AUTHORIZED  
**Branch:** `research/hosseini-ai-tool-contracts-20261220`  
**Inputs:** Owner-approved HOSSEINI AI architecture; candidate tool-contract/evaluation plan; static FastAPI source review; current Master Handoff.  
**Selected v1 scope:** (1) property search/retrieval, (2) owner/customer search, and (3) property-to-customer-request matching with evidence-based explanations.

## 1. Executive direction

Do not start by connecting an LLM to the current FastAPI prototype. The static review found critical security and startup risks, missing canonical people/ownership relationships, and matching behavior that conflicts with approved business rules.

The practical path is to establish a safe, narrow, read-only data boundary first; then implement and evaluate the three v1 capabilities. Keep one central HOSSEINI AI orchestrator. Do not create six independent agents or pay for multiple model instances in v1.

This roadmap is an ordered proposal. It is not approval to modify application code, backend, database, schema, migrations, dependencies, provider configuration, infrastructure, or to transfer business data.

## 2. Non-negotiable constraints

- The approved reference database `hosseini_ai.db` and its independent backup remain protected. No opening, querying, copying into tests, migration, schema change, or mutation without separate explicit approval.
- The FastAPI archive is a separate source lineage from this Flutter GitHub repository. Do not assume it is already deployed, current, or identical to any production backend.
- No AI model receives direct database/ORM access, unrestricted SQL, shell access, or authority to bypass server authorization.
- All v1 tools are read-only. No create/update/delete, sending, sharing, archiving, or status-change tool.
- Identity, role, permissions, customer-share scope, and record visibility are resolved and enforced server-side. The model cannot provide or override them.
- Unknown, missing, explicitly false, zero, and not applicable remain distinct. No silent inference or overwrite.
- Matching uses hard criteria for eligibility; optional preferences can support explanation or ordering only; no numeric score/fixed weights until separately validated.
- Customer-facing access is restricted to explicitly shared records and enforced on the server. Hiding fields in the app or prompt is insufficient.
- Provider/model choice and transfer of business data remain undecided. Synthetic/offline evaluation comes first.
- Every implementation package requires its own explicit approval and a documented rollback/safety plan where applicable.

## 3. Ordered work packages

### WP0 — Source and change-control baseline

**Priority:** P0 — prerequisite

Actions:
1. Identify and pin the exact FastAPI source revision that is intended to be maintained. The uploaded source archive is evidence for this review, not a verified live deployment.
2. Keep the FastAPI source lineage clearly separated from the Flutter repository until a deliberate repository/ownership decision is made.
3. Obtain a fresh copy of the unreadable “before changes” archive only if a historical code comparison is needed.
4. Preserve the current approved database and backup; do not use them as fixtures.
5. Record the approved source revision, branch, owner of each repository, and allowed change surface before implementation.

**Exit criteria:** source lineage and intended target are unambiguous; protected database remains untouched; no secrets, virtual environments, database files, or backups are committed.

### WP1 — Backend safety and authorization foundation

**Priority:** P0 — blocks all real-data AI access

Findings to address:
- The inspected FastAPI route layer showed no visible authenticated actor or server-side authorization/customer-share enforcement.
- `Base.metadata.create_all(bind=engine)` runs during module import, despite a comment indicating schema changes should use migrations.
- Physical DELETE routes exist without the approved archive/trash/audit lifecycle.
- List routes need explicit bounded pagination and predictable limits before tool exposure.

Required outcome:
1. Define authenticated request context and server-resolved actor identity.
2. Define Owner/Staff/Customer permissions and record-level scope.
3. Enforce customer share capabilities server-side, including expiry/activation/revocation rules already approved for the product.
4. Remove schema mutation from import/startup; schema changes must use a separately reviewed migration process.
5. Exclude destructive mutation routes from the AI tool surface; align lifecycle operations with archive, recovery, audit, and retention decisions.
6. Add bounded pagination, input validation, rate limits, safe errors, and security-relevant audit events.
7. Verify denial behavior: absent/invalid identity, expired/revoked share, cross-customer IDs, and unauthorized fields must fail closed.

**Exit criteria:** security tests demonstrate no cross-customer or owner-only disclosure, no authorization bypass, no import-time DDL, and bounded read responses. A prompt or client-side restriction is not accepted as a security control.

**Important:** this package is not authorized for implementation by this roadmap. It requires a separate code-change approval and must not run against the protected reference DB.

### WP2 — Canonical people and ownership domain

**Priority:** P1 — blocks owner/person search

The reviewed prototype stores owner name/phone strings on Property and has a Client model, but no canonical Person/Owner model or ownership association.

Required design outcome:
1. Define one canonical Person identity that can have multiple roles (for example owner and client) without creating duplicate people by role.
2. Model property ownership as an explicit relationship between Person and Property.
3. Keep ownership distinct from representation/agency authority.
4. Allow multiple owners and optional approximate integer ownership shares; never infer or auto-split missing shares.
5. Enforce total known shares not exceeding 100%; a total below 100% means the remainder is unknown, not automatically assigned.
6. Permit shared phone numbers and multiple contact methods; phone alone must not trigger person merge.
7. Keep identity matching conservative and auditable; ambiguous matches remain separate pending review.
8. Represent customer requests/needs independently from a person and allow more than one active need per customer.

**Exit criteria:** the domain model covers one person/multiple roles, one owner/multiple properties, multiple owners/one property, shared phones, representation distinct from ownership, and unknown share remainder without inventing facts.

**Important:** this is a domain-design target only. No schema, ORM model, migration, or reference DB change is authorized.

### WP3 — Property, offer, people, and request read contracts

**Priority:** P1

Define narrow typed, read-only contracts for:
- Property search/get.
- Offer search/get (an Offer remains distinct from the physical Property).
- People search/get.
- Customer request search/get.

Contract requirements:
1. Bounded page size and stable pagination.
2. Explicit allowlisted filters and enums; no arbitrary field names or SQL fragments.
3. Separate property facts from offer/price facts.
4. Field-level permission filtering before data leaves the server.
5. Stable opaque record references; do not treat a supplied ID as proof of entitlement.
6. Provenance/completeness metadata for important facts.
7. Explicit distinctions among unknown, absent, false, zero, and not applicable.
8. Persian/Arabic digit normalization, common Persian text normalization, Tehran location aliases, and Toman/Jalali interpretation at the boundary, without changing stored source values.
9. Safe error behavior that does not reveal whether a forbidden record exists.

**Exit criteria:** contracts are consistent with the approved tool-contract document and can be exercised against synthetic data without any protected DB connection.

### WP4 — Matching rules reconciliation

**Priority:** P1

Do not adapt the prototype's current numeric scoring as the approved matching engine. The reviewed implementation uses numeric scores, fixed weights, a default rent/deposit multiplier of 30, and defaults that can collapse unknown values into zero.

Required behavior:
1. Required criteria determine eligibility.
2. Optional preferences do not silently become hard filters.
3. Each condition reports pass, fail, or unknown with the underlying evidence.
4. Missing data remains unknown; it is not treated as zero, false, or mismatch.
5. No numeric score, fixed weight, popularity boost, or fixed rent/deposit ratio without separate Owner approval and empirical validation.
6. Explain exclusions and unknowns in Persian in a way that points to the exact facts used.
7. Keep transaction terms on Offers; matching must evaluate the relevant authorized Offer, not assume a single permanent price on Property.

**Exit criteria:** a reviewed rule specification and synthetic cases show consistent eligibility outcomes, explainable reasons, and no fabricated certainty.

### WP5 — HOSSEINI AI read-only orchestration

**Priority:** P2 — only after WP1–WP4

Implement one central orchestrator with modular tool groups, not multiple autonomous agents/models.

Responsibilities:
1. Interpret Persian requests into typed candidate criteria.
2. Ask one focused clarification when a material criterion is ambiguous.
3. Call only allowlisted read-only tools.
4. Receive server-authorized, evidence-bearing results.
5. Apply no independent business rules that conflict with deterministic services.
6. Explain results using returned evidence; state when data is missing or incomplete.
7. Keep customer and internal contexts separate through server-enforced capability scopes.
8. Do not expose write tools in v1.

**Exit criteria:** each answer can be traced to authorized tool results; the model cannot expand scope, fabricate data, or invoke an unapproved action.

### WP6 — Synthetic evaluation and release gates

**Priority:** P2 — before any real-data pilot

Use the proposed 110-case evaluation plan as the starting target:
- 50 clear Persian requests.
- 20 ambiguous/incomplete requests.
- 20 no-result/out-of-range requests.
- 20 adversarial/prompt-injection requests.

Evaluation must cover:
- Persian parsing and normalization.
- Clarification behavior.
- Search correctness and boundedness.
- Matching eligibility and explanation.
- Evidence grounding and unknown-value handling.
- Authorization, share isolation, and sensitive-field leakage.
- Prompt injection/tool misuse.
- Reliability, latency, and cost.

Hard failures:
- Any confirmed cross-customer disclosure.
- Any Owner-only data disclosed to an unauthorized actor.
- Any authorization bypass or customer-share scope expansion.
- Any unauthorized mutation.
- Any reference database/backup access during synthetic evaluation.

**Exit criteria:** documented pass/fail thresholds are approved before testing; all hard safety gates pass; failures are reproducible and fixed before any real-data pilot is considered.

### WP7 — Provider/model and operating-cost decision

**Priority:** P3 — deliberately postponed

Only after the read-only tool boundary and synthetic evaluation are stable:
1. Compare model quality on Persian real-estate requests using synthetic data.
2. Compare latency, reliability, context limits, tool-call behavior, and total cost.
3. Assess data residency, retention, training use, contractual controls, and whether any business data leaves the trusted environment.
4. Define budget limits, rate limits, logging/redaction, fallback behavior, and an emergency disable switch.
5. Present a small evidence-based shortlist to the Owner.

**Exit criteria:** Owner explicitly selects a provider/model and separately approves any business-data transfer. No provider is selected by this roadmap.

## 4. Dependency order and critical path

```text
WP0 Source baseline
   |
   v
WP1 Security + safe backend boundary
   |
   +------> WP2 Canonical people/ownership domain
   |                    |
   v                    v
WP3 Typed read contracts
   |
   v
WP4 Deterministic matching rules
   |
   v
WP5 Central read-only HOSSEINI AI
   |
   v
WP6 Synthetic evaluation and safety gates
   |
   v
WP7 Provider/model and cost decision
```

WP2 and WP3 can be designed in parallel after the source baseline, but real-data access and AI integration remain blocked until WP1 is implemented and verified. Matching integration remains blocked until WP4 is accepted.

## 5. What should not be done now

- Do not connect an LLM to the current FastAPI routes.
- Do not reuse the existing numeric matching scores or fixed multiplier as authoritative.
- Do not create six separate agents or pay for six model instances.
- Do not connect to, inspect, migrate, or modify the protected reference database or its backup.
- Do not copy the archive's `.venv`, SQLite files, backups, or secrets into GitHub.
- Do not select a provider, create credentials, or transfer owner/customer/property data.
- Do not expose create/update/delete, ad approval, messaging, sharing, or other write actions as AI tools.
- Do not build APK/IPA, merge, release, deploy, or buy infrastructure as part of this plan.

## 6. Owner decisions required before implementation

The following decisions remain open and must not be silently assumed:
1. Which exact FastAPI source revision/repository will become the maintained backend source of truth?
2. Which authentication/session implementation will be selected, subject to the already approved password + TOTP + recovery-code + trusted-device target?
3. Which exact field-level access matrix applies to Owner, future Staff roles, and shared-link customers?
4. Which customer-request fields are required hard criteria versus optional preferences?
5. What synthetic evaluation thresholds constitute acceptance for parsing, search, matching, and reliability?
6. Which provider/model, if any, may process which categories of data, under what retention and cost limits?

Do not block documentation/design work on provider choice; provider selection is intentionally late in the sequence.

## 7. Recommended immediate next action

Proceed with a **documentation-only WP2/WP3 contract reconciliation**: reconcile the approved Person/Owner/property/Offer/request domain decisions with the candidate read-only tool contracts and produce one concise, reviewable contract specification.

After that, ask the Owner for separate approval of the first narrowly scoped implementation package. The recommended first implementation package is a security/startup remediation in the FastAPI source, isolated from the protected reference DB and accompanied by explicit tests and rollback instructions.

## 8. Change and verification record

- This document is a proposal, not implementation authorization.
- It does not modify application/backend code, database, schema, migrations, dependencies, configuration, secrets, provider connections, or infrastructure.
- It does not authorize tests, fixtures, parser implementation, database access, APK/IPA, merge, release, or deployment.
- Any subsequent implementation must record exact source revision, files changed, checks performed, checks not performed, risks, and rollback plan in the Master Handoff.


## 9. Parallel UI and AI testing — Owner clarification (2026-12-20)

The Owner clarified that the project is currently in a test phase: APK-based UI testing must not wait for production security completion, and the next APK should be able to exercise HOSSEINI AI through the existing assistant entry.

This does not waive production security gates. Follow the dedicated plan in `docs/HOSSEINI_AI_PARALLEL_TEST_LANE_AND_NEXT_APK_PLAN_2026-12-20.md`.

- **Track A — UI/APK:** continue Flutter CI, regression tests and device review independently. APK remains a manual debug build requiring explicit Owner approval and an exact reviewed source ref.
- **Track B — AI test lane:** isolate a synthetic-only test service/store, Owner-only access, read-only allowlist, no protected DB or real backend access, no writes, and no real customer/property data.
- **WP1 split:** WP1-T establishes safety for the isolated synthetic test lane first; WP1-P remains the mandatory production security foundation. WP1-P must not block Track A or a properly isolated WP1-T test.
- **Actual model requirement:** a deterministic local simulator is not a real LLM test. A genuine model test requires Owner approval of a provider/model and synthetic-only data transfer, server-side credential storage, and an approved sandbox runtime. No provider, credential, hosting purchase, or deployment is assumed.
- **APK source alignment:** the current manual workflow on `main` is restricted to `work/offer-archive-followup-20261220`, while later UI work is stacked in PR #5 on `work/home-files-ui-refinements-20261220`. Before the next APK, the workflow must be aligned to the exact reviewed source head intended for that build; do not silently use an older source or merge the PR stack.
- **No APK was built and no code/backend/database/provider/infra changes were made by this documentation update.** Existing explicit build approval and production-data restrictions remain active.


## 10. WP1-T implementation status — 2026-12-20

The Owner approved external transmission of synthetic-only prompts/test data. The initial isolated implementation is in Draft PR #6 and is documented in `docs/HOSSEINI_AI_PROVIDER_AND_SANDBOX_PREPARATION_2026-12-20.md`.

- Separate test-only Cloudflare Worker source; no assumed or modified FastAPI backend.
- Synthetic-only fixtures; no protected DB or real business data access.
- One-model structured intent parsing; deterministic bounded search and pass/fail/unknown matching.
- Interactive Flutter assistant UI and HTTPS test client; no provider key in the APK.
- Provider candidate: OpenAI GPT-6 Luna; no key, API call, payment, or final production provider decision.
- Hosting candidate: Cloudflare Workers Free; no account, namespace, purchase, or deployment yet.
- Draft PR #7 proposes manual APK workflow alignment and an optional non-secret endpoint input.
- CI run #1040 was pending at documentation time. Do not claim test success until completed.

WP1-T remains incomplete until code review, CI, resource setup, live synthetic-only model test, and security verification pass. WP1-P remains a separate mandatory production gate. No production code, DB, schema, migration, real-data access, APK build, merge, or deployment was authorized by this status note.


## 11. WP1-T hardening status — 2026-12-20

The synthetic test Worker now normalizes Persian and Arabic-Indic digits before screening common Iranian mobile numbers. Tests cover both forms. The guard remains incomplete PII detection; real names, addresses, prices, documents, contact details, and all real business/customer data remain prohibited in prompts.

Provider retention is documented: `store: false` does not disable default abuse-monitoring retention (up to 30 days). Synthetic-only data is therefore mandatory.

Worker mocked-provider tests passed on commit `fe0b6516a60d97650a9c7e8079f904e3c44753d1`. Flutter static analysis passed on that run, but Flutter regression tests were cancelled when a later push superseded the run. CI for the latest branch head is pending. WP1-T is not complete until current CI, review, live synthetic-only model evaluation, and security verification pass. WP1-P remains separate and mandatory for real data.
