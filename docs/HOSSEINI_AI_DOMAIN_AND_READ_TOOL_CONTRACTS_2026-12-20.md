# HOSSEINI AI — Domain Reconciliation and Read-Tool Contracts

**Date:** 2026-12-20  
**Status:** DOCUMENTATION DESIGN / OWNER REVIEW; NOT IMPLEMENTATION AUTHORIZATION  
**Branch:** `research/hosseini-ai-tool-contracts-20261220`  
**Scope:** WP2 canonical people/ownership/customer-request domain and WP3 bounded read contracts  
**Basis:** Owner-approved HOSSEINI AI architecture and v1 scope; current Master Handoff; candidate tool-contract proposal; remediation roadmap; static FastAPI source review.

## 1. Purpose and boundaries

This document reconciles the approved business-domain decisions with the inspected FastAPI prototype and defines a narrow, conceptual read-only contract for the first HOSSEINI AI capabilities.

The selected v1 capabilities remain:
1. Search and retrieve properties.
2. Search people (owners and customers).
3. Evaluate a property against a customer request and explain the evidence.

Property and Offer remain separate concepts. Offer read access is included only because transaction terms and prices belong to an Offer, not because Offer management is a separate AI capability.

**This is a contract/design document, not a database schema, ORM model, API implementation, migration, or authorization grant.** Candidate names and payloads below do not claim that corresponding endpoints currently exist. The FastAPI source archive remains a separate source lineage from this Flutter repository.

No real-data AI access is permitted until the existing authentication, server-side authorization, customer-share, audit, startup-safety, and operational gates are satisfied.

## 2. Canonical domain concepts

### 2.1 Person is the canonical human identity

There is one canonical Person identity for each real-world individual across the product. Role-specific screens are filtered views of this shared identity; they must not create duplicate address-book records.

A Person may hold multiple roles at the same time, including (as applicable):
- Customer
- Owner
- Representative/contact
- Guard/caretaker
- Other explicitly supported business roles

A role is a relationship or capability in a business context, not a reason to create a second Person. A Person can be linked to multiple properties, requests, offers, and activities without duplicating identity.

Identity matching rules:
- A phone number alone is never sufficient to merge two Person records.
- Shared phone numbers are valid and may belong to multiple distinct people.
- Preserve phone-number history; changing a primary number is an explicit action.
- Possible duplicates may be surfaced as candidates with evidence and uncertainty; never silently merge.
- Unknown identity/contact facts must remain unknown, not be inferred from a similar name or number.

### 2.2 Ownership is a separate relationship

A property has one or more ownership relationships connecting it to Person records. Ownership is not a Person role alone and is not equivalent to representation.

Conceptual relationship:
- Person — owns/holds share in — Property
- Person — represents/acts for — Person or ownership context, only when explicit authority is recorded

Ownership constraints already approved:
- Multiple owners per property are supported.
- One Person may own interests in multiple properties.
- Ownership share is optional and may be an approximate integer percentage.
- Never infer, auto-divide, normalize, or silently correct a share.
- A known total above 100% is invalid.
- A known total below 100% leaves an unknown remainder; do not allocate it.
- A missing share is unknown, not zero.
- Representation/agency does not make the representative an owner.

This document does not prescribe physical tables, keys, ORM relationships, or a migration strategy.

### 2.3 Customer is a Person role; CustomerRequest is a separate record

A customer is represented by a Person with a customer role. A CustomerRequest represents one distinct need/request from that Person.

- One customer may have multiple independent requests at the same time or over time.
- Each request has its own criteria, lifecycle, notes/provenance, and matching context.
- Do not collapse multiple needs into one mutable criteria object.
- A request is not the same thing as the customer's overall stage/status.
- A request may refer to sale or rent needs; the transaction type is explicit when known.
- Missing criteria remain unknown; they must not be filled from another request unless the source relationship and user intent explicitly justify it.

The exact request status vocabulary and lifecycle transitions remain open unless already specified elsewhere by a later Owner decision. Do not invent them here.

### 2.4 Property and Offer remain distinct

- Property describes the physical asset and its relatively stable facts.
- Offer describes a transaction opportunity/terms associated with a Property (for example, sale or rent).
- One Property may have multiple independent Offers.
- Price, deposit, rent, and transaction-specific terms must be attributed to the relevant Offer.
- Searching properties may return authorized, relevant Offer summaries, but must not silently treat legacy price fields on Property as authoritative transaction terms.
- Property lifecycle and Offer lifecycle remain separate.

### 2.5 Matching is evidence evaluation, not a score

- Required criteria determine eligibility.
- Optional preferences may support explanation or ordering only; they must not silently become hard exclusions.
- Each evaluated condition is `pass`, `fail`, or `unknown`.
- Unknown is not zero, false, absent, or a mismatch.
- No numeric score, fixed weights, popularity boost, or fixed rent/deposit conversion is allowed without a separate validated Owner decision.
- A matching result must identify the criteria evaluated, their outcome, and the supporting authorized source references.
- If a material criterion cannot be evaluated because data is unknown, say so explicitly.

