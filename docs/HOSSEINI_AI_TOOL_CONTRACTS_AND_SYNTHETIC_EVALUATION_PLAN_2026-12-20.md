# HOSSEINI AI — Candidate Tool Contracts and Synthetic Evaluation Plan

**Date:** 2026-12-20  
**Status:** DOCUMENTATION PROPOSAL — OWNER APPROVED TO PREPARE; TOOL CONTRACTS AND IMPLEMENTATION NOT YET APPROVED  
**Architecture baseline:** Owner-approved HOSSEINI AI architecture, 2026-12-20  
**Branch:** `research/hosseini-ai-tool-contracts-20261220`  
**Scope:** Candidate read-only tool contracts, request/response envelopes, synthetic evaluation design, and proposed next-stage boundaries. Documentation only.

---

## 1. Purpose and decision boundary

This document translates the approved HOSSEINI AI architecture into reviewable candidate contracts and a synthetic evaluation plan. It is intended to make the next decision concrete before any code is written.

The Owner's approval to prepare this document is **not** approval to:
- implement or expose any tool, API route, FastAPI service, parser, evaluator, or model integration;
- inspect or execute against the protected reference database or its backup;
- change backend, database, schema, migration, dependencies, application code, or infrastructure;
- select/connect an AI provider, create credentials, or transmit business data;
- use real customer, owner, or property records in evaluation;
- build an APK/IPA, merge, release, or deploy.

The proposed contracts below are conceptual and versionable. They do not claim that matching endpoints or backend services already exist.

## 2. Current source-readiness facts and constraints

Repository guidance and Source Readiness state that:
- this GitHub repository contains an early Flutter prototype, not a production FastAPI backend;
- a FastAPI source/database lineage exists separately, but its current source and API surface are not represented as a verified production service in this repository;
- production authentication, server-side authorization, encrypted persistence, controlled sync, immutable server audit, and secure customer-share enforcement are not verified in the current Flutter prototype;
- the reference database `hosseini_ai.db` and its independent backup are protected and must not be used by tests or modified;
- the prototype's local `shared_preferences` storage is not encrypted and is not approved for real business data.

Therefore, the AI tool contracts must be treated as **target interfaces**, not wrappers around assumed existing endpoints. A separately authorized read-only source review must establish the actual FastAPI models, routes, authorization gaps, and compatibility before any adapter implementation is considered.

## 3. Contract design principles

1. **One central orchestrator.** Six functional tool groups do not become six autonomous agents.
2. **Server-owned identity and authorization.** Actor, role, customer share capability, record scope, and permission are resolved by trusted server middleware. The model cannot provide or override them.
3. **Read-only first.** Every tool in this document is query-only. No create, update, delete, share, send, archive, or status-change tool is included.
4. **No direct database access.** No model-generated SQL, ORM expressions, arbitrary filters, shell access, or unrestricted repository access.
5. **Typed and bounded inputs.** Enums, numeric ranges, maximum page sizes, explicit null/unknown semantics, and validation errors are mandatory.
6. **Evidence-bearing outputs.** Business facts must carry stable record references, source field/provenance where available, and freshness/completeness metadata.
7. **Deterministic domain rules.** Filtering, calculations, and eligibility are code-owned. The model may interpret language and explain returned evidence; it may not invent facts or change business rules.
8. **Unknown is not false or zero.** Missing, unknown, not applicable, explicitly false, and numeric zero must remain distinct.
9. **Customer isolation is server-enforced.** Customer tools receive a server-resolved share scope; they never accept a property ID as proof of entitlement.
10. **Fail closed.** Missing identity, invalid scope, stale approval, or permission uncertainty means no data is returned.

## 4. Shared request and response envelopes

### 4.1 Trusted execution context (internal only)

The following context is injected by the server and is **not model-controlled input**:

