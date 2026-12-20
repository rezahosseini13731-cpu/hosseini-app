# HOSSEINI REAL ESTATE — Canonical Data Domain Contract (Draft)

**Document status:** PROPOSAL — for Owner review; not an approved database schema or implementation authorization.  
**Prepared:** 2026-12-20  
**Target branch:** `work/foundation-hardening`  
**Scope:** Canonical domain concepts, entity boundaries, relationships, invariants, lifecycle separation, and unresolved decisions for the future Flutter + FastAPI product.

> This document defines a proposed domain contract. It does not define SQL tables, ORM classes, API payloads, migrations, storage technology, or implementation tasks. An explicit Owner decision is required before any proposed/open item becomes binding. Existing approved decisions remain binding as recorded in the source documents.

---

## 1. Purpose and governing rules

The goal is to establish one coherent domain model for property files, offers, people, ownership, customer needs, follow-ups, visits, media, and activity history. The model must support the mobile product without treating the current in-memory Flutter prototype or the legacy FastAPI/SQLite ZIP as the final production contract.

The following rules govern every entity and relationship:

1. **One canonical record per real-world person.** Roles and role-specific information are attached to the same person; role-based screens are filtered views, not duplicate address books.
2. **One physical property record, multiple independent offers.** Sale/rent and other transaction terms belong to offers, not duplicated property records.
3. **Ownership is not representation.** An owner, primary property contact, representative, guard/caretaker, and customer are different relationship concepts.
4. **Unknown is not zero, false, absent, or confirmed.** Missing, unknown, owner-stated, unverified, and verified values must not collapse into one value.
5. **No silent identity merge.** Similar names or shared phone numbers can produce a warning/suggestion, never an automatic merge.
6. **No inferred or auto-corrected ownership shares.** Shares are optional; totals above 100% are invalid; totals below 100% remain incomplete.
7. **Independent lifecycle dimensions stay independent.** Property status, offer status, customer stage, need status, match outcome, follow-up status, and visit-confirmation state must not be overloaded into one status field.
8. **Context belongs to the correct aggregate.** Person communication history belongs to the person; property/offer negotiations and property-specific activity belong to their property/offer context.
9. **One actionable work item has one authoritative record.** Dashboard cards and notifications are views/alerts, not duplicate tasks and never completion signals.
10. **Server authority and controlled offline work.** The server is intended to be authoritative; encrypted local data is a controlled working copy. Conflicts must not be silently overwritten.
11. **Security precedes real data.** The current UI prototype must not hold real owner, customer, or property information.

## 2. Status vocabulary used in this contract

| Label | Meaning |
|---|---|
| **APPROVED** | Explicit Owner decision recorded in the reviewed project documents. |
| **IMPLEMENTED — PROTOTYPE** | A concept exists in the current Flutter prototype; this does not establish durable or production behavior. |
| **PROPOSED** | Recommended canonical boundary or relationship for review; not yet approved. |
| **OPEN** | The source documents explicitly leave the detail unresolved. |
| **CONFLICT / RECONCILIATION REQUIRED** | Sources describe different presentation or workflow states; use the latest explicit Owner decision and preserve any remaining unresolved detail. |
| **OUT OF SCOPE** | Not part of this domain-contract draft. |

A design decision is not implementation authorization. A prototype model is not a production schema. A documented field is not proof of persistence, security, or API support.

---

## 3. Canonical domain map

The proposed top-level relationship map is:

```text
Person
 ├── PersonRoleAssignment
 ├── ContactPoint / ExternalContactIdentity
 ├── CustomerProfile
 │    └── CustomerNeed (one person may have multiple needs)
 ├── PropertyOwnership ───────── Property
 ├── PropertyRepresentation ──── Property
 ├── PropertyContact ─────────── Property
 └── PersonActivity references

Property
 ├── PropertyLocation
 ├── CategorySpecificAttributes
 ├── PropertyOwnership ───────── Person
 ├── PropertyRepresentation ──── Person
 ├── PropertyContact ─────────── Person
 ├── Offer (zero or many)
 │    ├── OfferTerms
 │    ├── Negotiation / OfferActivity
 │    └── AdDraft
 ├── PropertyMedia
 ├── PropertyActivity
 └── ShareGrant (future customer sharing)

CustomerNeed
 ├── NeedAreaPreference
 ├── NeedCriteria
 └── MatchReview / MatchCandidate (future matching boundary)

FollowUp
 ├── optional Person reference
 ├── optional Property reference
 ├── optional Offer reference
 ├── optional CustomerNeed reference
 └── FollowUpStatusHistory

Visit / ViewingRequest
 ├── Person / Customer reference
 ├── Property reference
 ├── optional Offer context
 └── independent coordination and confirmation state

AuditEvent (server-side, immutable)
MediaAsset (protected storage metadata; actual bytes stored separately)
```

This is a conceptual map, not a required table layout. The exact aggregate boundaries and whether some concepts are embedded value objects or independent records require later technical design.

---

## 4. Person and identity domain

