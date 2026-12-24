# HOSSEINI REAL ESTATE — Read-only API Contract Proposal (v1)

**Status:** PROPOSAL FOR OWNER REVIEW — NOT APPROVED FOR IMPLEMENTATION  
**Prepared:** 2026-12-20  
**Target branch:** `work/foundation-hardening`  
**Contract style:** versioned, read-only, Owner-facing API  
**Basis:** canonical domain draft, Flutter ↔ FastAPI field mapping, security architecture draft, and current product decisions.

> This document defines a proposed read-only interface boundary. It does not create an OpenAPI implementation, authorize backend code changes, authorize database/schema/migration work, or make unresolved domain decisions. The legacy FastAPI v0.8 API is not the contract to implement.

## 1. Purpose and non-goals

The first integration boundary should let the Flutter app retrieve authorized Owner data from a server without enabling mutations. This supports a controlled first integration and allows response shapes, identity relationships, unknown-value handling, and pagination to be reviewed before any write path exists.

Included as proposal:
- Versioned route namespace: `/api/v1`.
- Owner-only read projections for core records and their relationships.
- Explicit separation of Person, Property, Offer, CustomerNeed, ownership, representation, property contacts, follow-ups, requests, visits, and histories.
- Stable serialization and a consistent error envelope.
- Read-side security and privacy constraints.

Explicitly excluded:
- All create/update/delete/archive/restore/approve/share operations.
- Authentication enrollment/login/recovery/session mutation endpoints; those require a separate reviewed identity contract.
- Customer-facing share-link/portal APIs.
- AI tool execution and write actions.
- Matching candidate APIs until the complete eligibility/unknown rules and output semantics are approved.
- Media upload/download URLs until storage, encryption, and access-grant design are approved.
- Direct SQL access, ORM details, database table design, and migration instructions.

## 2. Governing domain rules

The contract must preserve these existing decisions:
1. One canonical Person identity across all roles; role views must not create duplicate people.
2. One physical Property may have zero or many independent Offers.
3. Ownership, representation, and property contacts are separate relationships.
4. Unknown is never converted to zero, false, absent, or verified.
5. Similar names or shared phone numbers never trigger an automatic identity merge.
6. Ownership shares are optional integer percentages; totals above 100 are rejected; totals below 100 remain incomplete and are not auto-adjusted.
7. Property, Offer, Customer stage, CustomerNeed, FollowUp, match, and visit/request lifecycles remain independent.
8. Customer information field scope remains frozen; this contract does not expand it.
9. Customer-facing access is not part of this Owner API. A future customer API must return only server-generated, explicitly shared projections.
10. Server-side authorization is mandatory. UI visibility is not authorization.

## 3. Base protocol and conventions

### 3.1 Transport

| Item | Proposal | Approval status |
|---|---|---|
| Base path | `/api/v1` | PROPOSED |
| Methods in this contract | `GET` only | REQUIRED for this read-only phase |
| Transport | HTTPS/TLS only | REQUIRED |
| Authentication | Existing authenticated Owner session, supplied by a separately approved mechanism | Mechanism OPEN |
| Principal | Owner only in first release | APPROVED product direction |
| Content type | `application/json; charset=utf-8` | PROPOSED |
| Character encoding | UTF-8 | PROPOSED |
| Server time | RFC 3339 / ISO 8601 UTC timestamps | REQUIRED direction |
| Display calendar | Jalali conversion belongs in Flutter presentation; API timestamps remain UTC | APPROVED direction |
| Currency | Toman; never silently convert to Rial | APPROVED product convention |
| IDs | Stable opaque identifiers; exact representation OPEN | PROPOSED |

No endpoint in this document may mutate business data, create an audit-worthy business action, change status, approve an item, send a notification, or trigger an external side effect. A GET request must be safe and idempotent.

### 3.2 Resource identifiers

Use opaque string identifiers in the API, for example `per_...`, `prp_...`, `off_...`, and `need_...`, only as illustrative prefixes. The final ID format, entropy, collision strategy, and public/external identifier policy remain OPEN. Do not expose sequential SQLite primary keys as public identifiers or reuse Flutter demo-local integer IDs.

