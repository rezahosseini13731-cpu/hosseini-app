# HOSSEINI Flutter ↔ FastAPI Field Mapping & Integration Gap Matrix

**Date:** 2026-12-20  
**Status:** Read-only audit artifact; proposed mappings are not approved implementation or database schema.  
**Repository baseline:** `work/offer-archive-followup-20261220` at `b75b5897bb352324201e03fb7a31863ae9208a4b`  
**Flutter source inspected:** `lib/app/screens/record_flows.dart`, `customer_flows.dart`, `follow_up_flows.dart`, `person_profile_screen.dart`, relevant tests and project docs.  
**Backend source inspected:** user-provided `hosseini_ai_v01.zip`, especially `app/models.py`, `app/schemas.py`, `app/main.py`, `app/matching.py`, and migration scripts.  
**Data handling:** No business rows were read. No server was started. No migration or database write was performed.

---

## 1. Purpose and interpretation rules

This document maps the current Flutter prototype's domain fields and workflows to the FastAPI/SQLAlchemy backend found in the ZIP.

Three labels are used:

- **Existing** — a field or operation exists in the inspected source.
- **Gap** — Flutter has a concept with no durable/backend equivalent, or the backend has no corresponding API.
- **Proposed mapping** — a conceptual target for a future API contract. It is not a final table design, migration, or authorization decision.

The Flutter prototype is process-memory-only. Its IDs and in-memory records are not production identifiers or durable records. The FastAPI ZIP is also an early SQLite backend. Neither side is ready to exchange real business data.

Do not infer that similarly named fields are semantically equivalent. In particular:
- a blank/unknown value is not numeric zero;
- a property is not an offer;
- a person is not synonymous with a client;
- ownership is not representation;
- a UI status label is not automatically a valid backend state;
- a formatted price string is not a safe numeric API value.

## 2. Executive findings

| Domain | Flutter prototype | ZIP Backend | Mapping result |
|---|---|---|---|
| Physical property | Richer category-specific details and review/visit metadata | Basic Property model | Partial; expand and normalize |
| Offers | Independent per-property sale/rent offers; archive metadata | Independent Offer model; basic numeric price fields | Good conceptual base, incomplete lifecycle/price contract |
| People | Shared Person with multiple roles | Separate Client; owner name/phone embedded in Property | Fundamental identity mismatch |
| Ownership | Multiple Person IDs with integer shares | No ownership entity or endpoint | Missing |
| Customer requirements | Multiple needs per Person, profile stage/priority | One Client row with a single set of criteria | Structural mismatch |
| Activities / audit | In-memory timelines for property, offer, person, customer | No durable business audit service | Missing |
| Follow-ups | Tasks, due changes, notes, linked Person/Property/Offer | No corresponding model or endpoint | Missing |
| Media | Device-local image/video paths and cover selection | No media/object storage API | Missing |
| Ad drafts | Backend generation and approval status | AdDraft model and endpoints | Partial; approval security and UI contract missing |
| Matching | Prototype tests; approved product rule requires eligibility filters and optional preference ordering | Numeric score and fixed rent conversion | Must be redesigned |
| Security / sync | UI prototype only | No authentication/authorization/sync implementation in inspected routes | Blocking gap |

## 3. Physical Property mapping

### 3.1 Core fields

| Flutter field | Backend field | Mapping / action |
|---|---|---|
| `PropertyRecord.id` | `Property.id` | Existing conceptual match. Production IDs must be server-issued and stable. |
| `PropertyRecord.title` | `Property.title` | Existing field, but Flutter documentation says display title can be derived from property type and transaction context. Decide whether title is a stored user label, derived display value, or both. |
| `PropertyRecord.type` | `Property.property_type` | Existing, but validate against the seven approved property categories; backend default `office` is not the Persian category catalogue. |
| `PropertyRecord.neighborhood` | `Property.neighborhood` | Existing string match. Must use controlled Tehran neighborhood catalogue/IDs in the target contract; free-text matching is not authoritative. |
| `PropertyRecord.size` | `Property.area_sqm` | Partial. Flutter currently stores formatted text; API should use a validated numeric value and explicit unit. |
| `PropertyRecord.status` | `Property.status` | Partial. Both have status concepts, but the Flutter lifecycle contains Persian states including paused/archived/sold/rented distinctions. Define a canonical enum and transition rules before mapping. |
| `PropertyRecord.notes` | `Property.features` / `address_note` | Not equivalent. Keep internal notes separate from public features and address guidance. |
| `PropertyRecord.verificationStatus` | None | Gap. Add an explicit verification state and provenance, not a generic property status. |
| `PropertyRecord.lastReviewedAt` | None | Gap. Add review event/metadata; server timestamp should be authoritative. |
| `PropertyRecord.lastVisitedAt` | None | Gap. Prefer a visit event/history rather than only overwriting one timestamp. |
| `PropertyRecord.createdAt` | `Property.created_at` | Partial. Backend timestamp is naive UTC via `datetime.utcnow`; target API should return timezone-aware UTC timestamps. |
| `PropertyRecord.updatedAt` | None | Gap. Needed for versioning, conflict detection and sync. |

