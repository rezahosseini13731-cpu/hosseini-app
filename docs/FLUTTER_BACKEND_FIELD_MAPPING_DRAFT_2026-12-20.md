# HOSSEINI REAL ESTATE — Flutter ↔ FastAPI Field Mapping

**Document status:** READ-ONLY technical comparison / draft mapping.  
**Prepared:** 2026-12-20  
**Target branch:** `work/foundation-hardening`  
**Scope:** Compare the current Flutter UI prototype with the available FastAPI v0.8.0 source snapshot. This is not an approved API contract, database schema, migration plan, or implementation authorization.

> Important: the Flutter app does not currently call or persist to this FastAPI backend. The Flutter records are in-memory demo models. The backend archive is a legacy source snapshot, not a verified deployed service or an approved production contract.

## 1. Evidence and version boundaries

### Flutter source inspected

Repository: `rezahosseini13731-cpu/hosseini-app`, branch `work/foundation-hardening`.

| Source | Git blob SHA | Evidence used |
|---|---|---|
| `README.md` | `8b8802d11b1dcf8890e080c580eced2e828ea549` | Explicitly states that no backend is connected and UI data is in-memory |
| `lib/app/screens/record_flows.dart` | `040936e04f34b782d740ce2dea6e8f77d7c8aa3b` | Property, Offer, Person, ownership, media and activity prototype records |
| `lib/app/screens/customer_flows.dart` | `ec941d624931c5804d9471551217074165b85847` | CustomerProfile, CustomerNeed and CustomerActivity |
| `lib/app/screens/follow_up_flows.dart` | `b7cfda46fc71fb928e5fcdf334db0f2cba589528` | FollowUpTask and IncomingWorkItem |
| `docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md` | `18d70319e5d8ee4683cc1b1b9af72749f6967537` | Current conceptual domain boundaries and approved invariants |

### FastAPI source inspected

- Archive: `HOSSEINI_REAL_ESTATE_Offer_Migration_v0.8.zip`
- API version stated in its README: `0.8.0`
- Archive SHA-256: `881c4b19705eb64e6a48f66ca4a6aa634dd1f0a109435c7d0928110f8588ac5f`
- Read-only inspection covered `app/main.py`, `app/models.py`, `app/schemas.py`, `app/database.py`, `app/matching.py`, and `README_OFFERS_MIGRATION_FA.txt`.
- The archive intentionally does not contain `hosseini_ai.db`. No database was opened, migrated, or modified. No server was started and no endpoint was called.

The standalone `main.py` file previously stored in the Library is an older API snapshot; it is not used as the v0.8.0 field baseline in this comparison.

## 2. Executive result

This is **not** a simple rename-and-connect task. There are four material model differences:

1. Flutter has one canonical `PersonRecord` with multiple roles; FastAPI v0.8 has a separate `Client` table and only scalar `owner_name` / `owner_phone` fields on Property. It has no canonical Person model.
2. Flutter separates `PropertyRecord` from multiple `OfferRecord` instances; FastAPI v0.8 also has Property + Offer, so this is the closest aligned area. Field types and status semantics still differ.
3. Flutter supports multiple `CustomerNeed` records for one person; FastAPI v0.8 stores one flat set of criteria on each Client. This is a structural mismatch, not a field-name mismatch.
4. Flutter has owner shares, guard assignments, media, person/property/offer/customer timelines, follow-ups and incoming work items; these are prototype-only and have no corresponding durable FastAPI resources in v0.8.

**Conclusion:** v0.8 can inform a compatibility inventory, but it must not be treated as the target API contract. Do not connect the app directly to it or copy its schema into production.

## 3. Mapping legend

- **DIRECT (conditional):** A plausible field correspondence exists, but validation and enum/serialization rules still need approval.
- **TRANSFORM:** Requires explicit conversion or a defined adapter.
- **NO BACKEND FIELD:** No equivalent field/resource exists in v0.8.
- **STRUCTURAL GAP:** A scalar or flat model cannot safely represent the Flutter/domain relationship.
- **DO NOT MAP:** Similar-looking values represent different business concepts.
- **OPEN:** Meaning, units, lifecycle or validation is not sufficiently specified.

## 4. Property mapping