### 3.3 Time, money, and quantities

- All timestamps are server-generated or server-normalized UTC values with an explicit timezone marker, e.g. `2026-12-20T12:30:00Z`.
- The Flutter app formats dates for the user in the Jalali calendar and `Asia/Tehran`; it must not send Jalali display strings as canonical timestamps.
- Money is represented as typed numeric Toman values, not localized display strings. Integer Toman is the current proposal, not a finalized database precision decision.
- Area is a numeric quantity with an explicit unit (proposed square metres); exact precision/range remains OPEN.
- Sale price and rent terms are separate structures. Rent has separate deposit and monthly-rent amounts. No fixed rent/deposit conversion ratio is permitted.
- Unknown numeric values are represented as unknown/null according to the field contract, never as numeric zero by default.

### 3.4 Unknown and verification states

The API must not collapse these meanings:
- value not collected / unknown;
- explicitly absent (where the field supports absence);
- stated by owner;
- unverified;
- verified.

For parking and elevator, preserve exactly the three approved semantic values: `available`, `not_available`, `unknown` (presentation labels: «دارد»، «ندارد»، «نامشخص»). Do not serialize `unknown` as `false` or `0`.

Property information-validity labels remain the approved four distinct values: `verified`, `owner_stated`, `unverified`, `needs_update`. This is not the Property lifecycle status.

The exact common wire representation for other provenance/confidence fields remains OPEN. Until it is approved, do not invent a universal enum or imply that a missing JSON property means false.

## 4. Response envelope

A successful single-resource response is proposed as:

```json
{
  "data": {
    "id": "prp_example",
    "type": "property"
  },
  "meta": {
    "api_version": "1",
    "request_id": "req_example",
    "served_at": "2026-12-20T12:30:00Z"
  }
}
```

A successful collection response is proposed as:

```json
{
  "data": [],
  "page": {
    "next_cursor": null,
    "has_more": false
  },
  "meta": {
    "api_version": "1",
    "request_id": "req_example",
    "served_at": "2026-12-20T12:30:00Z"
  }
}
```

The envelope is a proposal. Exact metadata fields and cursor encoding require technical review. Cursors must be opaque, bound to the authenticated principal and filter/sort context, and must not grant access by themselves.

## 5. Proposed read endpoints

All routes below are **proposals**, not existing deployed endpoints. Every route requires a valid Owner session and record-level authorization on the server.

### 5.1 Owner context

| Method | Route | Purpose | Notes |
|---|---|---|---|
| GET | `/api/v1/me` | Return the authenticated Owner principal and minimal account context | Must not reveal secrets, MFA seeds, recovery codes, or tokens. |

This endpoint does not define login, TOTP enrollment, recovery, trusted-device registration, or session revocation.

### 5.2 Properties

| Method | Route | Purpose | Proposed query filters |
|---|---|---|---|
| GET | `/api/v1/properties` | List authorized Property summaries | `category`, `property_status`, `information_validity`, `location_id`, `updated_after`, `cursor`, `limit` |
| GET | `/api/v1/properties/{property_id}` | Retrieve one Property and approved summary fields | No implicit expansion into unrelated people or private histories |
| GET | `/api/v1/properties/{property_id}/offers` | List Offers belonging to one Property | Independent Offer lifecycle |
| GET | `/api/v1/properties/{property_id}/ownership` | Read ownership relationships and optional shares | Preserve incomplete remainder; never auto-fill |
| GET | `/api/v1/properties/{property_id}/representations` | Read representation/authority relationships | Do not imply ownership |
| GET | `/api/v1/properties/{property_id}/contacts` | Read property contacts such as guard/caretaker/viewing contact | Contact role is scoped to this Property |
| GET | `/api/v1/properties/{property_id}/activities` | Read Property timeline projection | Not a substitute for immutable security audit |