## 3. Read-contract envelope shared by all tools

All contracts below are conceptual candidates. They must be implemented behind authenticated server services, never by granting the model direct ORM, database, SQL, shell, filesystem, or unrestricted HTTP access.

### 3.1 Server-resolved security context

The server—not the model or tool arguments—resolves:
- authenticated actor and current session;
- actor role and permissions;
- owner/staff scope;
- customer share capability and its allowed records/fields;
- expiry, activation, and revocation state;
- field-level visibility for the current request.

Never accept `actor_id`, `role`, `owner_id`, `customer_id`, `share_scope`, or permission claims from model-controlled arguments as proof of authorization. Record references supplied by a caller are lookup hints only; the server must re-authorize every referenced record and every linked record.

Authorization failure is fail-closed. A missing or ambiguous security context must not fall back to broader access.

### 3.2 Bounded input and pagination

Every list/search contract must:
- use a typed, allowlisted criteria object;
- reject unsupported fields/operators rather than accepting arbitrary query syntax;
- apply a documented maximum page size and bounded search window;
- use stable deterministic ordering and opaque continuation tokens where pagination is needed;
- avoid returning unbounded directories or full record dumps;
- validate ranges, enums, units, and currency before query execution.

The exact numeric page-size maximum and token format remain implementation decisions; do not invent them in the model prompt.

### 3.3 Value state, provenance, and freshness

For fields where completeness matters, responses must distinguish:
- known value;
- explicitly unknown/not supplied;
- not applicable, only when the domain explicitly establishes that state.

Do not infer these states from zero, empty strings, nulls, or legacy defaults without a validated mapping. Where the source cannot distinguish them, return an explicit unresolved/unknown state rather than a fabricated fact.

For decision-relevant values, include provenance metadata where available:
- source record/reference;
- source field or relationship;
- verification/completeness state;
- last-updated timestamp or freshness marker.

Do not expose internal database identifiers or unnecessary sensitive fields to the model. Use opaque references and the minimum fields needed for the task.

### 3.4 Common errors

The eventual service boundary should return typed, non-leaky outcomes such as:
- validation error (invalid enum/range/unit);
- clarification required (material ambiguity);
- not found or not visible (without confirming hidden record existence);
- forbidden (when disclosure itself is safe to state);
- page/token invalid or expired;
- stale/conflict requiring a fresh read;
- unavailable/internal error with a correlation reference.

Do not reveal whether a hidden record exists when the caller lacks permission to see it.

## 4. Candidate v1 read tools

These names describe a proposed allowlist, not existing FastAPI routes.

| Tool | Purpose | Key constraints |
|---|---|---|
| `properties.search` | Find eligible/filtered physical properties | Typed filters, bounded results, authorized property fields |
| `properties.get` | Retrieve one property | Re-authorize property and every linked record |
| `offers.search` | Find relevant transaction offers | Offer status/type/terms remain distinct from Property |
| `offers.get` | Retrieve one offer | Return only authorized offer and parent-property facts |
| `people.search` | Find owner/customer/person candidates | No phone-only identity merge; field minimization |
| `people.get` | Retrieve one Person | Role-specific sections and fields filtered by permission |
| `customer_requests.search` | Find authorized customer requests | Multiple independent requests per customer; customer scope enforced |
| `customer_requests.get` | Retrieve one request | Re-authorize Person, request, and linked context |
| `matching.evaluate` | Evaluate one Property/Offer against one CustomerRequest | Deterministic rules; pass/fail/unknown evidence; no numeric score |

No write tool is included. Follow-up, communication, and management tools remain future extensibility areas, not part of this v1 read allowlist.

## 5. Contract details

### 5.1 `properties.search`

**Candidate input**
- typed property criteria: category, location, physical attributes, and explicit required features;
- optional property-status filter where authorized;
- bounded page controls.

**Candidate output**
- opaque property reference;
- only permitted property facts;
- field value-state and provenance for decision-relevant facts;
- authorized linked Offer references/summaries only when requested and allowed;
- page continuation metadata and result count semantics.

Property search must not treat transaction price on the Property as authoritative when the price belongs to an Offer. Do not return owner contact details by default.

### 5.2 `properties.get`

Input is one opaque property reference. Output is the authorized property detail needed for the task, with field-level visibility, value-state, and provenance. Re-authorize each linked Offer and ownership relationship before returning it. A visible Property does not automatically make every linked Person or Offer visible.

### 5.3 `offers.search` and `offers.get`

Offer criteria and outputs keep sale/rent type, transaction price/terms, and Offer lifecycle separate from Property facts and Property lifecycle. Return parent-property facts only when independently authorized. Do not perform assumed rent/deposit conversion or synthesize missing terms.