### 4.1 Person — canonical identity

**Status: APPROVED concept; exact production fields OPEN.**

A `Person` represents one real-world individual and is the canonical identity opened from every role-based list or relationship. A person may simultaneously be a customer, owner, guard/caretaker, representative/contact, or another person category.

Proposed conceptual fields:

| Field | Type / meaning | Status |
|---|---|---|
| person_id | Stable opaque identifier | PROPOSED |
| display_name / full_name | Human-readable name | APPROVED concept; exact validation OPEN |
| photo reference | Optional profile image reference | APPROVED concept |
| created_at / updated_at | UTC timestamps | PROPOSED |
| record_state | Lifecycle/archival state if needed | OPEN |

Do not place customer-only budget/need data, property ownership shares, or representative authority directly on the generic Person record. Those belong to role profiles or relationship records.

### 4.2 PersonRoleAssignment

**Status: APPROVED concept; exact role catalogue OPEN.**

A person can have multiple roles. Role-based screens filter the shared directory; they do not create separate people.

Initial role examples explicitly present in the source documents:
- Customer
- Owner
- Guard / caretaker
- Representative / contact
- Other people

The exhaustive role catalogue, role-specific required fields, and role activation/deactivation lifecycle remain OPEN. Do not invent a deep role taxonomy for “Other people”.

Additional approved identity and directory rules:
- Creating a Person requires a non-empty, safely trimmed name and at least one genuine role. A whitespace-only or digits-only name is invalid.
- Phone is optional for general Person creation. The distinct quick-customer creation flow requires full name and mobile number; do not generalize that requirement to every Person creation path.
- The People directory has four role filters: Customers, Owners, Guards/Caretakers, and Other people. There is no “All people” filter; Customers is the default view. “Other people” is a catch-all, not a taxonomy to subdivide.
- A person may appear in multiple role-based views, but every view opens the same canonical Person record.
- A phone match is a warning/suggestion, not an automatic merge or universal creation block. If a number is intentionally shared, create a separate Person only after an explicit Owner choice; never silently merge or overwrite.
- The Owner role/profile section is shown only when the person has an actual ownership relationship to a registered Property. Customer status does not imply Owner status.
- Applicable role sections in the Person profile are independent accordions, all collapsed on first opening; only genuine roles are shown, and empty role sections are omitted.

### 4.3 ContactPoint and contact history

**Status: APPROVED principles; detailed structure PROPOSED.**

Contact information must be explicit, multi-valued where appropriate, and historically traceable.

Proposed conceptual separation:
- `ContactPoint`: an exact phone number or other ordinary contact endpoint.
- `ContactPointHistory`: changes to a person's contact points and primary designation.
- `ExternalContactIdentity`: an exact Telegram, WhatsApp, Instagram, or other external account/URL, distinct from an ordinary phone number.
- `ContactVerification`: verification state tied to the exact contact identifier checked.

Rules:
- A person may have multiple phone numbers; preserve phone-number history.
- Changing the primary number requires an explicit action.
- A phone number may intentionally be shared by multiple distinct people.
- Never merge people solely because of a shared phone number or similar name.
- A phone number alone never establishes WhatsApp/Telegram account ownership.
- Opening a messenger or finding an account is not verification.
- Keep not-verified, owner-confirmed, and unknown/unverifiable states distinct.
- Verification applies only to the exact identifier checked; a changed number/account does not inherit it.
- Do not infer Telegram/Instagram handles or profile URLs from a phone number.
- Outgoing call initiated through the app may be represented as a call attempt/handoff with timestamp and destination; it is not proof of connection, answer, or duration. Do not log calls made outside the app automatically.

**OPEN:** Exact contact identifier model, allowed verification methods, confirmation/audit UX, launch behavior for unverified contacts, and platform fallback behavior.

### 4.4 CustomerProfile

**Status: APPROVED shared-person concept; exact profile fields partly OPEN.**

Customer-specific data must be attached to the canonical Person through a customer-role profile, not copied into a second person record.

The source documents approve or describe:
- Customer stage and priority as separate concepts.
- Multiple independent needs for one customer in the current prototype.
- Customer requests/interests, sent property links, visits, negotiations, and follow-up history in the customer role section.
- A quick-customer intake with full name and mobile required for that specific quick-create flow; optional budget range, desired area min/max, preferred areas, custom area, and company/occupation.

Do not infer that the quick-create form's required fields are the universal minimum required fields for every Person creation path. General Person creation requires a non-empty name and at least one role; phone remains optional outside the quick-customer flow. Draft rules for other creation paths remain OPEN.

The customer-information design scope is explicitly FROZEN by the Owner. Do not proactively expand or redesign its field catalogue. Its approved conceptual organization is:
1. Purchase/rent need.
2. Desired property characteristics.
3. Budget and financial conditions.
4. Preferred areas and priorities.
5. Customer notes and constraints.