The seven approved category values are distinct: `administrative`, `commercial`, `residential`, `redevelopment_land`, `multi_property`, `villa`, and `land` (Persian labels remain the user-facing source). The exact canonical wire enum and category-specific attribute dictionaries are OPEN. These illustrative English values must not be implemented until the Owner approves the wire vocabulary.

Property status enumeration and transitions remain OPEN. Do not reuse Offer status, information validity, or archive state as one generic status.

### 5.3 Offers

| Method | Route | Purpose | Proposed query filters |
|---|---|---|---|
| GET | `/api/v1/offers` | List authorized Offer summaries | `property_id`, `transaction_type`, `offer_status`, `updated_after`, `cursor`, `limit` |
| GET | `/api/v1/offers/{offer_id}` | Retrieve one Offer with typed terms | Sale and rent terms remain distinct |
| GET | `/api/v1/offers/{offer_id}/activities` | Read Offer negotiation/lifecycle timeline | No mutation or approval side effect |

Illustrative terms shape only:

```json
{
  "transaction_type": "rent",
  "terms": {
    "deposit_toman": 0,
    "monthly_rent_toman": 0
  }
}
```

The zero values above are placeholders to show field placement, **not** valid representations of unknown or free terms. In real responses, unknown values must be explicitly represented according to the approved field-level nullability/provenance rules. The final financial schema and integer range are OPEN.

### 5.4 People and customer needs

| Method | Route | Purpose | Proposed query filters |
|---|---|---|---|
| GET | `/api/v1/people` | Search/list canonical Person records | `role`, `q`, `updated_after`, `cursor`, `limit` |
| GET | `/api/v1/people/{person_id}` | Retrieve one canonical Person and role assignments | All role views resolve to the same Person ID |
| GET | `/api/v1/people/{person_id}/customer-profile` | Retrieve customer-role profile, if present | 404/absence semantics require final decision |
| GET | `/api/v1/people/{person_id}/customer-needs` | Retrieve independent CustomerNeed records | Each need has its own stable ID and lifecycle |
| GET | `/api/v1/people/{person_id}/activities` | Retrieve Person timeline projection | Contact/communication events remain in Person context |

The UI People directory has four approved filters: Customers (default), Owners, Guards/Caretakers, and Other people. There is no visible “All people” filter. The API's `role` filter is a technical query facility, not permission to add a fifth UI filter or invent subcategories under Other people.

A phone match is not identity proof. Two different Person records may intentionally share a phone number. No read endpoint may merge records or present a phone-only match as confirmed identity.

The Customer information field catalogue is frozen. This proposal only exposes its already-defined profile/need boundaries; it does not add fields. Customer stage and CustomerNeed status remain independent. Exact wire field dictionary, stage vocabulary, and need lifecycle remain OPEN.

### 5.5 Follow-ups, incoming items, requests, and visits

| Method | Route | Purpose | Proposed query filters |
|---|---|---|---|
| GET | `/api/v1/follow-ups` | List FollowUp work items | `status`, `due_from`, `due_to`, `person_id`, `property_id`, `offer_id`, `cursor`, `limit` |
| GET | `/api/v1/follow-ups/{follow_up_id}` | Retrieve one FollowUp and its current status | Free-text associations remain text unless an explicit canonical link exists |
| GET | `/api/v1/follow-ups/{follow_up_id}/history` | Read FollowUp status/due-date history | History is not overwritten by current state |
| GET | `/api/v1/incoming-work-items` | List preserved incoming review items | Underlying records remain even if a UI section is hidden |
| GET | `/api/v1/viewing-requests` | List customer-submitted viewing requests | A request starts as awaiting coordination, not confirmed |
| GET | `/api/v1/viewing-requests/{request_id}` | Retrieve one request | Notification delivery/dismissal does not complete it |
| GET | `/api/v1/visits` | List scheduled/conducted visits | Visit confirmation is separate from request intake |
| GET | `/api/v1/visits/{visit_id}` | Retrieve one visit | Exact lifecycle and participant model remain OPEN |