Flutter source: `PropertyRecord` and `PropertyDetails` in `record_flows.dart`.  
Backend source: `Property`, `PropertyCreate/Update/Out` in v0.8.

| Flutter field | FastAPI v0.8 field | Result | Notes |
|---|---|---|---|
| `id` (int, demo-local) | `id` (integer PK) | TRANSFORM | Do not assume demo IDs are stable server IDs. Canonical ID strategy remains open. |
| `title` | `title` (required string) | DIRECT (conditional) | UI title is a display label; canonical domain says it must not replace the stable property identifier. Backend requires it on create. |
| `type` | `property_type` | TRANSFORM / OPEN | UI uses seven Persian categories: اداری، تجاری، مسکونی، کلنگی، مستغلات، ویلایی، زمین. Backend defaults to `office`; v0.8 does not enforce the approved seven-value taxonomy. |
| `neighborhood` | `neighborhood` | DIRECT (conditional) | Backend stores free text; canonical location hierarchy and identifiers remain open. |
| `size` (String) | `area_sqm` (Float, > 0 on create) | TRANSFORM | Must parse a typed numeric area and preserve unit/precision. UI string is not a safe API number. |
| `status` | `status` (string, default `active`) | TRANSFORM / OPEN | UI lifecycle labels and archive behavior are not the same contract as the backend string. Define an explicit enum and transition map first. |
| `notes` | — | NO BACKEND FIELD | Do not silently stuff notes into `features` or `address_note`; those are not guaranteed to have the same meaning. |
| `verificationStatus` | — | NO BACKEND FIELD | Four UI states: تأییدشده، اظهار مالک، تأییدنشده، نیازمند به‌روزرسانی. Must remain separate from property status. |
| `lastReviewedAt` | — | NO BACKEND FIELD | Review event/time is absent. |
| `lastVisitedAt` | — | NO BACKEND FIELD | Physical visit fact is absent. |
| `createdAt` | `created_at` | TRANSFORM | Backend uses naive `datetime.utcnow`; API contract should define UTC serialization explicitly. |
| `updatedAt` | — | NO BACKEND FIELD | No backend update timestamp in v0.8. |

### PropertyDetails

| Flutter detail | Closest v0.8 field | Result | Required caution |
|---|---|---|---|
| `floor` | `floor` | DIRECT (conditional) | Both strings; define allowed format. |
| `bedrooms` (String) | `bedrooms` (Integer) | TRANSFORM | Parse/validate; unknown must not become zero. |
| `parking` (String) | `parking_count` (Integer) | TRANSFORM / OPEN | UI value may express count or a state; confirm exact semantics before mapping. |
| `elevator` (String) | `elevator` (Integer) | TRANSFORM | UI has unknown/three-state semantics; backend default 0 conflates unknown with no. |
| `storage` (String) | `storage` (Integer) | TRANSFORM | Same unknown-versus-false issue. |
| `buildingAge` | — | NO BACKEND FIELD | No direct equivalent. |
| `unitCount` | — | NO BACKEND FIELD | No direct equivalent. |
| `ceilingHeight`, `usableCeilingHeight` | — | NO BACKEND FIELD | No direct equivalent. |
| `landArea`, `buildingArea` | `area_sqm` only superficially | DO NOT MAP | One generic area cannot represent distinct land/building/usable areas. |
| `frontage`, `doorwayWidth`, `landLength`, `landWidth`, `floorCount`, `yardArea` | — | NO BACKEND FIELD | Category-specific typed attributes are missing. |
| `usage` | `administrative_use` (Integer) | DO NOT MAP without definition | Generic usage and administrative-use flag are not necessarily equivalent. |
| `goodwill` | — | NO BACKEND FIELD | No direct equivalent. |
| `rentalIncome` | Offer rent fields superficially | DO NOT MAP | Property income is not the same as the asking rent on a particular Offer. |
| `participationIntent` | — | DO NOT MAP | مشارکت در ساخت is a separate project/agreement concept, not a Property flag, Offer, or ownership share. |
| `guardPersonId`, `guardRole` | `owner_name` / `owner_phone` superficially | DO NOT MAP | Guard/caretaker is a separate Person–Property relationship; never store as owner. |
| `viewingSchedule`, `viewingNotes` | — | NO BACKEND FIELD | Viewing conditions/workflow are absent. |

