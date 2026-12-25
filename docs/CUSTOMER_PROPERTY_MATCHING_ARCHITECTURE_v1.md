# HOSSEINI — Customer / Property Matching Architecture v1

**Decision date:** 2026-12-25  
**Status:** Owner-approved product and architecture direction; detailed implementation contracts remain proposed.  
**Scope:** Documentation only. This is not a database schema, API contract, migration plan, or authorization to implement matching or connect real customer/property data.

## 1. Owner decisions

The Owner approved the following behavior:

1. One customer may have multiple independent active requests at the same time.
2. Requests may differ in transaction type, property category, location, budget, size, purpose, timing, and other already-approved need fields.
3. Matching is a core HOSSEINI application capability. It does not depend on the GitHub AI Agent or an external LLM.
4. Matching results are navigable in both directions:
   - Property file → customers whose needs match an offer on this property.
   - Customer profile → properties/offers matching each of that customer's needs.
5. A match is an explainable eligibility result, not evidence of customer interest, a sent link, a negotiation, or a confirmed visit.

The existing canonical domain draft already models `CustomerNeed` as a child of `CustomerProfile` and explicitly allows one person to have multiple needs. This document makes the matching behavior and the two-way product experience explicit.

## 2. Canonical entity boundaries

Keep these concepts separate:

- **Person:** one canonical real-world identity. A person can hold multiple roles.
- **CustomerProfile:** customer-specific workflow data attached to the canonical person.
- **CustomerNeed:** one distinct search intent. A customer may have zero or many needs; more than one may be active concurrently. Do not overwrite one need when another is added.
- **Property:** one physical property file.
- **Offer:** one independent sale/rent offer attached to a property. A property may have multiple offers with different transaction terms and lifecycle states.
- **MatchCandidate / MatchReview:** the relationship and evaluation result between one CustomerNeed and one eligible Offer (with its parent Property context).

Conceptual relationship:

```text
Person
  └── CustomerProfile
        └── CustomerNeed (0..N; multiple active needs allowed)

Property (one physical file)
  └── Offer (0..N; independent sale/rent terms and status)

MatchCandidate
  ├── CustomerNeed
  ├── Offer
  └── Property (through Offer)
```

A candidate is evaluated against an **Offer**, not only against the physical Property, because transaction type, price, rent/deposit terms and offer availability belong to the offer. The UI may group multiple matching offers under one physical property card; it must not duplicate the property record.

## 3. Two-way navigation and presentation

### 3.1 Property detail

Add a section titled **«مشتریان منطبق با این فایل»**.

Each result should identify:
- customer name and canonical Person reference;
- the specific CustomerNeed that matched (short summary, such as خرید دفتر در ونک);
- the matched offer type (خرید / اجاره) where relevant;
- outcome: منطبق or نیازمند بررسی;
- a concise explanation of passed and unknown required criteria.

Selecting the customer opens the canonical customer/person profile. If the same customer has multiple matching needs, group the customer once and show each matching need separately beneath it; do not hide which request produced the result.

### 3.2 Customer profile

Each CustomerNeed card should have its own section/action titled **«املاک منطبق با این درخواست»**. The customer profile may also provide a combined view titled **«املاک منطبق با درخواست‌های مشتری»**.

Each result identifies:
- the physical property file and its summary;
- the exact matched offer (sale/rent and relevant offer terms);
- the specific CustomerNeed that produced the match;
- outcome and concise explanation.

Selecting a result opens the canonical Property detail. If two needs match different offers on the same property, group the property visually but retain both need/offer relationships.

### 3.3 Navigation invariants

- Customer names always resolve to the one canonical Person profile; never create a second customer identity for a matching result.
- Property results always resolve to the one canonical physical Property file.
- A match list is a navigational view of canonical records, not a copied property/customer record.
- Opening a match does not create a FollowUp, negotiation, visit, customer interest event, or share link.

## 4. Matching eligibility rules

Use one shared, deterministic matching domain service for both screens. Do not implement separate customer-to-property and property-to-customer algorithms.

For each CustomerNeed × Offer candidate:

1. Evaluate all applicable **required criteria**.
2. If any known required criterion fails, outcome is **NOT_MATCHED / نامنطبق**.
3. If no required criterion fails, but one or more required values are unknown or unverified, outcome is **REVIEW_REQUIRED / نیازمند بررسی**.
4. If every required criterion is known and passes, outcome is **MATCHED / منطبق**.
5. Optional preferences may order or explain eligible results; they must never override a failed required criterion or convert an unknown required value into a pass.