The first need group has four approved core areas: transaction type (purchase, rent/lease, or both); need status (active or inactive/archived); purpose (residential use, investment, office use, commercial use, or other); and timing (immediate, within one month, one to three months, more than three months, or unknown). The selected property type controls which requirement fields are relevant; irrelevant fields must not appear as blank/disabled controls. Requirement fields are staff-entered and optional; missing/uncollected information remains unknown and must not block saving a customer profile. Exact customer-information expansion is prohibited unless the Owner explicitly asks to reopen it.

**OPEN:** Final customer-stage vocabulary, priority model, profile field dictionary, and rules for draft/incomplete customer records.

### 4.5 CustomerNeed

**Status: MULTIPLE NEEDS — PROTOTYPE IMPLEMENTED; canonical structure PROPOSED.**

A `CustomerNeed` represents one distinct requirement/request belonging to a customer. One customer may have multiple independent needs; do not compress them into one mutable criteria blob if that would erase separate intents.

Proposed conceptual fields:
- need_id
- person_id (canonical customer)
- transaction intent (sale/rent or other approved type)
- desired property category/categories
- budget/financial constraints
- desired area range
- preferred areas
- other structured criteria
- optional notes
- need lifecycle/status and timestamps

The customer-information field scope above is frozen. The exact handling of multiple/changed needs, per-criterion validation and matching classification still requires a separate decision only where it is genuinely blocking; do not reopen the frozen customer field catalogue proactively.

Approved need concepts:
- transaction type: purchase, rent/lease, or both;
- need status: active or inactive/archived;
- purpose: residential use, investment, office use, commercial use, or other;
- timing: immediate, within one month, one to three months, more than three months, or unknown;
- property-specific requirement fields appear only when relevant to the selected property type and are staff-entered optional information.
Unknown timing and missing facts remain explicit unknowns.

Matching boundary already approved at product level:
- Required filters determine eligibility.
- Optional preferences may order or explain eligible results only.
- Unknown is not zero.
- Do not introduce an unvalidated numeric score.
- Do not use a fixed rent/deposit conversion ratio.
- Do not infer certainty from incomplete values.

---

## 5. Property domain

### 5.1 Property — physical asset/file

**Status: APPROVED separation from Offer; exact category schemas OPEN.**

A `Property` represents one physical property file. It is not a sale or rent transaction. One property may have zero or many independent offers.

Approved category taxonomy — seven distinct categories:
1. اداری
2. تجاری
3. مسکونی
4. کلنگی
5. مستغلات
6. ویلایی
7. زمین

The spelling is **مستغلات**. It is distinct from **ویلایی**. Do not merge their UI, filtering, or domain categories.

Proposed common fields:

| Field | Meaning | Status |
|---|---|---|
| property_id | Stable opaque identifier | PROPOSED |
| category | One of the seven approved categories | APPROVED |
| location reference | Structured location plus any allowed descriptive detail | PROPOSED; taxonomy OPEN |
| category attributes | Typed specifications for the selected category | OPEN |
| description / notes | Open text | PROPOSED |
| property_status | Asset-level lifecycle, independent from offers | APPROVED principle; full enum OPEN |
| information_validity | Information confidence/validity state | PROTOTYPE values documented |
| last_reviewed_at | Last information review | APPROVED separate concept |
| last_visited_at | Last physical visit | APPROVED separate concept |
| created_at / updated_at | UTC timestamps | PROPOSED |

The approved guided registration direction has six steps: category and transaction type; location; category-specific specifications; price/financial terms; owners/contacts/guard/viewing conditions; media/description/review/save.

The current UI direction derives the display title from Property category + transaction type; the manually entered title field was removed. This is a presentation label, not a canonical identifier or a substitute for property_id. Do not invent a persistent ID from the title.

The current prototype's information-validity vocabulary is exactly: «تأییدشده», «اظهار مالک», «تأییدنشده», and «نیازمند به‌روزرسانی». Information validity, last-reviewed timestamp, and last-visited timestamp are separate facts and separate Owner actions; none is inferred from another.

Incomplete records/drafts must be supported, but a completely empty Property draft is rejected. A partial draft is accepted only when it contains at least one meaningful field or attachment. The exact mandatory fields for a valid partial draft, category-specific dictionaries, and safe persistence mechanics remain OPEN.

### 5.2 PropertyLocation

**Status: PROPOSED; exact location hierarchy OPEN.**

Location should be represented in a structured way that supports search and filtering, while retaining legitimate descriptive detail where needed.

Known product direction:
- Tehran is the initial business reference context.
- Neighborhood choices should be reusable and searchable.
- A plus action for adding a neighborhood has been implemented in the prototype as an in-session list only; durable cross-device storage is not implemented.
- Do not silently substitute a nearby neighborhood when the requested neighborhood is unknown.

**OPEN:** Canonical country/province/city/district/neighborhood hierarchy, neighborhood identifiers, aliases, custom-neighborhood governance, and geospatial precision.

### 5.3 CategorySpecificAttributes

**Status: OPEN.**

Keep category-specific specifications typed and separate from generic free-text notes. Do not create a single untyped bag of arbitrary keys without a reviewed field catalogue.