Backend-only Property fields with no clear current Flutter equivalent include `address_note`, `deed_type`, `features`, `owner_name`, `owner_phone`, `administrative_use`, `building_quality`, and `security`. Each needs a semantic decision; do not map by name similarity alone.

## 5. Offer mapping

Flutter source: `OfferRecord(id, propertyId, deal, price, status)`.  
Backend source: `Offer` and `OfferCreate/Update/Out`.

| Flutter field | FastAPI v0.8 field | Result | Notes |
|---|---|---|---|
| `id` | `id` | TRANSFORM | Server identity, not demo-local ID. |
| `propertyId` | `property_id` | DIRECT (conditional) | Must reference the canonical server Property ID. |
| `deal` (`فروش` / `اجاره`) | `transaction_type` (`sale` / `rent`) | TRANSFORM | Explicit enum translation. |
| `price` (one String) | `sale_price_toman`, `deposit_toman`, `rent_toman` | STRUCTURAL GAP | A single display string cannot safely encode sale price or both rent deposit and monthly rent. Use separate typed money values. |
| `status` | `status` | TRANSFORM / OPEN | Backend string values and UI statuses need a reviewed transition map. |

The Property + Offer separation is aligned conceptually. The backend v0.8 migration README also says transaction data belongs to Offer, not Property. The legacy Property columns `transaction_type`, `deposit_toman`, `rent_toman`, and `sale_price_toman` remain mapped as deprecated compatibility columns; new logic is expected to use Offer. Do not write new transaction values to those legacy Property columns.

## 6. Person, ownership and property-contact mapping

Flutter source: `PersonRecord`, `OwnershipShare`, `GuardPropertyAssignment`, phone history and person timeline records.

| Flutter concept / field | FastAPI v0.8 equivalent | Result | Notes |
|---|---|---|---|
| `PersonRecord.id` | — | STRUCTURAL GAP | No canonical Person table or Person endpoints. |
| `name`, `phone` | `Client.name`, `Client.phone` | DO NOT MAP as identity | These identify a Client row only. They do not establish one shared person across customer/owner/guard/representative roles. |
| `roles` | — | NO BACKEND FIELD | Multiple role assignments are unsupported. |
| `areas` | `Client.preferred_area` | DIRECT only in customer context | Not a general Person field. |
| `notes` | `Client.notes` | DIRECT only in customer context | Not a universal person timeline or property note. |
| `relationshipLabel` | — | NO BACKEND FIELD | Property-specific contact role is absent. |
| `telegramHandle`, `instagramHandle` | — | NO BACKEND FIELD | External identities and verification states are absent. |
| `photoPath` | — | NO BACKEND FIELD | Local path is not a server media asset reference. |
| `OwnershipShare(personId, percent)` | `Property.owner_name`, `owner_phone` | STRUCTURAL GAP | Backend supports only scalar owner text; no multiple owners, Person FK, percentage, or ownership history. |
| `GuardPropertyAssignment` | — | NO BACKEND FIELD | Guard/caretaker assignment lifecycle is absent. |
| `PersonPhoneHistoryRecord` | — | NO BACKEND FIELD | Phone history and primary-number changes are not persisted. |
| `PersonCommunicationRecord`, `PersonActivityRecord`, `PersonInternalNoteRecord` | — | NO BACKEND FIELD | No person timeline or durable activity resource. |

**Critical identity rule:** do not create one backend Client per role and then pretend those rows are the same Person. The approved domain requires one canonical Person with role-specific profiles and explicit relationships.

## 7. Customer profile and need mapping

Flutter source: `CustomerProfile`, `CustomerNeed`, `CustomerActivity`.  
Backend source: `Client` and `ClientCreate/Update/Out`.