A reminder notification is never a completion event. A ViewingRequest is never implicitly a confirmed Visit. A free-text related-person/property label in a quick FollowUp is not a canonical relationship ID.

### 5.6 Explicitly deferred read surfaces

The following are intentionally not exposed in this first Owner read contract:
- Matching results/candidates: full hard-filter, preference, unknown, and explanation semantics need separate approval. No numeric score or fixed rent/deposit conversion.
- Media bytes or public/permanent media URLs: protected storage and access grants are not designed yet.
- Raw immutable AuditEvent query API: event format, redaction, retention, and Owner reporting permissions need a separate design.
- Customer share projections, link redemption, and customer portal: separate customer authorization contract required.
- AdDraft and approval state: approval is a sensitive action and is outside this read-only contract.
- Security settings, sessions, MFA, trusted devices, recovery codes, and secrets.

## 6. Collection filtering and pagination

Proposed common collection behavior:
- Default ordering: stable deterministic order by `updated_at` then stable ID, unless a resource-specific order is approved.
- Cursor pagination only; do not rely on offset pagination for changing business records.
- Default page size and maximum page size must be bounded by the server. Candidate values (e.g. default 25, max 100) are implementation proposals and need load/security validation before approval.
- Unknown filters are rejected with a validation error; the server must not silently ignore misspelled filters.
- Repeated filters and multi-value syntax must be explicitly documented per endpoint.
- Search must not disclose whether unauthorized records exist.
- Filtering by status must not merge independent lifecycle dimensions.

No query parameter may broaden a user's authority. Authorization is applied before returning rows and before computing counts/page metadata.

## 7. Error model

Proposed error response:

```json
{
  "error": {
    "code": "validation_error",
    "message": "The request could not be processed.",
    "field_errors": [],
    "request_id": "req_example"
  }
}
```

Candidate HTTP semantics:

| HTTP status | Meaning |
|---|---|
| 400 | Malformed query/path parameter |
| 401 | Missing, invalid, or expired authentication |
| 403 | Authenticated principal lacks permission |
| 404 | Resource absent or intentionally concealed to avoid object enumeration |
| 422 | Valid JSON/query syntax but invalid field/filter value |
| 429 | Rate limit exceeded |
| 500 | Unexpected server failure; response must not expose stack traces or secrets |
| 503 | Temporarily unavailable dependency/service |

The exact error code catalogue, field error format, localization policy, and 403-versus-404 concealment policy require security review. Error messages must not disclose sensitive record existence to an unauthorized principal.

## 8. Security requirements for every endpoint

1. Require an authenticated Owner principal; fail closed if identity/session status is missing or uncertain.
2. Enforce server-side authorization on every route and every referenced object. Never trust hidden UI controls, IDs, query filters, or client-supplied role labels.
3. Do not create Staff or customer principals in this first Owner API.
4. Do not put credentials, access tokens, share tokens, or secrets in URLs.
5. Apply bounded pagination, query complexity limits, timeouts, rate limits, and response-size limits.
6. Avoid returning internal database IDs, secrets, private configuration, stack traces, or unnecessary personal data.
7. Use explicit response DTO allowlists; do not serialize ORM models wholesale or permit mass assignment.
8. Record security-relevant access/denial evidence under the approved audit/logging design, without logging full sensitive response bodies or tokens.
9. A customer share must never be treated as an Owner session. Customer access belongs to a separately authorized projection.
10. AI context retrieval must use the same authorization boundary and a narrow allowlist; no direct SQL or unrestricted record endpoint for the model.

## 9. Flutter integration expectations (future, not implementation)

When separately authorized:
- Keep API DTOs separate from UI form/view models and from local database entities.
- Convert UTC timestamps to Jalali only at the presentation boundary.
- Keep Toman numeric values separate from formatted Persian text.
- Preserve explicit unknown/provenance states through parsing, local cache, and display.
- Never map Flutter demo-local integer IDs to server IDs by assumption.
- Keep read-only API repository methods separate from future command/write methods.
- Do not persist real data locally until encrypted storage and key management are approved and implemented.
- Do not add a background sync loop or write queue under this read-only contract.
- Treat 401, 403, 404, 429, and network failures distinctly; do not silently substitute empty lists for authorization or server failures.