Known constraints:
- Seven property categories remain distinct.
- Parking and elevator, wherever applicable, have exactly three semantic states: `دارد`, `ندارد`, `نامشخص`.
- Unknown must not be encoded as false.
- Building-age bands, floor/basement representation, and complete category-specific field dictionaries remain unresolved.
- `مستغلات` and `ویلایی` require separate schemas.

---

## 6. Ownership, representation, and property contacts

These are separate relationships. Do not model them as one generic “property person” link.

### 6.1 PropertyOwnership

**Status: APPROVED rules; relationship field details PROPOSED.**

A `PropertyOwnership` relationship links a Person to a Property as an owner.

For a run-down/redevelopment property entering a development partnership, every known original owner must first exist as a canonical Person record and be linked to that original Property through `PropertyOwnership`. The partnership record then selects those already-linked owner Persons; it must not create duplicate owner identities or infer ownership from a representative/contact role. If ownership is not yet verified or the owner list is incomplete, preserve that uncertainty instead of fabricating relationships.

Rules:
- A property may have multiple owners.
- Ownership share is optional.
- If supplied, the share is an integer percentage.
- A total above 100% is invalid.
- A total below 100% means the ownership picture is incomplete; the remainder is unknown.
- Never infer, auto-divide, normalize, or silently correct shares.
- One registered owner may be designated as the primary property contact while all other owners and ownership history remain visible.
- Duplicate owner relationships for the same Person/Property pair are not allowed.
- A development partnership (مشارکت در ساخت) is a distinct project/agreement relationship between the existing property owner(s) and a developer. The developer's contractual allocation in the completed project is not property ownership and must not be stored as an ordinary PropertyOwnership share.

Proposed fields:
- property_id
- person_id
- optional share_percent
- optional primary_property_contact flag or a separate designation relationship
- relationship start/end or history references, if needed

**OPEN:** Whether ownership changes require effective dates, evidence/attachments, explicit confirmation workflow, and a richer legal ownership representation. Do not assume the prototype's integer-percent field fully captures legal ownership.

### 6.4 DevelopmentPartnership — مشارکت در ساخت

**Detailed design:** See the separate proposal `docs/HOSSEINI_DEVELOPMENT_PARTNERSHIP_DESIGN_2026-12-20.md`. The customary primary allocation is a negotiated percentage split of the completed project's agreed outcome, generally owner-favorable; a separate agreed total «بلاعوض» amount may also be recorded; the initial feature does not track installments, receipts, or payment balances. Exact terms remain contract-specific and are not defaults. That document expands the proposed parties, allocation plan, obligations, milestones, delivery, lifecycle, documents, access controls, initial scope, and unresolved Owner decisions. It remains a proposal and does not authorize implementation.

**Status: Owner clarification received; domain concept PROPOSED for review. Exact agreement model OPEN.**

A DevelopmentPartnership represents an arrangement in which the existing owner(s) of a property provide the property/land for redevelopment and a developer undertakes or funds construction. In return, the parties agree how the completed project is allocated between the original owner side and the developer side.

Example supplied by the Owner: a redevelopment project on a run-down property may allocate 60% of the agreed completed project to the original owner(s) and 40% to the developer who funds/builds it. **60/40 is an illustrative deal example, not a system default, legal rule, or recommended ratio.** Every project's allocation must come from its own recorded agreement.

This is not the same as:
- PropertyOwnership: legal ownership of the existing property/land.
- PropertyRepresentation: authority to represent an owner.
- PropertyContact: a contact association.
- an ordinary Offer: sale/rent terms for an existing property.

Proposed conceptual relationships:
- one existing Property is the subject of the development project;
- one or more existing owner Person records are parties on the owner side;
- one developer Person or developer organization record is a party on the developer side;
- a project/agreement record stores the negotiated terms and allocation;
- allocation records identify what each party or party-group is entitled to receive under the agreement.

Important invariants:
- The developer does not become an owner of the original property merely by entering the development agreement.
- The developer's agreed share of the completed/buildable outcome must not be written into the original property's ownership-share percentages.
- Existing ownership shares among multiple owners and their agreed allocation of the owner-side project entitlement are different facts. Do not assume the allocation among owners is equal or automatically proportional to their existing title shares; record the actual agreed distribution when known.
- The total allocation must be validated against its declared basis and agreement. Do not assume that a percentage always means floor area: the contract may define allocation by built area, units, value, or another explicit basis. The basis must be recorded; it must never be guessed.
- A 60% owner-side allocation does not by itself tell the system how that 60% is divided among two or more original owners.
- Missing contract terms remain unknown; do not generate or infer a default percentage, unit list, schedule, or obligation.
- Store the signed agreement and supporting documents as protected media/document references, with access and audit controls; do not treat an uploaded draft as an executed agreement.