| Flutter field | FastAPI v0.8 field | Result | Notes |
|---|---|---|---|
| `CustomerProfile.personId` | `Client.id` | STRUCTURAL GAP | Backend Client ID is not a canonical Person ID. |
| `stage` | `Client.status` | DO NOT MAP directly | UI stage has eight business stages; backend status is used by matching and defaults to `new`. Different lifecycle dimensions. |
| `priority` | — | NO BACKEND FIELD | UI has عادی / مهم / فوری. |
| `needs[]` | flat Client criteria fields | STRUCTURAL GAP | Flutter supports multiple independent needs per customer; backend stores one criteria set per Client. |
| `CustomerNeed.deal` | `client_type` | DO NOT MAP directly | UI sale/rent is transaction intent; backend buyer/tenant/renter describes client type. |
| `CustomerNeed.propertyType` | — | NO BACKEND FIELD | Backend Client has no desired property category field. |
| `CustomerNeed.areas` | `preferred_area` | DIRECT (conditional) | Free-text area only; structured location and priorities are absent. |
| `CustomerNeed.budget` (String) | budget numeric fields | TRANSFORM / OPEN | Need an approved parser and explicit budget semantics; never silently convert display text. |
| `CustomerNeed.minSize`, `maxSize` (String) | `min_area_sqm`, `max_area_sqm` (Float) | TRANSFORM | Numeric parsing and unknown/null semantics required. |
| Profile `budget` | `budget_min_toman`, `budget_max_toman` | TRANSFORM / OPEN | Clarify whether profile budget is a range, a single ceiling, or a display summary. |
| Profile `minArea`, `maxArea` | `min_area_sqm`, `max_area_sqm` | TRANSFORM / OPEN | Duplicates/overlaps with per-need min/max in Flutter; do not decide precedence by guess. |
| `preferredLocations` | `preferred_area` | DIRECT (conditional) | The profile and each Need currently expose area-like data; scope must be decided. |
| `occupation` | — | NO BACKEND FIELD | No direct equivalent. |
| `CustomerActivity` | — | NO BACKEND FIELD | Customer timeline is in-memory only. |

Backend Client-only fields include `required_deed_type`, `required_administrative_use`, `required_parking`, `required_elevator`, and `preferred_building_quality`. Their intended relationship to the approved, frozen customer-information field groups must be checked against the domain contract before any API design. Do not add new customer fields just to mirror legacy columns.

## 8. Follow-ups, visits, media, activity and ad drafts

| Flutter concept | FastAPI v0.8 | Result |
|---|---|---|
| `FollowUpTask` (title, type, status, description, dueAt, links to Person/Property/Offer, notes, activity, dueChanges) | — | NO BACKEND RESOURCE |
| `IncomingWorkItem` (source, receivedAt, requestedVisitAt, remindAt, conversion/history) | — | NO BACKEND RESOURCE |
| `visitConfirmed` | — | NO BACKEND FIELD |
| Visit / viewing request | — | NO BACKEND RESOURCE |
| `PropertyMediaRecord`, `PropertyVideoRecord`, cover selection | — | NO MEDIA RESOURCE / storage contract |
| `PropertyActivityRecord`, `OfferActivityRecord` | — | NO DURABLE ACTIVITY RESOURCE |
| `PersonInternalNoteRecord`, communication and activity history | — | NO DURABLE PERSON TIMELINE |
| Flutter property draft | — | NO BACKEND DRAFT RESOURCE |
| Backend `AdDraft` | No current equivalent confirmed in Flutter source inspected | BACKEND-ONLY RESOURCE |

Backend `AdDraft` links to Property and optionally Offer. v0.8 requires an Offer link for approval; approval changes its status to `approved_for_manual_copy`. This is a sensitive Owner-controlled action and is not safe to expose until authentication, authorization and audit are implemented.

## 9. Current v0.8 API surface

| Method | Path | Purpose |
|---|---|---|
| GET | `/health` | Health check |
| POST / GET | `/properties` | Create / list physical properties |
| GET / PUT / DELETE | `/properties/{property_id}` | Retrieve / update / delete property |
| POST / GET | `/offers` | Create / list offers |
| GET / PUT / DELETE | `/offers/{offer_id}` | Retrieve / update / delete offer |
| POST / GET | `/clients` | Create / list clients |
| GET / PUT / DELETE | `/clients/{client_id}` | Retrieve / update / delete client |
| GET / PUT | `/settings/rent-conversion` | Read / change rent conversion multiplier |
| GET | `/matching/offer/{offer_id}` | Match one offer against clients |
| GET | `/matching/property/{property_id}` | Match active offers of a property against clients |
| POST / GET | `/offers/{offer_id}/draft-ad`, `/ad-drafts` | Create / list ad drafts |
| POST | `/ad-drafts/{draft_id}/approve` | Approve ad draft for manual copy |