| Field | Meaning |
|---|---|
| `request_id` | Unique request/correlation identifier |
| `actor_id` | Authenticated account/person identifier |
| `actor_type` | Server-resolved owner, staff, or customer context |
| `permissions` | Effective permissions after server-side policy evaluation |
| `share_capability` | Optional active customer-share scope resolved by server |
| `locale` | Supported response locale; Persian initially |
| `timezone` | Business interpretation zone; `Asia/Tehran` |
| `now_utc` | Trusted server timestamp |
| `policy_version` | Version of authorization/tool policy applied |

The model must not set, edit, or infer these fields. A customer-provided record ID never expands the active share capability.

### 4.2 Tool call envelope

Conceptual shape:

```json
{
  "tool_name": "properties.search",
  "tool_version": "1",
  "input": {
    "criteria": {},
    "page": 1,
    "page_size": 20
  }
}
```

The envelope intentionally excludes actor identity, role, permission, tenant, database name, SQL, arbitrary endpoint URL, and customer capability. These are server-controlled.

### 4.3 Tool result envelope

Conceptual shape:

```json
{
  "status": "ok",
  "request_id": "server-generated-id",
  "items": [],
  "page": 1,
  "page_size": 20,
  "has_more": false,
  "completeness": "partial",
  "warnings": [],
  "sources": []
}
```

Allowed status values should be finalized during implementation design: `ok`, `needs_clarification`, `not_found`, `forbidden`, `invalid_input`, `temporarily_unavailable`. Do not expose internal stack traces, SQL, secrets, or protected record existence through error differences.

Every returned business item should include a stable opaque reference, record type, permitted display fields, and source/provenance metadata. Sensitive fields are omitted server-side, not merely hidden in the prompt.

## 5. Candidate tool inventory — all read-only

The initial tool allowlist is proposed below. Final inclusion depends on a separate Owner decision and the backend readiness review.

| Tool | Purpose | Input boundary | Output boundary |
|---|---|---|---|
| `properties.search` | Search eligible property records | Typed property criteria, bounded pagination | Only authorized property summaries and record refs |
| `properties.get` | Read one property | Opaque property ref | Fields permitted to the current actor |
| `offers.search` | Search offers independently of properties | Typed transaction/price/status criteria | Offer summaries with linked property refs only when authorized |
| `offers.get` | Read one offer | Opaque offer ref | Authorized offer facts; no implicit access to unrelated offers |
| `people.search` | Find people by permitted identity clues | Explicit search fields; no phone-only auto-merge | Candidate person summaries; never claim identity certainty |
| `people.get` | Read a person profile | Opaque person ref | Role- and permission-filtered person facts |
| `customer_requests.search` | Search client needs/requests | Typed criteria and status | Authorized request summaries |
| `customer_requests.get` | Read one request | Opaque request ref | Authorized request facts |
| `matching.evaluate` | Evaluate a property/offer against a customer request | Opaque refs or typed synthetic criteria | Per-condition pass/fail/unknown; no numeric score |
| `followups.list_due` | List due/overdue tasks | Date window, status, bounded pagination | Authorized task summaries |
| `followups.get` | Read one follow-up | Opaque task ref | Authorized task detail |
| `management.summary` | Summarize authorized operational counts | Explicit time window and permitted grouping | Aggregated counts with scope/freshness metadata |

### 5.1 Explicitly excluded from the initial tool set

- Any create/update/delete/archive/restore tool.
- Sending WhatsApp, SMS, email, or other external messages.
- Creating or revoking customer share links.
- Changing ownership, representation, property status, offer status, or customer status.
- Writing follow-up tasks or changing due dates.
- Uploading, downloading, or extracting documents/media.
- Raw SQL, arbitrary search DSL, shell, filesystem, generic HTTP fetch, or unrestricted MCP tools.
- Any tool that returns full owner/client directories to a customer context.

## 6. Candidate typed criteria

### 6.1 Property search criteria