Proposed fields for later design (not an approved schema):
- development_project_id and property_id;
- owner-side party links and developer party link(s);
- agreement status and key dates;
- allocation basis (for example: built area, units, value, or explicitly defined alternative);
- party allocation percentages/quantities and, where applicable, the owner-side split between original owners;
- construction/development obligations and responsibility notes;
- milestones, delivery/hand-over terms, and agreed dates;
- agreement/document references and change history.

**OPEN:** Whether the developer is represented by a Person or Organization aggregate; whether multiple developers/contractors can be parties; exact project and agreement lifecycle/statuses; whether one Property can have multiple sequential or concurrent development projects; allocation units and validation rules; treatment of common areas, parking/storage, floor/unit identifiers, quality/specification commitments, delays, cost overruns, substitutions, termination/disputes, and post-completion transfer/registration. These require Owner review and, where legal rights are involved, review of the actual agreement by a qualified professional. This draft does not interpret or validate legal enforceability.

### 6.2 PropertyRepresentation

**Status: APPROVED distinction; authority model OPEN.**

A representative is not an owner merely because they coordinate a transaction or hold keys.

Proposed relationship:
- property_id
- person_id
- representation type / role
- scope of authority
- validity period
- evidence or authorization reference
- confirmation/revocation state

**OPEN:** Exact authority types, evidence requirements, expiration, and who may record or revoke authority. Do not grant authority based only on a person's presence in a contact list.

### 6.3 PropertyContact

**Status: PROPOSED.**

Use for people associated with a property who are neither owners nor representatives, such as a guard/caretaker or viewing contact. Keep contact role and notes on the relationship, not as a global role assumption about the person.

---

## 7. Offer and transaction domain

### 7.1 Offer — independent transaction opportunity

**Status: APPROVED separation; detailed lifecycle OPEN.**

An `Offer` represents a transaction opportunity/terms associated with one physical Property. One Property may have multiple offers (for example, sale and rent). Creating or closing an offer must not duplicate or silently alter the Property.

Proposed fields:
- offer_id
- property_id
- transaction_type
- transaction-specific financial terms
- offer_status
- validity/availability dates if approved
- created_at / updated_at
- relevant activity/negotiation references

Sale and rent are offer/transaction dimensions, not property categories.

### 7.2 OfferTerms

**Status: PROTOTYPE fields documented; production types PROPOSED.**

Known UI direction:
- Sale: total price and price per square meter.
- Rent: deposit and monthly rent.
- Monetary input uses three-digit grouping and displays the amount in Persian words in the UI.
- Toman is the business currency convention.
- Do not use a fixed rent-to-deposit conversion ratio to manufacture equivalent prices.

Recommended typed representation:
- Store monetary amounts as integer Toman values if the final technical review confirms the range/precision is sufficient.
- Keep area and per-square-meter calculations in explicit numeric fields with defined precision; do not parse business values from display strings.
- Format Persian digits and words at the presentation boundary, not as the stored canonical numeric value.

The integer Toman and decimal precision recommendations are **PROPOSED**, not approved storage/schema decisions.

### 7.3 Independent lifecycle

Property status and Offer status must remain separate:
- A property may remain a single physical file while sale and rent offers have different statuses.
- Archiving/restoring a property must not silently reopen a closed offer.
- Sold, rented, paused/stopped, and archived states must not be collapsed into one generic inactive value. The documented archive-status set is «فروخته‌شده», «اجاره‌رفته», «متوقف», and «بایگانی». «ناموجود» is distinct from archive statuses and remains in the active-files view. The Owner-approved archive is one global destination across property categories; it is reversible and preserves history.
- The latest Owner feedback requests one shared/global property archive; older per-category archive presentation is superseded.
- Archive is reversible and preserves history; it is not deletion.

**APPROVED property restore rule for a property whose current status is «متوقف»:** restoration requires an explicit destination choice:
- «فعال» — return to active files with status فعال;
- «ناموجود» — return to active files with status ناموجود;
- «بایگانی» — move directly to the global archive without temporary activation.

«فروخته‌شده» and «اجاره‌رفته» are not eligible for this paused-property restore operation. «ناموجود» remains distinct from archive and other lifecycle states. This rule does not authorize implementation changes in this task.

**OPEN:** Full property-status and offer-status enumerations, legal/operational transition rules, and whether an offer can be reactivated after closure.

### 7.4 AdDraft

**Status: Existing backend concept; authorization/audit gaps documented.**

An `AdDraft` is derived content associated with an Offer (and through it, a Property). It is not the canonical property description or offer terms.

The existing FastAPI ZIP contains an AdDraft concept linked to an offer, but its approval route was found without authentication/Owner authorization or actor/time audit in the reviewed source. Do not treat that endpoint as production-safe or the legacy API as an approved contract.

Proposed boundary:
- ad_draft_id
- offer_id
- generated/manual content and version
- draft lifecycle
- approval actor and timestamp (server-derived)
- publication reference only if a future publishing integration is approved

Approval and publication are sensitive actions and require server-side authorization and Owner approval policy.

---

## 8. Follow-up, visit, request, and activity domain

### 8.1 FollowUp

**Status: APPROVED workflow principles; complete lifecycle OPEN.**