These routes are unversioned (no `/api/v1` prefix). The source snapshot has no authentication dependency or Owner authorization on these routes.

## 10. Blocking technical and business mismatches

1. **No production connection exists:** current Flutter uses process-memory records and does not call FastAPI.
2. **No canonical Person backend:** Client and Property owner text cannot implement the shared-person/role model.
3. **No multiple CustomerNeed backend:** one flat Client criteria object cannot represent multiple independent requests.
4. **Unknown is lost:** many backend numeric/boolean-like fields default to `0`; UI/domain requires unknown to remain distinct from zero/false.
5. **Status dimensions differ:** property, offer, customer stage, need state, follow-up, visit confirmation and match outcome must stay independent.
6. **Money is not aligned:** UI uses display strings; API expects integer Toman fields. Rent needs separate deposit and monthly rent values.
7. **Property categories are not aligned:** approved seven-category Persian taxonomy is not enforced by v0.8's free string `property_type`.
8. **Matching is not approved:** v0.8 returns numeric scores, sorts by score, uses a default rent/deposit multiplier of 30, and treats some missing numeric values as zero. This conflicts with the approved direction: All eligible matches, hard filters determine eligibility, optional preferences explain/rank only, unknown ≠ zero, and no unvalidated numeric score or fixed conversion ratio.
9. **Security is not ready:** no route-level authentication/authorization; ad-draft approval and settings changes are not Owner-gated; no server actor audit is visible in this source.
10. **Startup/schema safety:** v0.8 calls `Base.metadata.create_all(bind=engine)` during module import even though the migration README instructs running a migration first. This must be resolved in a separately approved backend-hardening stage; do not import/run this service against the reference DB.
11. **Database target mismatch:** v0.8 database configuration defaults to SQLite; the target architecture is PostgreSQL. No PostgreSQL readiness is established by this archive.
12. **Delete/history mismatch:** Client deletion is a hard delete. Property/Offer deletes are blocked only in some linked-history cases. This does not implement the approved archive and immutable audit/history principles.
13. **No offline/sync contract:** no idempotency, conflict model, change cursor, sync protocol, or encrypted local storage contract is present in v0.8.
14. **No media contract:** local device paths cannot be sent as durable server media references.

## 11. Recommended adapter boundaries (proposal, not implementation)

If the Owner later approves API design, keep these boundaries separate:

- `Property`: physical asset and typed category-specific attributes.
- `Offer`: one sale/rent opportunity with typed financial terms and independent status.
- `Person`: canonical identity and contact history.
- `PersonRoleAssignment` / role profiles: customer, owner, guard/caretaker, representative and other roles.
- `CustomerNeed`: one independent requirement belonging to a Person's customer profile.
- `PropertyOwnership`: Person ↔ Property ownership relationship and optional share.
- `PropertyRepresentation`: separate authority/representation relationship.
- `PropertyContact`: separate guard/caretaker/viewing/contact relationship.
- `FollowUp`, `IncomingWorkItem`, `Visit`: independent workflow resources.
- `MediaAsset`: protected server-side media metadata and storage reference, not a local file path.
- `AuditEvent`: server-side immutable actor/action history.

These are domain boundaries from the current draft and approved principles, not a proposed SQL table layout. Exact fields, endpoint shapes, ID strategy and aggregate boundaries remain subject to Owner review.

## 12. Safe next steps

1. Owner reviews this comparison and the open mapping decisions.
2. Confirm which backend source snapshot is the intended starting point for future work; v0.8.0 is the latest inspected migration package available in this review, not a production approval.
3. Review the unresolved domain items only where they block API contracts; do not reopen the frozen customer field catalogue or invent defaults.
4. Prepare a versioned, read-first API contract and security/authorization matrix.
5. Only after explicit approval, implement against a disposable test database and synthetic data. Never point tests or migrations at the protected `hosseini_ai.db` or its independent backup.

## 13. Actions explicitly not performed

- No Flutter or FastAPI code changed.
- No API endpoint called and no server started.
- No database opened, changed, copied over, or migrated.
- No SQL schema, ORM model, API schema or migration modified.
- No authentication, cloud service, secret, payment, APK/IPA, release, deployment or merge action performed.
- No real customer, owner or property data used.