### 3.2 Category-specific PropertyDetails

Flutter's `PropertyDetails` currently includes:

- building age, floor, unit count, bedrooms;
- parking, elevator, storage;
- ceiling height and usable ceiling height;
- land area, building area, frontage, doorway width;
- land length, land width, floor count, yard area;
- usage, goodwill, rental income;
- participation intent;
- guard person ID and guard role;
- viewing schedule and viewing notes.

Backend fields currently include:

- `floor`, `bedrooms`, `parking_count`;
- `deed_type`, `administrative_use`, `building_quality`;
- `elevator`, `storage`, `security`;
- `features`, `area_sqm`, `neighborhood`, `address_note`.

**Direct matches / partial matches**
- Flutter floor ↔ Backend floor: match after type normalization.
- Flutter bedrooms ↔ Backend bedrooms: match.
- Flutter parking ↔ Backend parking_count: partial; Flutter value is text while backend is integer.
- Flutter elevator/storage ↔ Backend integer flags: partial; define boolean semantics and unknown state.
- Flutter usage ↔ Backend administrative_use: not a direct match. Administrative-use eligibility must not be inferred from a generic usage string.
- Flutter buildingAge, unitCount, land/building areas, frontage, doorway width, ceiling heights, land dimensions, floorCount, yardArea, goodwill, rentalIncome, participationIntent, viewingSchedule and viewingNotes: no dedicated backend fields in the inspected model.

**Required design direction**
Use typed, category-aware property attributes rather than putting all data into `features` or `notes`. Decide which attributes are common, which are category-specific, and how unknown/not-applicable values are represented. Preserve the approved seven-category catalogue:
1. اداری
2. مسکونی
3. تجاری
4. مستغلات
5. ویلایی
6. زمین
7. کلنگی

Participation intent must remain separate from property classification and ownership. A redevelopment/old property does not imply willingness to participate.

## 4. Offer mapping

Flutter `OfferRecord`:
- `id`
- `propertyId`
- `deal`
- `price` (formatted string)
- `status`
- `statusBeforeArchive`
- `archivedAt`
- `archiveFollowUpDate`

Backend `Offer`:
- `id`
- `property_id`
- `transaction_type` (`sale` / `rent`)
- `sale_price_toman`
- `deposit_toman`
- `rent_toman`
- `status`
- `created_at`

| Flutter field | Backend field | Mapping / action |
|---|---|---|
| `id` | `id` | Existing conceptual match |
| `propertyId` | `property_id` | Existing relationship |
| `deal` | `transaction_type` | Map approved Persian UI labels to stable API enum values; do not send translated labels as canonical codes. |
| `price` | Three numeric amount fields | Not directly mappable. Parse UI inputs into typed Toman amounts; never parse display strings as the API contract. |
| `status` | `status` | Same broad concept, different labels/lifecycle. Define canonical states and legal transitions. |
| `statusBeforeArchive` | None | Gap; required to restore the prior valid state safely. |
| `archivedAt` | None | Gap; server-generated timestamp required. |
| `archiveFollowUpDate` | None | Gap; date-only value with explicit Tehran business-date semantics. |

### 4.1 Price contract gaps

Backend has distinct sale price, deposit and monthly rent in Toman, which is a useful starting point. However:
- Flutter's current OfferRecord stores a formatted `price` string.
- The UI includes separate sale total price and price-per-square-metre entry points in the implementation scope; the current backend has no dedicated price-per-square-metre field.
- Backend accepts zero defaults and performs some validation later. The future contract must distinguish omitted/unknown from a genuine zero and enforce transaction-specific required values.
- Toman must be the canonical currency. Any UI formatting is presentation only.
- No fixed rent-to-deposit conversion ratio is approved. The current backend setting/default multiplier of 30 must not be carried into the target Matching contract.

### 4.2 Offer lifecycle

Flutter has independent sale/rent offers for one physical property, archive/restore, previous-state preservation, archive follow-up date, undo prototype and offer activity timeline. Backend supports independent offers and basic status updates, but not the full lifecycle.