A `FollowUp` is one actionable work item. It may optionally reference a Person, Property, Offer, or CustomerNeed, but it can also stand alone.

Important distinction from the owner feedback plan:
- The quick-follow-up composer may accept free-text “شخص مرتبط” and “ملک مرتبط”.
- Those strings are descriptive notes only in that flow; they do not create, link, or mutate canonical Person/Property records.
- Canonical relationship IDs must remain absent unless the owner explicitly selects/links the actual record through an approved flow.

Both ordinary follow-up creation paths require a non-empty title and a future due date; an empty/invalid submission must not create a record. Free-text “person related” and “property related” values in the quick-follow-up composer are descriptive text only, not canonical links.

Two reminder behaviors are approved and must not be conflated:
1. **Standalone scheduled task:** title plus exact date/time; notification at that scheduled time; no CRM link required; not a confirmed appointment or visit.
2. **Ordinary customer follow-up / office action:** due-day reminder at the start of the due day; appears in Home → برنامه روزانه; remains open until explicit completion; overdue items remain open.

Initial reminder scope is one-time. Recurring reminders and repeated daily alerts are not included.

Approved status principles:
- `انجام‌شده` and `ردشده / لغوشده` are distinct terminal outcomes.
- Completion means the intended work was carried out.
- Rejected/cancelled means it will not proceed.
- `در انتظار بررسی` is reserved for new incoming items, not ordinary follow-ups.
- Ordinary follow-ups may move between `در حال پیگیری` and `منتظر پاسخ`; preserve every transition.
- Deferral to `به تعویق افتاده` requires a reminder date and time. Becoming due does not automatically change the status to `در حال پیگیری`.

**OPEN:** Exhaustive status vocabulary, all transitions, reopening rules, rescheduling behavior, exact notification delivery/deduplication/quiet-hours/permission behavior, and final task priority model.

### 8.2 ViewingRequest and Visit

**Status: APPROVED distinction; detailed model OPEN.**

A customer viewing request is not a confirmed visit.

- A request submitted through a shared property link begins as `در انتظار هماهنگی`.
- Such a request must trigger a real push notification on the Owner's authorized Android/iOS phone, including when HOSSEINI is backgrounded/not open, subject to OS permission and connectivity. Tapping the push opens the exact request. Provider, retries/deduplication, lock-screen privacy, and multi-device behavior remain OPEN.
- Push delivery, tapping, or dismissal never completes the underlying request/work item.
- Owner coordination is required before it becomes a scheduled/confirmed visit.
- Notification delivery or dismissal never completes the request.
- A viewing request is an actionable incoming item, not an already confirmed appointment.
- The source of truth for the request must be server-persisted in the future architecture.

Proposed separation:
- `ViewingRequest`: request submitted by a customer, with its own intake/review/coordination lifecycle.
- `Visit`: a scheduled or conducted viewing/appointment, with its own date/time and confirmation/outcome state.
- A request may be converted into a Visit only through an explicit owner action/coordination step.

**OPEN:** Whether a single request can create multiple visit attempts, participant model, cancellation/reschedule rules, attendance/outcome vocabulary, and event linkage.

### 8.3 IncomingWorkItem

**Status: APPROVED workflow concept; UI presentation conflict resolved by latest feedback.**

Incoming match suggestions and customer viewing requests are not ordinary FollowUps until reviewed/converted.

- System-generated match suggestions require Owner review before sharing; no automatic sending.
- The incoming-item workflow remains a distinct authoritative concept even though the latest Owner feedback hides the visible «ورودی‌های جدید» section from the ordinary Follow-ups screen. Preserve incoming records and review history; a presentation change is not deletion.
- Customer-submitted viewing requests require an actionable review/coordination path.
- The latest Owner feedback removes the visible `ورودی‌های جدید` section from the ordinary Follow-ups screen but explicitly preserves underlying incoming records/history.
- Do not delete incoming items to satisfy a UI presentation change.

Proposed model: an `IncomingWorkItem` with source type, source record reference, review state, received timestamp, and explicit conversion/defer/dismiss actions. Exact lifecycle remains OPEN.

### 8.4 Activity and timeline

**Status: APPROVED responsibility split; exact event taxonomy OPEN.**

Activity history should be attached to the correct canonical context:
- Person communication/contact events belong to the Person timeline.
- Property changes and property-level events belong to Property activity.
- Offer terms, negotiations, and offer lifecycle events belong to Offer activity.
- Follow-up status transitions belong to FollowUp history.
- Visit/request coordination belongs to its request/visit context.

Do not copy the full same event into multiple independent authoritative timelines. Other screens may show a linked summary/reference.

The Flutter prototype has append-only in-memory property activity events, but these are not a durable audit log: they disappear on process restart and have no server actor identity or tamper resistance.

**OPEN:** Exact event catalogue, which events are user-visible versus audit-only, retention, actor attribution, and cross-context summary rules.

---

## 9. Media domain

**Status: Prototype concept exists; production storage OPEN.**

