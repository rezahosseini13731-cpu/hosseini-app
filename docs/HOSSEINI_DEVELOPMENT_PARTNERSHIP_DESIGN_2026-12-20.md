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

## 7. Documents, revisions, and audit

- Attach the signed agreement, annexes, approved plans, allocation schedules, permits, official correspondence, handover records, and change orders as protected document references.
- Mark document status clearly: draft, under review, signed/executed, superseded, or cancelled (proposed vocabulary).
- Record who uploaded or changed each item and when.
- Preserve prior agreement versions and allocation schedules. A new version must not erase the old one.
- Record party approvals/signatures only when supported by a captured evidence process; a typed name or file upload alone must not be represented as verified digital signature.
- Access to contracts and personal/financial documents must be restricted by server-side authorization and audited. Customer-facing property sharing must not expose partnership documents unless separately and explicitly granted.

## 8. Proposed lifecycle (requires Owner approval)

A possible operational lifecycle is:
1. `پیش‌نویس` — file started; incomplete details allowed.
2. `در حال مذاکره` — parties/terms being discussed; not yet executed.
3. `در انتظار امضا` — final draft awaiting required signatures.
4. `فعال` — agreement execution/effective conditions have been verified by an authorized user.
5. `در حال اجرا` — construction/project work underway.
6. `آماده تحویل` — contractual delivery conditions are being checked.
7. `تحویل‌شده` — delivery recorded with date and evidence.
8. `متوقف` — project paused under a recorded reason.
9. `فسخ‌شده / خاتمه‌یافته` — agreement ended; exact distinctions and authority require legal/business review.
10. `تکمیل‌شده` — project obligations recorded as complete.

This is a proposal, not an approved status enum. A draft, negotiation, or unsigned agreement must never be presented as an active executed contract. “Completed” should not erase the project's history or make the original Property disappear.

## 9. Suggested user workflow

1. Open an existing Property file.
2. Choose **«ایجاد پرونده مشارکت در ساخت»**.
3. Review the current registered owners and select the owner-side parties.
4. Add/select the developer party and any separately authorized representatives.
5. Enter agreement summary, dates, and allocation basis.
6. Enter owner-side and developer-side allocations; add per-owner split only when agreed.
7. Add detailed unit/area schedule if the contract includes one.
8. Record obligations, milestones, and delivery terms.
9. Attach draft/signed agreement and annexes, clearly marking their status.
10. Review missing or inconsistent terms and save as draft.
11. Only an authorized Owner action may mark the agreement executed/active, subject to the final authority and evidence policy.

The file should be reachable from the Property detail screen through a distinct “مشارکت در ساخت” section. It should not appear as an ordinary sale/rent offer and must not alter PropertyOwnership.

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

## 12. Initial scope recommendation

For a first usable version, prioritize:
1. Link the partnership file to one existing Property.
2. Select one or more existing owner Persons.
3. Record the developer party as either an existing Person or an Organization/company record, according to the real contracting party.
4. Record agreement date, current proposed status, allocation basis, and owner-side/developer-side share.
5. Record each owner's split within the owner side when explicitly agreed.
6. Add notes/obligations and target delivery date.
7. Attach agreement and annex documents with clear draft/signed status.
8. Preserve changes and audit history.

Defer detailed construction accounting, contractor procurement, progress billing, automated legal interpretation, automatic unit/property generation, and title transfer automation.

## 13. Owner decisions still needed

1. Can one Property have multiple concurrent DevelopmentPartnership files, or only sequential projects?
2. **DECIDED:** The developer party may be either a Person or an Organization/company.
3. Can there be multiple developers/co-developers in the initial version?
4. Confirm the customary percentage split's exact contractual denominator/definition and how exceptions are recorded; when is a detailed unit/area schedule required?
5. Is a percentage summary plus attached signed allocation schedule sufficient initially, or must the app support unit-by-unit allocation entry from day one?
6. How should the system record multiple owners' split of the owner-side entitlement?
7. Which obligation categories and milestone fields are essential for the first release?
8. Which lifecycle statuses and transitions should be approved?
9. What evidence is required before marking an agreement signed/executed or recording handover?
10. The initial feature records only the agreed بلاعوض amount. If payment tracking is ever needed, it must be a separately approved finance scope.

12. How should the developer party be represented? **DECIDED:** either a Person or an Organization/company, depending on the contracting party.
13. How are original owners of a redevelopment/ مشارکت property registered? **EXISTING CANONICAL RULE:** register each owner as a Person and link each to the original Property through `PropertyOwnership`; the partnership file selects from those existing relationships and does not create duplicate owner records.
11. How should post-construction units and verified title transfers connect to Property and PropertyOwnership?

## 14. MVP data-capture boundary — next design stage

The next design stage should convert the agreed business concepts into a minimal field-by-field capture specification, without producing database tables or API schemas yet. Current confirmed capture groups are:

1. **Property link:** select the existing Property record; do not duplicate its title/ownership data.
2. **Parties:** select the original owner-side Persons already related to the Property through the canonical `PropertyOwnership` relationship; select the developer as either a Person or an Organization/company.
3. **Percentage agreement:** record the owner-side percentage and developer-side percentage as agreed for the completed project; preserve the agreement wording/basis in notes or attachment. Do not default the percentages.
4. **Owner-side split:** record each participating owner's allocation only when the parties have explicitly agreed it; no equal split or title-share inference.
5. **بلاعوض:** one agreed total amount only; no payment ledger or installment workflow.
6. **Key agreement information:** agreement date, current negotiation/execution status (exact lifecycle still OPEN), target delivery date if agreed.
7. **Custom terms and documents:** free-form negotiated conditions plus agreement/annex attachments with draft vs signed/executed distinction.
8. **Project tracking:** obligations and milestones should be minimal, configurable, and based on actual agreement terms; the exact first-release catalogue remains OPEN.

This is a capture-scope draft only. Exact field types, requiredness, validation, lifecycle, authorization, API and database design require later approval.

## 15. Explicit non-goals and status

- This document is a product/domain design proposal, not legal advice or a contract template.
- It does not claim that any example percentage or clause is legally sufficient.
- No database tables, ORM models, API endpoints, UI code, or migration instructions are approved here.
- No real partnership/customer/property data is included.
- No backend, database, backup, migration, workflow, secret, APK/IPA, release, deployment, merge, or PR was changed or executed.
- All lifecycle, party, allocation, and evidence details remain proposals until the Owner explicitly approves them.

**Next step:** Continue with allocation basis and whether unit-by-unit allocation is required in the first version. Developer party type and original-owner registration follow the decisions recorded above.