The target API needs explicit operations for:
- create/update Offer independently from Property;
- archive Offer and preserve prior state;
- set/cancel archive follow-up date;
- reactivate Offer with valid prior state;
- return Offer activity/history;
- prevent invalid transitions and stale writes.

Do not implement undo as destructive rollback of server history. If retained, it must create a compensating event and preserve the original event.

## 5. Person, Owner and Client identity mapping

This is the most important structural mismatch.

### Flutter PersonRecord
- `id`, `name`, `phone`
- `roles` (multiple roles on one Person)
- `areas`, `notes`, `relationshipLabel`
- `telegramHandle`, `instagramHandle`, `photoPath`

Additional person-linked data:
- phone history;
- communications;
- activity timeline;
- internal notes;
- guard/property assignments.

### Backend current identity
- `Client` is a separate table with name/phone and customer criteria.
- `Property` contains `owner_name` and `owner_phone`.
- There is no canonical Person table or person-role relation in the inspected models.

| Flutter concept | Backend current equivalent | Required direction |
|---|---|---|
| Person identity | None | Introduce one canonical Person identity model. |
| Person roles | `Client.client_type` only partially | Model roles as explicit relations/role assignments; one person may hold multiple roles. |
| Primary phone | `Client.phone` / `Property.owner_phone` | Store contact methods against Person; define primary phone and shared-phone behavior. |
| Phone history | None | Durable phone-change events; never use phone alone as identity key. |
| Relationship label | None | Keep relationship/representation role distinct from ownership. |
| Telegram / Instagram | None | Optional contact channels with validation and privacy rules. |
| Person photo | None | Protected media reference, not a local device path. |
| Internal notes | `Client.notes` only | Person-scoped private notes with access controls and audit. |
| Communications/activity | None | Append-only activity/communication events. |
| Guard assignment | None | Explicit Person↔Property relationship with role, start/end timestamps and history. |

**Do not migrate Client rows into Person automatically without a reviewed identity-resolution plan.** Shared phone numbers, duplicate names and family/business contacts make phone-only merging unsafe. Existing Client and owner records may refer to the same person, different people, or an incomplete identity; the source does not prove which.

## 6. Ownership mapping

Flutter has `OwnershipShare(personId, percent)` and validates:
- registered Person must have owner role;
- one Person cannot be listed twice for the same property;
- each share is an integer from 1 to 100;
- total cannot exceed 100%;
- total below 100% remains explicitly incomplete;
- shares are not auto-normalized.

Backend has no ownership model or API. `owner_name` and `owner_phone` on Property cannot represent multiple owners, share percentages or ownership history.

**Proposed conceptual relation:** Property ↔ Person through an Ownership record containing integer share percentage, validity/history metadata and actor/audit context.

Do not conflate:
- ownership;
- legal representation/agency;
- property contact;
- guard/caretaker assignment;
- customer role.

Ownership changes need history. The current Flutter prototype's in-memory ownership map is not durable evidence.

## 7. Customer profile and multiple needs

Flutter customer data is linked to a shared Person:
- `CustomerProfile.personId`
- `stage`, `priority`
- multiple `CustomerNeed` records
- profile-level budget, min/max area, preferred locations, occupation
- customer activity timeline.

Each `CustomerNeed` includes:
- `id`
- `deal` (sale/rent)
- `propertyType`
- `areas`
- `budget`
- `minSize`, `maxSize`

Backend currently stores one `Client` record with:
- `name`, `phone`, `client_type`, `status`;
- `budget_min_toman`, `budget_max_toman`;
- `max_deposit_toman`, `max_monthly_rent_toman`, `total_budget_as_full_deposit_toman`;
- `preferred_area`, `min_area_sqm`, `max_area_sqm`;
- `required_deed_type`, `required_administrative_use`, `required_parking`, `required_elevator`, `preferred_building_quality`;
- `notes`, `created_at`.

| Flutter concept | Backend field | Mapping / action |
|---|---|---|
| Person link | No Person FK | Add stable `person_id` after identity migration plan. |
| stage | `Client.status` partially | Different semantics; define customer lifecycle independently from identity and account state. |
| priority | None | Gap |
| multiple needs | One Client criteria set | Structural gap; one Customer can own multiple independent Need records. |
| need deal | `client_type` partially | Not equivalent; transaction intent belongs to each Need, not a global person type. |
| property type | None | Gap |
| areas | `preferred_area` | Partial; controlled area IDs/catalogue required. |
| budget | Multiple numeric Client fields | Partial; split by sale vs rent and by need; define hard limits vs preferences and unknown values. |
| min/max size | `min_area_sqm` / `max_area_sqm` | Existing concept; move to per-Need if needs can differ. |
| occupation | None | Gap; decide whether it is necessary and whether it is personal profile data. |
| customer activity | None | Gap; durable timeline needed. |