Property photos currently use picker-selected local paths in process memory. This is not durable, encrypted, or protected against OS cache cleanup. Video playback, durable media storage, upload, encryption, and secure file handling are not implemented in the UI prototype.

Proposed conceptual split:
- `MediaAsset`: metadata and ownership/reference information.
- Actual media bytes: private protected storage, not a public repository or ordinary database row.
- `PropertyMediaLink`: association to Property, with order/cover selection and optional media purpose.
- Optional Person media link for profile photo.

Proposed metadata may include media_id, owning aggregate, media type, storage reference, file size, checksum, created_at, and cover/order attributes. These fields are suggestions only.

**OPEN:** Storage provider, encryption/key management, upload/resume, thumbnail generation, video limits, deletion/retention, offline media handling, and access grants.

---

## 10. Customer sharing and access domain

**Status: Product requirement APPROVED at high level; production authorization model OPEN.**

The future customer-facing experience must show only properties and information the Owner explicitly shared. Hiding fields in the Flutter UI is insufficient; authorization must be enforced by the backend.

Proposed conceptual entities:
- `ShareGrant`: explicit grant linking a customer/link identity to a Property and the permitted information scope.
- `ShareLink`: secure link lifecycle, expiration/revocation, activation state, and audit references.
- `ShareAccessEvent`: server-recorded access events where justified by the security design.

The exact field-level permission vocabulary, link/session model, expiration policy, device behavior, and revocation semantics must be taken from the separately approved security/customer-sharing specification. Do not invent them here.

---

## 11. Audit, identity, and synchronization boundaries

**Status: Core safety requirements APPROVED; technical design OPEN.**

The production system needs:
- Server-side authorization; the UI is not a security boundary.
- Immutable server-side audit for important changes, with Owner reporting and retention until Owner decision.
- Explicit actor and timestamp attribution for sensitive actions.
- Encrypted offline local data and controlled synchronization.
- Idempotency for retried mutations.
- Explicit conflict records/resolution; no silent overwrite.
- Server is authoritative; local data is a controlled working copy.
- No direct unrestricted SQL access for an AI model. Any future AI tool must use narrow, typed, authorized backend operations.
- Sensitive actions require Owner approval; routine low-risk actions may be automated within an approved policy.

**PROPOSED:** A generic `AuditEvent` envelope can reference an aggregate type/id, actor, action, timestamp, request/correlation ID, and before/after change summary. The exact immutable event format, sensitive-field redaction, retention, and audit-query permissions belong in the security architecture, not this draft.

---

## 12. Cross-entity invariants

The following invariants should become acceptance criteria when the Owner approves the contract:

1. One Person ID is reused across every role-based view.
2. Two distinct people may share the same phone number without being merged.
3. A changed phone number does not inherit messenger verification.
4. One Property can have multiple Offers without duplicating the physical asset.
5. Changing an Offer does not silently mutate Property data.
6. Property archive/restore does not silently reopen or rewrite Offer lifecycle.
7. Ownership shares are optional; if present they are integer percentages; sum above 100 is rejected; sum below 100 remains explicitly incomplete.
8. A representative is not treated as an owner without an explicit ownership relationship.
9. Unknown amenity/attribute values remain unknown and are not serialized as false/zero.
10. CustomerNeed records remain independently addressable for a customer with multiple needs.
11. A free-text follow-up association does not create a canonical Person/Property link.
12. A reminder notification never marks a FollowUp complete.
13. A ViewingRequest is not a confirmed Visit.
14. A match suggestion is not shared with a customer until the Owner explicitly approves sharing.
15. Person, Property, Offer, FollowUp, Visit, and Audit histories retain their correct context and are not silently erased by UI filtering or archiving.
16. A customer can retrieve only explicitly granted Property information through backend-enforced authorization.
17. General Person creation requires a non-empty name and at least one role; phone is optional except in the specific quick-customer flow.
18. The Owner role/profile section exists only when a real ownership relationship exists; customer status alone never implies ownership.
19. A development-partnership agreement does not by itself create or imply that the developer owns a share of the original property; project allocation is kept separate from original-property ownership.
20. A completely empty Property draft is rejected; a partial draft requires at least one meaningful field or attachment.
21. Paused-property restoration requires the explicit Owner-selected destination (active, unavailable, or archive); sold/rented properties are not eligible.
22. A customer viewing request generates an Owner push alert, but notification delivery/dismissal never completes the request.
17. AI-generated actions operate through typed, authorized tools and cannot bypass Owner approval gates.
18. Offline synchronization never silently overwrites conflicting server/local changes.

---

## 13. Legacy backend and current Flutter prototype — compatibility warning

This contract must not be reverse-engineered from the legacy FastAPI ZIP or treated as a description of current production behavior.