### 5.4 `people.search`

**Candidate input**
- explicitly permitted search keys (for example, name or a permitted phone lookup);
- optional role filter;
- bounded pagination.

**Candidate output**
- opaque Person reference;
- distinguishing, permission-safe identity details;
- roles visible to the current actor;
- match ambiguity/duplicate warning where applicable;
- only contact fields permitted for the current purpose.

A phone lookup may return multiple candidate people. It must not merge them or assert that they are the same person. Customer-facing context must not receive an owner/staff-wide people directory.

### 5.5 `people.get`

Input is one opaque Person reference. Return only the Person identity and role-specific information permitted to the actor. Each role section is independently permission-checked. Ownership relationships and representation relationships must be returned as different relationship types. Contact history and phone history are not automatically exposed merely because a Person profile is visible.

### 5.6 `customer_requests.search` and `customer_requests.get`

Requests are independent records linked to a Person with a customer role. Search results must identify the specific request, not just the customer. Each request's criteria and unknown fields remain attached to that request. Server authorization must enforce the customer's own scope in a customer-facing session and Owner/Staff permissions in internal sessions.

### 5.7 `matching.evaluate`

**Candidate input**
- one authorized Property or Offer reference (depending on whether transaction terms are relevant);
- one authorized CustomerRequest reference.

**Candidate output**
- overall eligibility such as `eligible`, `not_eligible`, or `needs_review` (final vocabulary to be validated);
- per-condition `pass`, `fail`, or `unknown`;
- evidence references and concise factual explanations;
- missing/unknown criteria;
- explicit indication that no numeric score was calculated.

Both sides and all linked facts must be re-authorized server-side. The model cannot provide facts or permissions to fill missing data. Optional preferences may be described separately and must not silently change eligibility.

## 6. Persian criteria normalization boundary

A future parser may propose typed criteria from Persian text, but deterministic validation must run before any search tool:
- Persian/Arabic digits normalized without losing the original phrase;
- Toman amounts and units explicitly parsed and range-checked;
- approved Tehran location aliases normalized only when unambiguous;
- property category, transaction type, and Property/Offer distinction preserved;
- required criteria kept separate from optional preferences;
- ambiguous or malformed ranges trigger clarification rather than guessed correction.

Each parsed criterion should retain the user's original phrase and whether it was explicit, safely normalized from a controlled alias, or unresolved. This document does not authorize creation of a parser or define confidence thresholds.

## 7. Reconciliation against current FastAPI source

The static review of the uploaded archive found:
- Property and Offer models already exist as separate concepts; this is a useful starting point.
- The current Client model is not a canonical Person model and stores only one criteria set.
- Owner name/phone are embedded on Property; no canonical Person/Owner or ownership-association model was found.
- Inspected list endpoints lacked bounded pagination.
- The inspected route layer showed no visible authenticated actor, authorization, or customer-share enforcement.
- Several defaults do not reliably distinguish unknown from actual zero/empty values.
- Existing matching calculates numeric scores and uses a default rent/deposit multiplier of 30.0; it conflicts with the approved matching semantics.
- Physical DELETE routes and import-time `Base.metadata.create_all` are separate critical safety blockers recorded in the audit and roadmap.

Therefore these contracts cannot be mapped directly onto the current routes as a production AI interface. They require a separate source-target decision and separately approved implementation work.

## 8. Open decisions — intentionally not guessed

1. Exact Person role vocabulary beyond the already established examples.
2. Exact CustomerRequest lifecycle/status transitions and archive behavior.
3. Which Person/contact fields are visible to each Owner, Staff, and customer capability.
4. Whether a matching input should target a Property, an Offer, or both for each request type; the rule must preserve transaction-term correctness.
5. Exact page-size maximum, cursor design, sort allowlist, and freshness semantics.
6. Exact value-state vocabulary and provenance fields supported by the eventual source.
7. Clarification thresholds and Persian location/amount alias dictionary.
8. Final matching overall outcome vocabulary and treatment of optional preference ordering.

These are not blockers to documenting the conceptual boundary; they are blockers to finalizing implementation schemas and API behavior.

## 9. Verification and prohibited actions

This document is documentation-only. It does not authorize or claim:
- source-code, FastAPI, backend, API, ORM, database, schema, or migration changes;
- opening/querying the protected reference database or backup;
- running app imports/startup, migrations, tests, seeds, or application commands;
- creating synthetic fixtures, parser code, or an executable evaluator;
- selecting/connecting a provider or transferring real business data;
- changing secrets, dependencies, configuration, or infrastructure;
- building APK/IPA, merging, releasing, or deploying.

The next implementation package must be separately scoped and explicitly approved by the Owner, with source revision and rollback/safety checks documented first.