Current backend Matching only selects Clients with status `new`. Flutter has a richer stage/priority workflow. The final Matching population must be a deliberate rule, not an accidental query condition.

## 8. Follow-ups, activities and audit

Flutter `FollowUpTask` includes:
- title, type, status, description;
- dueAt, createdAt;
- optional personId, propertyId, offerId;
- visitConfirmed;
- due-date change history;
- notes and activity.

Flutter `IncomingWorkItem` includes:
- type, title, status, detail, source, receivedAt;
- optional Person/Property/Offer references;
- requestedVisitAt, remindAt, convertedTaskId;
- activity.

Backend has no corresponding tables or endpoints in the inspected source.

**Proposed direction**
- Durable FollowUp entity with validated optional foreign keys and consistent Person/Property/Offer relationship checks.
- Append-only FollowUp activity and due-date-change records.
- Separate incoming-work intake if that workflow is retained.
- Server-generated timestamps and actor attribution.
- Idempotency and expected-version checks for create/update/convert operations.

Flutter's current property/offer/person/customer timelines are process-memory-only prototype records. They are not a compliant immutable audit log. Business audit must be server-side, append-only or tamper-evident, and separate from ordinary editable notes.

## 9. Media mapping

Flutter currently has:
- `PropertyMediaRecord(id, propertyId, path, addedAt)`;
- `PropertyVideoRecord(id, propertyId, path, addedAt)`;
- cover media selection.

Backend has no media model, upload endpoint or protected object storage contract.

A local filesystem path from Flutter must never be sent as a durable server reference. The target needs:
- authenticated upload initiation/completion;
- protected object storage and non-public access;
- server-owned media IDs and metadata;
- cover selection as a Property↔Media relation;
- authorization checks on every download/share;
- retention, deletion and backup rules;
- metadata minimization (especially location/EXIF).

## 10. Ad drafts and approval

Backend has `AdDraft` with property_id, offer_id, title, body, status, created_at and routes:
- `POST /offers/{offer_id}/draft-ad`
- `GET /ad-drafts`
- `POST /ad-drafts/{draft_id}/approve`

The draft is generated from a specific Offer, which correctly preserves the property/offer distinction. However:
- approval route has no authentication or Owner authorization in the inspected implementation;
- no rejection/revision workflow is visible;
- no approval actor/time is persisted;
- no immutable approval event is visible;
- Flutter needs an explicit draft review/approval UI/API contract;
- generation should not imply publication or external posting.

Treat current approve operation as unsafe for production until server-side Owner authorization, audit and state transitions are implemented.

## 11. Matching and search contract

Backend `/matching/offer/{offer_id}` and `/matching/property/{property_id}` call `match_offer_to_client`, return a numeric score and sort descending. Current code also:
- restricts candidate clients to status `new`;
- uses a default rent-to-deposit multiplier of 30;
- assigns weighted points to budget/location/area/features;
- uses zero/default values in some unknown cases.

This conflicts with the approved HOSSEINI matching rules. The target contract must:
1. apply only explicit required filters to determine eligibility;
2. return all eligible results (with pagination if needed);
3. use optional preferences only for transparent ordering/explanation;
4. preserve unknown as unknown, never silently as zero;
5. avoid numeric match scores until separately validated and approved;
6. keep property and offer distinct;
7. return reason codes/explanations without leaking unauthorized data;
8. use a deterministic structured search contract before optional semantic retrieval.

Suggested conceptual read-only operation (not an approved route signature):

`search_properties(criteria, scope, page, page_size)`

The criteria object should explicitly separate required filters from optional preferences. Backend must validate allowed fields and enforce authorization; the AI model must not receive direct database access or unrestricted SQL.

## 12. Current FastAPI routes and Flutter coverage

| Backend route | Current purpose | Flutter mapping |
|---|---|---|
| `GET /health` | Health check | Infrastructure only |
| `POST/GET /properties` | Create/list properties | Partial UI concepts; schema lacks many details |
| `GET/PUT/DELETE /properties/{id}` | Read/update/delete property | Read/update partial; delete conflicts with archive-first workflow |
| `POST/GET /offers` | Create/list Offers | Partial; numeric fields need typed Flutter model |
| `GET/PUT/DELETE /offers/{id}` | Read/update/delete Offer | Read/update partial; archive lifecycle incomplete |
| `POST/GET /clients` | Create/list Client | Not a direct match to shared Person + Customer profile |
| `GET/PUT/DELETE /clients/{id}` | Read/update/delete Client | Identity mismatch; hard delete conflicts with retention/archive expectations |
| `GET/PUT /settings/rent-conversion` | Fixed multiplier setting | Do not connect to approved Matching without new decision |
| `GET /matching/offer/{id}` | Numeric-score matching | Must be redesigned |
| `GET /matching/property/{id}` | Numeric-score matching | Must be redesigned |
| `POST /offers/{id}/draft-ad` | Generate draft | Potentially reusable after security and data-contract work |
| `GET /ad-drafts` | List drafts | Missing access scope/pagination and workflow controls |
| `POST /ad-drafts/{id}/approve` | Approve draft | Must be Owner-authorized and audited |