The read-only comparison previously identified material mismatches:
- Legacy backend has Property fields containing owner name/phone rather than a canonical shared Person + relationship model.
- Legacy backend has Client as a separate entity rather than the shared Person/role model.
- Legacy backend does not represent multiple property ownership relationships.
- Legacy backend has one Client criteria set rather than the current Flutter prototype's multiple independent CustomerNeeds.
- Legacy backend has Offer but its model/lifecycle is less expressive than the Flutter prototype's direction.
- Legacy backend does not provide the prototype's FollowUp/Visit/IncomingWorkItem/activity/media domain coverage.
- Legacy matching uses numeric score ranking and a fixed rent conversion multiplier; both conflict with the currently recorded matching constraints.
- Legacy API routes were reviewed without production authentication/authorization controls in the inspected source.
- The legacy application creates tables at import time in the inspected source; this must not be allowed to trigger unreviewed schema changes in a protected database.

The Flutter prototype also has limitations:
- Most records are process-memory-only.
- Local media paths are not durable protected storage.
- The in-memory activity timeline is not a server audit log.
- UI controls and fields do not prove API/backend support.

Therefore:
- Do not connect the current Flutter UI directly to the legacy API without an approved compatibility/adaptation design.
- Do not run legacy migrations or import/modify the protected reference database as part of this task.
- Do not copy database files, backups, real data, or `.venv` into GitHub.
- Do not treat this proposal as a migration plan.

---

## 14. Decisions still required from the Owner

These are intentionally left unresolved; this document does not silently decide them.

### Domain and lifecycle
1. Exact minimum fields for a saved Property draft versus a publishable/active Property.
2. Exact category-specific field catalogues for all seven categories.
3. Canonical location hierarchy and custom-neighborhood governance.
4. Exact property and offer status enums and transitions.
5. Whether ownership relationships require effective dates and evidence.
6. Exact representation authority types, evidence, and revocation rules.
7. Exact Person role catalogue and lifecycle.
8. Exact Customer stage and priority vocabulary.
9. CustomerNeed lifecycle and which fields are hard filters versus preferences.
10. FollowUp priority, full status transitions, reopening, and rescheduling rules.
11. Visit, ViewingRequest, and IncomingWorkItem lifecycle and event links.
12. Activity event taxonomy and cross-context summaries.
13. Media storage, offline behavior, and retention.
14. Customer share permission granularity and link/session policy.

### Technical contract
15. Stable ID format and public/external identifier policy.
16. Exact numeric precision/range for area, prices, and per-square-meter values.
17. Whether monetary values are stored as integer Toman in the production schema.
18. API versioning, pagination, filtering, error envelope, idempotency, and optimistic concurrency contract.
19. Offline sync protocol, conflict representation, and Owner resolution UX.
20. Audit event format, redaction, retention, and reporting permissions.

No schema or implementation should proceed while a required decision remains unresolved for the affected feature.

---

## 15. Recommended approval sequence

1. **Approve or revise entity boundaries:** Person, Property, Offer, CustomerNeed, FollowUp, ViewingRequest, Visit.
   - Customer information fields are already marked FROZEN in the Master Handoff; do not reopen or expand them unless the Owner explicitly requests it.
2. **Approve relationship semantics:** Person roles, ownership, representation, property contacts, and customer needs.
3. **Approve lifecycle separation:** Property vs Offer, Customer stage vs Need state, FollowUp vs Visit/Request, and archive vs deletion.
4. **Approve typed field catalogues:** common Property fields, seven category-specific dictionaries, Offer financial terms, CustomerNeed criteria, and contact identifiers.
5. **Approve security/sync boundaries:** server authorization, audit, customer grants, offline conflict handling, and AI tool access.
6. **Only then** derive versioned API contracts and a database schema proposal.
7. Review the schema proposal separately. Database migrations, backend changes, data import, or code implementation require explicit authorization beyond approving this domain draft.

---

## 16. Source documents and authority

This draft was prepared by reading the following exact files on `work/foundation-hardening`:

1. `docs/PROJECT_MASTER_HANDOFF.md` — blob `ca48520c68f5caed2893d21f20f60bfc46d65f8c`
2. `docs/UI_ARCHITECTURE.md` — blob `883eb31a877e922408b671f53be665ca0241e5a5`
3. `docs/OWNER_FEEDBACK_IMPLEMENTATION_PLAN_2026-12-17.md` — blob `a3111f6bf901615c2f332b92df919fd1e0274991`

The draft also incorporates the earlier read-only Flutter/legacy-backend field comparison as contextual evidence. It does not supersede the source documents. If a newer explicit Owner decision conflicts with this draft, the newer decision governs and this draft must be corrected.

---

## 17. Scope and verification record

- Documentation-only proposal.
- No Flutter or FastAPI source code changed.
- No API implementation or contract file changed.
- No database, reference database, backup, or migration was opened for mutation or changed.
- No migration, import, backend process, APK/IPA build, release, deployment, or merge was performed.
- No automated tests or CI runs were executed for this documentation-only draft.
- This document has not been approved as a final domain contract or database schema.

**Exact next step:** Owner reviews the proposed entity boundaries and relationship semantics first. After that, revise this draft based on explicit decisions; do not start implementation automatically.
