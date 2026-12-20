# HOSSEINI REAL ESTATE — Development Partnership (مشارکت در ساخت) Design Proposal

**Document status:** PROPOSAL — for Owner review; not an approved legal template, API contract, database schema, or implementation authorization.  
**Prepared:** 2026-12-20  
**Target branch:** `docs/development-partnership-design-20261220`  
**Related domain draft:** `docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md`

## 1. Purpose and core decision

HOSSEINI needs a dedicated file for a real-estate development partnership in which one or more existing property owners make a land/property available for redevelopment and one or more developers undertake construction or financing in return for an agreed share of the completed outcome.

This is a **Development Partnership project/agreement**, not:
- a new ownership share in the original property;
- a representation/agency relationship;
- a property contact;
- a normal sale/rent Offer;
- a generic note that someone is “interested in participating”.

The partnership file must link to the original Property record while keeping original title ownership and contractual rights in the future project strictly separate.

The Owner clarified that negotiated percentage allocation is the customary primary commercial arrangement and generally favors the original owner side. The 60% owner-side / 40% developer-side example is illustrative only, not a default, recommendation, guaranteed market rule, or legal rule. A separate negotiated بلاعوض payment from developer to owner(s) may also be part of the deal.

## 2. Domain boundary and relationship map

Conceptual model (not a table design):

```text
Property (existing land/building)
  ├── PropertyOwnership ── existing owner Person(s)
  └── DevelopmentPartnership (one project/agreement file)
        ├── Owner-side party/parties ── existing Person(s)
        ├── Developer-side party/parties ── Person or Organization (OPEN)
        ├── AllocationPlan
        │     ├── Owner-side entitlement
        │     ├── Developer-side entitlement
        │     └── Unit/area/value allocations (as agreed)
        ├── Obligations and responsibilities
        ├── Milestones and delivery terms
        ├── Project documents and revisions
        └── Project events / audit history
```

One Property may have more than one partnership over its lifetime (for example, a later project after a prior agreement is terminated or completed). Whether concurrent agreements are allowed, and under what safeguards, remains an Owner decision. The system must warn about an existing active partnership before a second one is created; it must not silently overwrite or merge projects.

## 3. Parties: original owners and developer side

### 3.1 Owner side

- Select one or more existing canonical Person records already linked to the Property through `PropertyOwnership`.
- Show the current ownership relationships as context, but do not assume they define the contractual distribution of the owner-side entitlement.
- Record each owner's participation in this specific agreement separately.
- If the agreement allocates a combined owner-side 60%, the division of that 60% among two or more owners must be explicitly entered when known. Do not divide equally, copy title shares, or infer missing percentages.
- Allow a party's contractual share/distribution to remain “unknown/not yet recorded” while the draft is incomplete.

### 3.2 Developer side

- The developer must be a party in the partnership record, not added as an original property owner merely because of this agreement.
- Whether a developer is represented by a Person or a separate Organization record is OPEN.
- Multiple developers, joint ventures, contractors, financiers, and subcontractors may have different legal/commercial roles. Do not collapse all of them into “developer”; the initial release may limit the main developer party count after Owner approval.
- A contractor or financier is not automatically a developer-side beneficiary. Record their role and entitlement only if the agreement says so.

### 3.3 Identity and authority

- Reuse canonical Person identity; do not create duplicate people just for the partnership.
- A representative signing or negotiating for a party is not the party itself. Link the representative separately and record the scope/evidence of authority.
- A person being a property owner does not automatically mean they approved or signed this partnership.
- Party participation, consent, signature, and legal authority are separate facts.

## 4. Agreement terms and allocation plan

### 4.1 Percentage allocation — the customary primary arrangement

The Owner clarified that the customary commercial arrangement is a negotiated percentage split of the completed project's agreed outcome, generally favoring the original owner side. For example, an agreement might allocate 60% to the original owner side and 40% to the developer side. This is an example only: the app must not hard-code 60/40, present it as a guaranteed market rule, or recommend a ratio without project-specific evidence.

The partnership file should therefore make the percentage allocation the primary summary:
- owner-side percentage;
- developer-side percentage;
- confirmation that the percentages refer to the parties' agreed share of the completed project/outcome;
- allocation notes or attached agreement clause defining precisely what is included/excluded.

Where the contract specifies unit-by-unit or area-by-area entitlements, the file should also support a detailed allocation schedule (units, floors, areas, parking, storage, or other entitlements). Do not assume the percentage automatically means a specific number of units or a specific floor-area measure unless the agreement says so.

### 4.2 بلاعوض — amount-only record