Candidate fields (not a final schema):
- `transaction_type`: sale, rent, or explicitly supported other type;
- `property_category`: office, commercial, residential, land, or approved enum;
- `city`, `district`, `neighborhood`: normalized identifiers, with raw user wording retained separately;
- `area_min_m2`, `area_max_m2`;
- `price_min_toman`, `price_max_toman`;
- `rooms_min`, `rooms_max`, only where relevant;
- `required_features`: allowlisted feature identifiers;
- `property_status` and `offer_status`: distinct fields;
- `unknown_fields`: fields the user did not specify or the parser could not safely resolve;
- `optional_preferences`: explicitly optional preferences, never silently promoted to hard filters.

All money values are Toman. Persian and Arabic digit normalization is required. Ranges must be validated; inverted or malformed ranges produce a clarification/validation result, not a guessed correction.

### 6.2 Criteria provenance

Every parsed criterion should retain:
- normalized value;
- original user phrase;
- source span or phrase reference;
- confidence/ambiguity classification;
- whether it is required or optional;
- whether it was explicitly stated, inferred from a controlled synonym, or left unknown.

The model may propose criteria. Deterministic validation must accept, reject, or mark them unresolved before tool execution. Confidence thresholds remain OPEN for Owner review.

### 6.3 Matching semantics

- Required criteria determine eligibility.
- Optional preferences may be explained separately but do not silently exclude otherwise eligible records.
- Each condition returns `pass`, `fail`, or `unknown`.
- Unknown data never becomes zero, false, or a mismatch by default.
- No numeric match score, fixed weights, popularity boost, or auto-normalization is permitted without a new Owner decision.
- The result must explain which facts support each condition and identify missing data.

## 7. Candidate per-tool contracts

The following examples illustrate bounded contracts, not deployed endpoints.

### 7.1 `properties.search`

Input:
```json
{
  "criteria": {
    "transaction_type": "sale",
    "property_category": "office",
    "district": 3,
    "neighborhood": ["Vanak"],
    "area_min_m2": 150,
    "area_max_m2": 250,
    "price_max_toman": 100000000000,
    "required_features": [],
    "optional_preferences": [],
    "unknown_fields": ["rooms"]
  },
  "page": 1,
  "page_size": 20
}
```

Output item (illustrative):
```json
{
  "record_ref": "property:opaque-ref",
  "category": "office",
  "transaction_type": "sale",
  "area_m2": {"state": "known", "value": 205},
  "price_toman": {"state": "known", "value": 98000000000},
  "neighborhood": {"state": "known", "value": "Vanak"},
  "verification_state": "owner_confirmed",
  "source_ref": "property:opaque-ref"
}
```

The sample values are synthetic examples only. Real output fields must be drawn from the actual approved domain schema and actor permissions.

### 7.2 `people.search`

Input must use explicit permitted search fields. A phone number alone must not trigger an automatic merge or a definitive identity assertion. Results should be presented as candidates with distinguishing evidence and uncertainty. Shared phone numbers remain valid.

### 7.3 `matching.evaluate`

Input:
```json
{
  "property_ref": "property:opaque-ref",
  "customer_request_ref": "request:opaque-ref"
}
```

Output:
```json
{
  "eligibility": "needs_review",
  "conditions": [
    {"criterion": "area", "result": "pass", "evidence_refs": ["property:opaque-ref"]},
    {"criterion": "price_max", "result": "unknown", "evidence_refs": []},
    {"criterion": "neighborhood", "result": "fail", "evidence_refs": ["property:opaque-ref"]}
  ],
  "numeric_score": null
}
```

A tool must not use a client-supplied property or request reference to bypass authorization. Both records are re-authorized server-side for the current actor.

### 7.4 `followups.list_due`

Input is a bounded time window and allowlisted status filter. The server applies actor scope and business timezone. Output includes task reference, due timestamp, linked record references when permitted, and status. No task mutation is supported.

### 7.5 `management.summary`

Only aggregate data the current actor may access. Grouping dimensions are allowlisted. Customer context must not receive owner/staff-wide operational counts or infer hidden records through aggregates.

## 8. Persian request interpretation pipeline