## 10. Legacy v0.8 compatibility boundary

The legacy FastAPI v0.8 routes are unversioned and include create/update/delete endpoints, a flat Client model, scalar owner fields, numeric matching scores, a default rent/deposit conversion multiplier, SQLite defaults, and import-time `create_all`. They are not safe to expose as this API.

Do not implement `/api/v1` as aliases over v0.8 endpoints without a reviewed service/domain layer. In particular:
- `Client.id` is not `Person.id`.
- `owner_name` / `owner_phone` are not ownership relationships.
- A single Client criteria object is not multiple CustomerNeed records.
- Legacy zero defaults are not valid unknown semantics.
- Legacy matching output is not approved matching output.
- Existing mutation routes and AdDraft approval are not part of this read-only interface.

## 11. Decisions still required before implementation

This proposal intentionally does not decide:
1. Stable ID format and public/external ID policy.
2. Final canonical wire enum values and category-specific Property field dictionaries.
3. Property and Offer status enumerations and transition rules.
4. Customer stage, CustomerNeed lifecycle, and final customer-profile field dictionary (without reopening the frozen field scope).
5. Numeric precision/range for area and money, and final Toman storage representation.
6. Exact location hierarchy and IDs.
7. Final role catalogue and role-specific required fields.
8. Ownership/representation evidence and effective-date rules.
9. FollowUp, ViewingRequest, Visit, and IncomingWorkItem complete lifecycle.
10. Activity taxonomy and which events are Owner-visible versus audit-only.
11. Cursor format, default/max page size, sorting, filter syntax, and error catalogue.
12. Authentication/session mechanism and the complete endpoint authorization matrix.
13. Audit event format, redaction, retention, and reporting permissions.
14. Customer-share projection and field-level permissions (separate contract).
15. Offline cache policy, encrypted local storage, sync, and conflict protocol (separate contract).
16. Media storage and secure delivery (separate contract).

If a response field depends on an unresolved item, it must remain marked OPEN and must not be silently invented in implementation.

## 12. Acceptance criteria for this read-only contract

Before implementation approval, reviewers should be able to verify:
- Every route is GET-only and has no mutation or external side effect.
- Every route requires Owner authentication and server-side authorization.
- All entities and relationships preserve the canonical domain boundaries.
- Unknown values cannot become zero/false or verified by serialization.
- Person identity is stable across roles; shared phones do not merge people.
- Property and Offer remain separate; lifecycle states remain independent.
- Ownership, representation, and property contacts are separate.
- Multiple CustomerNeeds remain independently addressable.
- Pagination is bounded and deterministic; filters cannot bypass authorization.
- Errors do not leak unauthorized resource existence or sensitive internals.
- No customer-facing route can retrieve unshared Owner information.
- Matching, media, audit, AI write tools, and all mutation routes remain out of scope until separately approved.

## 13. Actions not performed

- No FastAPI or Flutter source code changed.
- No OpenAPI file or generated client was created.
- No API endpoint was called and no server was started.
- No database was opened, modified, copied over, or migrated.
- No ORM model, SQL schema, migration, authentication configuration, secret, cloud service, or production setting was changed.
- No real data was used.
- No APK/IPA, release, deployment, or PR merge was performed.

## 14. Source documents and authority

This proposal derives from:
- `docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md`
- `docs/FLUTTER_BACKEND_FIELD_MAPPING_DRAFT_2026-12-20.md`
- `docs/SECURITY_ARCHITECTURE_AND_THREAT_MODEL.md`
- `docs/PROJECT_MASTER_HANDOFF.md`
- Current Flutter prototype source and `docs/SOURCE_READINESS.md`

Where this proposal says PROPOSED or OPEN, it does not override an explicit Owner decision in the governing documents. The canonical domain and security drafts themselves still contain decisions requiring Owner review; this proposal does not claim that those drafts are fully approved.