Additional rules:
- Unknown is not zero, false, absent, or a match.
- Do not invent a numeric match score or percentage.
- Do not invent or apply a fixed rent/deposit conversion ratio.
- Do not infer missing property, offer, or customer data.
- Keep need status, customer stage, property status, offer status, match outcome, follow-up status, and visit-confirmation status independent.
- Inactive/archived needs are not used for active matching.
- Paused/archived/unavailable offers are excluded from active suggestions. Do not change their status merely because time passes.
- Property status and Offer status must both be considered; an active property does not make an archived offer available.
- Currency remains Toman. UI dates remain Jalali; persisted timestamps, when a future server contract exists, remain UTC with Asia/Tehran business-time interpretation.

## 5. Result evidence and freshness

A match result must be explainable. The future result record should retain or be able to reproduce:

- stable identifiers for CustomerNeed, Offer, Property and Person;
- outcome (matched / review required / not matched);
- required criteria that passed, failed, or remain unknown;
- optional preferences that are compatible or not evidenced;
- a short human-readable explanation;
- evaluation timestamp;
- versions or update markers for the need and offer/property inputs used in the evaluation.

Re-evaluate only affected candidates when relevant data changes:
- a CustomerNeed change affects that need's candidate set;
- an Offer change affects candidates for that offer;
- a Property field change affects candidates for its offers where that field is used;
- an unrelated person's or property's edit must not trigger a full-system recomputation.

A result based on older input versions must be marked stale or refreshed before it is presented as current. Exact persistence, version format, and refresh strategy remain technical design work.

## 6. Separation from Follow-ups and the AI Agent

Matching is a core application/domain capability and should be deterministic, testable, and available without an LLM or GitHub Agent.

The GitHub AI Agent remains a separate development tool for bounded repository tasks (sandbox edits, tests, reports and PR proposals). It is not the runtime matching engine and must not decide eligibility using free-form model judgment.

A match does not automatically:
- contact a customer;
- send a property link;
- create a follow-up;
- arrange or confirm a visit;
- mark a customer as interested;
- change a customer stage or property/offer status.

Any such action follows its own workflow and approval boundary.

## 7. Current implementation evidence and gaps

At the reviewed source snapshot:
- `lib/app/screens/customer_flows.dart` already contains a `CustomerNeed` model and supports adding/removing multiple needs on one customer profile.
- That customer workflow is prototype/in-memory state; it is not durable across process restarts.
- No complete shared matching engine or two-way match-result UI was verified in the reviewed Flutter source.
- The canonical domain draft already identifies `MatchReview / MatchCandidate` as a future matching boundary.
- The app repository's `AGENTS.md` prohibits connecting real customer/property data while the app remains an early prototype without encrypted persistence, production authentication/authorization, server authority, controlled sync, and conflict resolution.

Therefore this document records the approved product direction and proposed architecture only. It does not claim matching is implemented.

## 8. Required tests before implementation can be accepted

At minimum, automated tests must cover:

1. One customer with multiple active needs having different transaction types and criteria.
2. A candidate where every required criterion passes → matched.
3. A known required mismatch → not matched.
4. An unknown required value with no known failure → review required.
5. Unknown optional preference does not block a match.
6. Optional preferences do not rescue a failed required criterion.
7. One property with independent sale and rent offers; each offer is evaluated separately.
8. An archived/paused offer does not appear as an active suggestion.
9. Multiple needs from one customer are grouped without losing the source need identity.
10. A property or customer need edit refreshes only affected candidates.
11. Both navigation directions open the canonical customer/property record.
12. A match alone does not create a follow-up, visit, sent-link event, or customer-interest event.

Real-device Android and iOS checks are also required for the final presentation and navigation.

## 9. Implementation and approval boundary

Before implementation, derive a focused technical design for the deterministic matching service, typed criterion definitions, candidate lifecycle, query/index strategy, and API contract. Reconcile it with the canonical domain contract and existing approved customer field catalogue.

Do not:
- modify `hosseini_ai.db`, its backup, or any migration;
- invent new customer fields or reopen the frozen customer field catalogue;
- connect real customer/property data to the current prototype;
- add an LLM-based numeric score;
- implement backend, API, database, persistence, or sync changes under this documentation approval;
- merge, build an APK, release, or deploy without the separately required approval.

**Next stage:** review this architecture document, then prepare a small implementation plan and test matrix. Source-code implementation requires its own explicit authorization.