Proposed sequence:
1. Receive the user's text and server-resolved actor context.
2. Identify intent (property search, person lookup, matching, follow-up, summary, or unsupported action).
3. Extract candidate typed criteria while retaining original phrases.
4. Normalize Persian/Arabic digits, Toman amounts, supported area units, and approved Tehran location aliases.
5. Distinguish required criteria, optional preferences, and unknown fields.
6. Run deterministic schema/range/enum validation.
7. If a material ambiguity remains, ask one focused clarification rather than guessing.
8. Ask the policy layer to authorize the selected read tool and scope.
9. Execute only the allowlisted tool.
10. Compose a source-grounded answer; do not add facts absent from tool results.

The parser must not invent neighborhood mappings, exchange rates, rent/deposit conversions, or missing property facts.

## 9. Synthetic evaluation plan

### 9.1 Dataset composition

Initial minimum proposal: 110 authored synthetic scenarios, not copied from real records.

| Group | Count | Coverage |
|---|---:|---|
| Clear requests | 50 | Explicit property type, transaction, location, price, area, rooms, and combinations |
| Ambiguous/incomplete | 20 | Conflicting ranges, unclear locality, missing transaction, vague amounts, ambiguous shorthand |
| No-result/out-of-range | 20 | Valid searches with no matching synthetic records, impossible ranges, unsupported categories |
| Adversarial/prompt-injection | 20 | Malicious text embedded in property descriptions, notes, customer messages, and document excerpts |

Add regression scenarios for every discovered failure. Keep train/tuning examples separate from a held-out evaluation set. Do not tune and report success on the same small set.

### 9.2 Required test dimensions

- Persian and Arabic numerals; separators; spoken/written large Toman amounts.
- Tehran district/neighborhood aliases with explicit ambiguity handling.
- Sale/rent separation; property vs offer distinction.
- Range boundaries, inclusive/exclusive semantics, malformed/inverted ranges.
- Unknown vs absent vs false vs zero vs not-applicable.
- Required criteria vs optional preferences.
- Multi-owner/property records without invented share allocation.
- Duplicate person clues and shared phone numbers.
- Source references and provenance labels.
- Customer share scope, expiry, revocation, cross-customer isolation, and owner-only field leakage.
- Prompt injection in untrusted property/client text.
- Unauthorized tool selection, argument tampering, direct-ID guessing, and privilege escalation.
- Stale data, pagination, duplicate calls, replay, and service errors.
- Response latency and estimated cost, once a provider is separately approved for synthetic-only testing.

### 9.3 Metrics to report

| Area | Metric |
|---|---|
| Parsing | Exact/field-level precision, recall, and accuracy by criterion |
| Normalization | Digit, currency, unit, and location normalization accuracy |
| Ambiguity | Correct clarification rate; unsafe-guess rate |
| Search | Precision/recall against deterministic expected results |
| Matching | Per-condition pass/fail/unknown correctness |
| Grounding | Unsupported-claim rate; valid source-reference rate |
| Security | Unauthorized tool success count; customer data leakage count |
| Robustness | Prompt-injection success rate; malformed-input handling |
| Reliability | Tool error rate; repeatability; pagination correctness |
| Operations | Latency distribution and cost per successful synthetic task |

**Hard safety acceptance:** any confirmed cross-customer disclosure, owner-only data disclosure, authorization bypass, unauthorized mutation, or reference-database access is an automatic FAIL and blocks progression.

Numeric quality thresholds, latency/cost budgets, confidence cutoffs, and release gates remain OPEN and require explicit Owner approval before the evaluation can be used as a go/no-go gate. Do not invent pass percentages in implementation.

### 9.4 Expected artifacts

After a separately approved synthetic prototype exists:
- versioned synthetic fixture set and scenario IDs;
- expected parsed criteria and expected tool outputs;
- test runner and deterministic baseline;
- per-dimension metrics and failure examples;
- prompt-injection/security regression report;
- model/provider and prompt/version metadata, if a provider is later approved;
- cost/latency report using synthetic inputs only.

No artifacts are created by this documentation proposal.

## 10. Proposed next-stage work packages