The Owner decided that the initial HOSSEINI workflow only needs to record the **agreed total بلاعوض amount** as a monetary term in the partnership file.

- Store the agreed amount and currency/unit (Toman, consistent with the product's money convention).
- Do not build installment schedules, due-date reminders, paid/unpaid ledgers, outstanding-balance calculations, receipt management, or payment reconciliation into this partnership feature.
- Do not automatically deduct the amount from either party's percentage allocation.
- If the agreement's wording or treatment is unusual, preserve the explanation in the custom terms/contract attachment rather than inventing payment logic.

This is a deliberate scope boundary, not a claim that the real-world payment has no schedule or legal conditions.

### 4.3 Detailed schedule and validation

The percentage summary and detailed schedule are related but distinct. Validate their consistency only where the agreement defines a comparable relationship. If the agreement allocates named units, prevent accidental duplicate assignment unless shared entitlement is explicitly recorded. If it defines areas, preserve the stated measurement unit and method.

For a common percentage whole, validate the total against the agreed 100% (or another explicitly stated total); show missing remainder as incomplete and never auto-normalize. The owner-side percentage must remain distinct from the split among individual original owners. Unknown values stay unknown.

If the agreement uses an unusual alternative basis (such as monetary value or a separately negotiated entitlement), record that basis explicitly rather than forcing it into the customary percentage model.

### 4.4 Validation principles

- Store the agreed values as entered, with precision and units explicitly defined in the later technical contract.
- If the chosen basis is a percentage of one common whole, validate the total against 100% (or the explicitly declared total) and show any missing remainder as incomplete; never auto-normalize.
- If allocation is unit-based, prevent the same unit from being assigned twice within the same schedule unless the agreement explicitly allows shared allocation and records the split.
- If allocation is area-based, retain the exact area unit and distinguish net/gross or other measurement basis where relevant.
- If the parties have not agreed or supplied a value, show “تعیین‌نشده/نامشخص”; never insert 50/50 or another default.
- Keep owner-side allocation distinct from each owner's distribution within that side.
- Changes to an allocation after agreement execution require a dated revision/change record and appropriate approval evidence; do not overwrite the old value.

### 4.5 Units and common areas

The detailed schedule may eventually need:
- unit identifier / floor / building block;
- unit type and area;
- beneficiary party;
- percentage or shared entitlement;
- parking and storage identifiers;
- common-area treatment;
- status (proposed, agreed, changed, delivered).

Whether these are structured fields or attached schedule documents is OPEN. Avoid premature unit modelling until the Owner confirms the real workflow and the agreement formats used in the office.

## 5. Obligations, costs, and responsibilities

Most commercial and construction conditions are negotiated case by case. The app should provide a small set of useful structured fields for comparison and reminders, while allowing agreement-specific clauses, exceptions, and custom terms to be recorded as notes and attached contract documents. Do not force every deal into a rigid standard template or infer customary obligations.

The file should provide structured headings plus source documents for obligations. Candidate categories:
- land/property handover and access;
- permits, design, engineering and approvals;
- demolition and site preparation;
- construction scope, materials, workmanship and quality;
- financing and payment responsibility;
- taxes, fees, insurance and utility connections;
- temporary accommodation or compensation, if agreed;
- change orders, extra costs and cost overruns;
- inspection, defect correction and warranties;
- delivery, handover and document transfer.

For each obligation, a future field design may capture: responsible party, description, due date/milestone, evidence/document, completion state, and change history.

Do not infer that the developer pays every cost or that owners have no obligations. The signed agreement controls; the app records what the parties actually agreed.

A cost ledger, invoices, payment tracking, penalties, and financial settlement are potentially valuable but should be a separate later scope. Do not turn the initial partnership file into a full construction accounting system without Owner approval.

## 6. Schedule, milestones, and delivery

The file should be able to record, when present in the agreement:
- agreement date and effective date;
- property/site handover date;
- permit/design milestones;
- construction start date;
- agreed progress milestones;
- target completion date;
- inspection / snagging period;
- unit allocation finalization;
- handover and delivery date;
- post-delivery obligations or warranty period.

Each milestone should distinguish:
- planned date;
- actual date;
- responsible party;
- state (not started / in progress / completed / delayed / cancelled — proposed vocabulary);
- evidence or note.

A target date is not a guaranteed completion date. Late or missing milestones must be visible without silently changing the contract's original dates.

## 7. Agreement document

- Allow an optional agreement/document attachment and optional notes in the first version.
- Do not build document-signature verification, complex version control, annex workflows, or approval routing in this increment.
- Protect attached agreements as sensitive business documents; customer-facing sharing must not expose them.

## 8. Status

A detailed partnership lifecycle is not part of this first-version scope. Do not introduce a large status list now. The exact record-status behavior can follow the existing app-wide draft/archive conventions when the wider domain design reaches that stage.

## 9. Simple user workflow

1. Open an existing Property file for the run-down property.
2. Choose «ثبت مشارکت در ساخت».
3. Select the participating original owner(s) from the owners already registered on that Property.
4. Select/register the developer as a Person or Organization/company.
5. Enter the owner-side and developer-side agreed percentages.
6. If applicable, enter the single total بلاعوض amount.
7. Optionally add notes or attach the agreement document.
8. Save the partnership record linked to the original Property.

The partnership record is separate from the property's legal ownership and from ordinary sale/rent Offers.

## 10. Relationship with property and post-completion records

- The original Property record remains the source for the pre-development asset and its existing ownership relationships.
- The DevelopmentPartnership file records the contractual project and the allocation promised under it.
- After construction, the resulting units/building may require new Property records or a parent/child property structure. This is a separate domain decision; do not automatically create units as new Properties or transfer ownership based only on the partnership allocation.
- Actual legal title transfer/registration after completion is a separate verified event and must update ownership only through an authorized, evidence-backed process.
- A completed partnership does not imply every promised unit was delivered or legally transferred.

## 11. Security and operational guardrails

- Partnership contracts, identity documents, financial terms, and signatures are sensitive.
- Apply least-privilege access and server-side authorization; hiding a UI control is not sufficient.
- AI may summarize or extract draft terms into a proposed structured form, but extracted data must be marked unverified and reviewed by an authorized human.
- AI must not invent missing percentages, allocate units, interpret ambiguous legal clauses as settled facts, approve/sign agreements, or change legal ownership.
- Any high-impact action (mark executed, amend allocation, terminate, record delivery, transfer ownership) requires an explicit Owner approval gate.
- Maintain immutable server-side audit events for changes, approvals, and document access as required by the approved security policy.
- Offline edits must use conflict-aware sync; concurrent edits to allocation, parties, or contract status must never silently overwrite one another.

## 12. First-version scope — intentionally simple

The first version should support only the core business record for a development partnership:

1. **Property:** link one existing Property record for the run-down property. Do not duplicate its details.
2. **Original owners:** select the relevant existing owner Persons already linked to the Property through `PropertyOwnership`. Do not create duplicate people or infer missing owners/shares.
3. **Developer:** select or register the contracting party as either a Person or an Organization/company.
4. **Agreed percentage:** record the owner-side percentage and developer-side percentage exactly as agreed. Do not prefill a customary ratio or calculate unit/area/value allocations from these percentages.
5. **بلاعوض:** optionally record the single agreed total amount in Toman. No installments, payment status, receipts, or balance tracking.
6. **Agreement details:** optional free-text notes and an optional agreement/document attachment.

The percentage is a summary of the parties' agreement only. Until a later approved design defines its basis, the app must not interpret it as a specific number of units, square meters, or monetary value. The split among multiple original owners is also deferred; it must not be guessed.

## 13. Deferred details — not required to move forward now

Keep these out of the first-version design unless a concrete workflow later requires them:

- detailed allocation by units, area, value, floors, parking, or storage;
- splitting the owner-side entitlement among multiple owners;
- multiple developers or co-developers;
- construction obligations, cost categories, contractor management, and progress accounting;
- milestones, delivery schedules, delay handling, and handover checklists;
- detailed lifecycle/status transitions and legal execution rules;
- automatic creation of post-construction units or title transfers;
- payment tracking for بلاعوض.

These are deliberately deferred, not silently decided.

## 14. Simple user workflow

1. Open the existing run-down Property record.
2. Choose «ثبت مشارکت در ساخت».
3. Select the participating original owner(s) from that property's registered owners.
4. Select/register the developer as a Person or Organization/company.
5. Enter the two agreed percentages.
6. If applicable, enter the total بلاعوض amount.
7. Add optional notes or attach the agreement.
8. Save the partnership record linked to the original Property.

The partnership record is separate from the property's legal ownership and from ordinary sale/rent Offers.

## 15. Status and authorization boundary

This document records the Owner-approved business scope for the next design increment. It is not a database schema, API contract, legal agreement template, or implementation authorization.

No Flutter/UI code, FastAPI/backend code, API endpoint, database/schema/migration, workflow, secret, APK/IPA, release, deployment, merge, or PR change is authorized by this document.

**Next step:** Keep this simple scope as the working product definition. Do not reopen deferred details unless they block a specific design or implementation decision.