The list above is based on route decorators and handlers in the ZIP. It is not a runtime test or a complete API security certification.

## 13. Cross-cutting API contract requirements

Before connecting Flutter to real data, the API contract must define:

- stable server-issued IDs and canonical enum codes;
- explicit request/response DTOs, with no ORM model leakage;
- timezone-aware UTC timestamps; date-only fields where appropriate;
- Toman integer amounts and explicit units;
- nullable/unknown semantics (no default-zero ambiguity);
- pagination, filtering and deterministic ordering;
- server-side validation and state-transition rules;
- authentication, Owner authorization and future role boundary;
- record-level and field-level authorization for customer shares;
- immutable audit events with actor, timestamp, entity, action, version and approval context;
- optimistic concurrency / expected version;
- idempotency keys for retry-safe mutations;
- conflict records and explicit resolution; no silent last-write-wins;
- safe archive/restore/delete lifecycle and retention;
- consistent error format and validation error codes;
- API versioning and backwards-compatibility policy.

## 14. Decisions still required — do not invent them in code

1. Final canonical property attribute schema and category-specific field catalogue.
2. Canonical property, offer, person, customer-stage and follow-up status enums.
3. Whether a Person can have multiple primary/secondary contact channels and how shared phones are represented.
4. Identity reconciliation plan for existing Client rows and embedded property owner strings.
5. Ownership history semantics and legal representation model.
6. Customer Need budget structure and distinction between hard limits and soft preferences.
7. Whether incoming-work intake remains a separate domain.
8. Media provider, encryption, upload limits and retention policy.
9. API authentication/session design and device trust/revocation.
10. Sync conflict policy and versioning granularity.
11. PostgreSQL target and controlled migration/backup/restore plan.
12. Customer share projection and exact field allowlist.

## 15. Recommended implementation sequence

This is an ordering recommendation only; no implementation is authorized by this document.

**Gate 0 — Domain contract approval**
- approve canonical entities, relationships, enums and unknown semantics;
- resolve Person/Client/embedded-owner identity strategy;
- approve numeric Toman DTOs and Offer lifecycle.

**Gate 1 — Backend security and persistence design**
- define authentication and Owner authorization;
- define audit, versions, idempotency and conflict records;
- define PostgreSQL schema and migration/rollback plan;
- remove unsafe implicit schema creation from production startup design.

**Gate 2 — Read-only API contract**
- property/offer/person/customer read DTOs;
- filtered property search with pagination;
- server-side permission tests and negative authorization tests;
- no AI write tools at this stage.

**Gate 3 — Flutter repository/data layer**
- typed DTOs and explicit mapping layer;
- server IDs and version fields;
- encrypted local persistence design;
- offline cache and controlled sync only after security gates.

**Gate 4 — Controlled writes**
- create/update/archive workflows;
- audit and idempotency tests;
- explicit conflict UI and Owner resolution.

**Gate 5 — Matching and AI**
- deterministic Persian/Toman parser;
- required-filter eligibility and optional-preference explanations;
- narrow read-only typed tools;
- adversarial/prompt-injection tests;
- Owner approval for sensitive actions.

## 16. Safety and scope confirmation

This audit artifact does not authorize:
- modifying FastAPI source code;
- changing `hosseini_ai.db` or any backup;
- running `migrate_offers.py`, `migrate_admin_use.py` or `upgrade_db.py`;
- changing the approved database or converting it;
- adding real data or secrets to GitHub;
- creating an APK/IPA, release or deployment;
- merging this documentation branch into `main`.

The ZIP contains a virtual environment and SQLite database files. Do not upload the ZIP, `.venv`, database files or backups to the GitHub repository.

**Audit conclusion:** Flutter and FastAPI share useful early concepts for Property and Offer, but they do not yet share a compatible domain contract. The largest blockers are canonical Person identity, multi-owner relations, multiple customer needs, typed financial fields, lifecycle/history, durable follow-ups/media, Matching semantics, and server-side security/sync. Build the contract first; do not connect the current prototypes directly.