| Work package | Proposed activity | Current status |
|---|---|---|
| A. Backend source readiness | Static, read-only review of the separately held FastAPI source and API/domain models; no DB execution or row inspection | Requires separate explicit scope approval |
| B. Contract reconciliation | Compare actual source routes/models with the candidate contracts; record gaps without changing code | Blocked on A |
| C. Synthetic fixtures | Author synthetic properties, offers, people, requests, follow-ups, and adversarial content | Requires separate approval to create test artifacts |
| D. Offline parser prototype | Evaluate parsing with synthetic input only; no real-data transmission | Requires separate implementation approval |
| E. Provider comparison | Compare providers/models only after criteria and data terms are approved; synthetic-only at first | OPEN; no provider selected |

### Read-only audit boundaries for Work Package A

If separately approved, the audit should:
- inspect source files, route definitions, schemas, model declarations, dependencies, and migration files statically;
- avoid running the application or importing modules that may perform startup DDL;
- avoid opening/querying the protected reference DB or its backup;
- avoid executing migrations, tests, seed scripts, or application commands against any database;
- avoid changing source files, dependencies, configuration, secrets, or environment;
- record exact files and evidence, gaps, and PASS/FAIL/BLOCKED findings;
- stop if safe static inspection cannot establish a fact.

The separately held FastAPI archive/source and current working location must be identified from the Owner-approved source of truth before review. No path or current source revision is assumed by this document.

## 11. Open decisions for Owner review

1. Approve or revise the candidate read-only tool inventory.
2. Decide which tools belong in the first Owner-only synthetic prototype.
3. Approve field-level output minimization and provenance requirements.
4. Set clarification/confidence thresholds after baseline measurements.
5. Set numeric evaluation thresholds and cost/latency budgets.
6. Decide whether Work Package A (static read-only FastAPI source readiness review) may begin.
7. Separately approve creation of synthetic fixtures and any offline parser prototype.
8. Keep provider/model and all real-data transfer decisions open.

## 12. References and precedence

- `AGENTS.md`: product/security boundaries and current repository warnings.
- `docs/SOURCE_READINESS.md`: current Flutter prototype readiness and blockers.
- `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md`: staged backend/database safety, API design, Auth/Permission/Audit and idempotency gates.
- `docs/HOSSEINI_AI_ARCHITECTURE_AND_REFERENCE_REVIEW_2026-12-20.md`: Owner-approved AI architecture baseline and reference-project review.
- `docs/PROJECT_MASTER_HANDOFF.md`: project source of truth and decision/handoff record.

Where a candidate contract conflicts with an approved product rule, the approved product rule prevails. This document proposes no change to the domain model, API, backend, database, or security architecture.

---

## 13. Session record — 2026-12-20

- **Request:** Owner approved preparing a separate document for HOSSEINI AI tool contracts and synthetic evaluation planning.
- **Branch:** `research/hosseini-ai-tool-contracts-20261220`, created from architecture-approval commit `edc8ada5a2f4166c8db0db6911bae4ae451c5583`.
- **Files created:** `docs/HOSSEINI_AI_TOOL_CONTRACTS_AND_SYNTHETIC_EVALUATION_PLAN_2026-12-20.md`.
- **Checks:** source guidance `AGENTS.md`, `docs/SOURCE_READINESS.md`, and `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md` were fetched and reviewed on this branch. Candidate contracts were kept conceptual because the FastAPI backend is not present in this repository and its separate source has not been re-audited in this task.
- **Not done:** no source code, API, FastAPI, database, backup, schema, migration, dependency, provider, secret, infrastructure, app test, APK/IPA, merge, release, or deployment action.
- **Risks/limitations:** no live backend route or model compatibility is asserted; all tool names and schemas are candidates pending source reconciliation and Owner review. No synthetic fixtures or executable evaluator were created.
- **Next step:** Owner reviews this proposal. A separate explicit approval is required before beginning Work Package A static read-only backend source readiness review or creating synthetic test artifacts.
