# HOSSEINI AI Property Search — Feature Extraction & Integration Plan

**Document ID:** HRE-AI-SEARCH-001  
**Status:** Technical plan for owner review — NOT implementation authorization  
**Prepared:** 2026-12-20  
**Target repository:** rezahosseini13731-cpu/hosseini-app  
**Plan branch:** docs/ai-property-search-plan-20261220  
**Base snapshot:** work/offer-archive-followup-20261220 at b75b5897bb352324201e03fb7a31863ae9208a4b  
**Reference project:** AleksNeStu/ai-real-estate-assistant  
**Reference commit inspected:** 0e232c0a72c27cef2733ec151bb42c4189db2a2b (tag v5.13.0; tag is unsigned)

> This document is a design and extraction plan only. No application source, backend, database, migration, workflow, secret, production setting, APK, or deployment is changed or authorized by this document.

---

## 1. Executive decision

**Decision: selectively adapt the reference project's query-understanding and search ideas; do not install or copy its full application.**

The reference repository contains useful real-estate search components, including structured query parsing, multilingual keyword classification, hybrid/vector-search infrastructure, and a recommendation engine. However, it is built as a separate application with its own API, data model, authentication, persistence, frontend, and assumptions about currencies and markets.

HOSSEINI must retain its own domain model, authoritative database, authorization rules, audit controls, and matching semantics. The AI layer must call narrow, server-validated business tools; it must never receive unrestricted database credentials or generate executable SQL.

### Recommended first deliverable

Build and validate a **deterministic Persian property-request parser plus a read-only property-search tool contract**. Start with exact structured filtering against the authoritative HOSSEINI data source. Add semantic retrieval only if measured tests show that it improves recall without weakening required filters.

Do not begin with a free-form autonomous agent, ChromaDB migration, a second database, or a score-based recommender.

---

## 2. What was inspected

### 2.1 HOSSEINI GitHub repository snapshot

Repository: https://github.com/rezahosseini13731-cpu/hosseini-app

The current candidate working branch was inspected at:

- Branch: work/offer-archive-followup-20261220
- Head: b75b5897bb352324201e03fb7a31863ae9208a4b
- Flutter source tree: 85 entries at inspection time.

Relevant files inspected:

- README.md
- AGENTS.md
- docs/PROJECT_MASTER_HANDOFF.md
- docs/DEVELOPMENT_ROADMAP.md
- docs/SOURCE_READINESS.md
- docs/V3_IMPLEMENTATION_SCOPE.md
- docs/SECURITY_ARCHITECTURE_AND_THREAT_MODEL.md
- docs/READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md
- lib/app/screens/record_flows.dart
- test/matching_test.dart
- pubspec.yaml
- GitHub Actions CI and APK workflows.

**Important repository limitation:** the inspected GitHub working branch contains the Flutter app, tests, documentation and workflows, but no FastAPI backend source, backend API contract, database schema/migrations, or production database. The repository's own AGENTS.md and README.md explicitly say the FastAPI backend is not present in this repository. Therefore this plan does not assume or invent backend endpoints or schema.

The Flutter code currently contains prototype/in-memory record types such as PropertyRecord, OfferRecord, PersonRecord, and an existing matching test helper. The current source-readiness documentation says the app is not approved for real customer/property data. This plan preserves that restriction.

### 2.2 Reference project

Repository: https://github.com/AleksNeStu/ai-real-estate-assistant

Pinned inspected commit:

0e232c0a72c27cef2733ec151bb42c4189db2a2b

The Git tag v5.13.0 points to this commit, but GitHub reports the tag signature as unsigned/unverified. Use the commit SHA as the inspection reference; do not treat the tag as a signed provenance guarantee.

Files inspected in the reference repository:

- apps/api/agents/search_criteria.py
- apps/api/agents/query_analyzer/keywords.py
- apps/api/agents/recommendation_engine.py
- apps/api/pyproject.toml
- SECURITY.md
- docs/security/SECURITY.md
- docs/database/database.md

The root LICENSE at the inspected commit is MIT. Any code reuse must preserve the copyright and license notice and must separately review dependency and asset licenses. The MIT license does not certify security or correctness.

---

## 3. Reference feature assessment

| Reference capability | HOSSEINI decision | Reason |
|---|---|---|
| Structured natural-language query parsing | Adapt and rewrite | Useful approach; current vocabulary and assumptions do not support Persian/Tehran/Toman correctly |
| Keyword/intent classification | Adapt selectively | Separate intent detection from trusted filter construction |
| Known-location catalogue matching | Adapt | Useful for detecting unknown neighborhoods instead of silently substituting another location |
| Hybrid semantic + keyword retrieval | Defer | Exact structured search should be the first authoritative retrieval path |
| ChromaDB/vector store | Do not add in phase 1 | Adds another data system and synchronization/index-freshness problem before need is proven |
| Fixed-weight recommendation engine | Reject | Conflicts with HOSSEINI's approved matching rules |
| Buyer preference/history memory | Redesign later | Requires canonical identity, consent/context boundaries, data minimization and backend authorization |
| Reference project's API/auth/database/frontend | Do not transplant | Would duplicate HOSSEINI's product architecture and create conflicting sources of truth |

### 3.1 Query parser

The reference parser in apps/api/agents/search_criteria.py extracts fields such as location, price range, room count, property type and sale/rent intent. It also distinguishes a location absent from its catalogue rather than always selecting a fallback.

This is the most useful code-design reference. It is not ready to copy unchanged:

- Price patterns and currency assumptions are designed for other markets.
- The parser's purchase/rent heuristic includes a fixed purchase-budget floor.
- Location aliases and known-city vocabulary are not the Tehran neighborhood catalogue.
- Persian digits, Arabic digits, Persian spelling variants, half-spaces, colloquial property terms, and Toman/Rial ambiguity need explicit handling.
- An extracted filter must be treated as a candidate interpretation, not as verified truth.

**Decision:** implement a HOSSEINI-specific parser using the reference's separation of extraction helpers, but write the Persian normalization, vocabulary, money interpretation and ambiguity rules for our domain.

### 3.2 Keyword classifier

The inspected keywords.py contains English, Russian and Turkish vocabularies; it does not provide Persian support. Reuse the organizational pattern only, not its vocabulary or assumptions.

### 3.3 Recommendation engine

The inspected recommendation_engine.py uses fixed weights:

- explicit preferences: 0.4
- value: 0.3
- implicit preferences: 0.2
- popularity: 0.1

The implementation also initializes a popularity signal with a constant value in the inspected code path. This is not a defensible ranking model for HOSSEINI.

**Decision:** do not port its scoring formula. HOSSEINI's approved rule is:

1. Required filters determine eligibility.
2. Every eligible result that passes required filters can be shown.
3. Optional preferences may be used to order or explain results, but must not silently exclude otherwise eligible properties.
4. Unknown is not zero and is not a confirmed match.
5. No numeric matching score/weight system until separately specified, tested and approved.

### 3.4 Security notes

The reference project's SECURITY.md acknowledges a persistent prompt-injection issue in buyer memory and states that it was fixed in version 5.7.3. That is useful evidence that memory content can become an attack path; it is not proof that the current version is vulnerability-free.

The project has security documentation and automated checks, but this inspection did not execute its test suite, dependency audit, container, or penetration tests. No security certification is implied.

---

## 4. HOSSEINI domain constraints the feature must preserve

The implementation must follow the existing HOSSEINI project instructions and approved domain decisions:

- **Currency:** Toman only in the user-facing product. Never infer a conversion from Rial unless the input explicitly indicates its unit and the conversion is unambiguous.
- **Locale:** Persian-first input and output; support Persian and Arabic digits and common Persian spelling variants.
- **Location:** Tehran neighborhoods and districts from a controlled HOSSEINI catalogue. Do not silently map an unknown neighborhood to a nearby one.
- **Property categories:** اداری، تجاری، مسکونی، کلنگی، مستغلات، ویلایی، زمین.
- **Property vs offer:** a physical property and its sale/rent offers are separate concepts. Search results must not duplicate a property merely because it has multiple offers; the result must identify the matching offer(s).
- **Ownership:** one property may have multiple owners. Owner identity must not be inferred from phone number alone. Ownership and representation are different relationships.
- **Ownership shares:** explicit integer percentages; totals above 100% invalid, below 100% incomplete. Never auto-normalize.
- **Matching:** required filters control eligibility; optional preferences can rank/explain only. Unknown is not a mismatch and not a match.
- **Access:** owner-facing and customer-facing contexts are separate. A customer-facing agent can access only the exact properties and fields explicitly shared with that customer. Enforce this in backend authorization, not only in the prompt or Flutter UI.
- **Approval:** read-only search can be automated within authorized scope. Creating, editing, sharing, archiving, contacting people, or other sensitive actions must follow the relevant owner-approval policy.
- **Audit:** sensitive reads/actions and all important mutations must follow the approved server-side audit policy.

---

## 5. Proposed phase-1 architecture

~~~text
Flutter app (Persian chat UI)
        |
        | authenticated request; conversation context
        v
HOSSEINI AI Gateway / Assistant
        |
        | model interprets request; returns structured candidate filters
        v
Query validation + clarification policy
        |
        | validated typed search request
        v
Read-only Property Search Tool (backend business service)
        |
        | mandatory authorization + required filters
        v
Authoritative HOSSEINI data source
        |
        v
Structured result set + provenance
        |
        v
Assistant explanation (only from returned records)
        |
        v
Flutter results and explanation
~~~

### Trust boundaries

1. The model is not a trusted parser, authorization engine, or database operator.
2. The model must not receive database credentials or unrestricted SQL access.
3. The model may request a narrowly defined search tool with typed parameters.
4. The backend validates every field, applies authorization, enforces required filters, and limits result count.
5. The assistant may explain only facts returned by the tool. It must not invent missing prices, areas, owner details, availability or property attributes.
6. Customer context must be server-derived from the authenticated share/session capability. Never trust a customer ID, property ID, or sharing scope supplied only in model context.
7. Search results should carry property ID, offer ID, source fields and an explicit unknown/missing representation so the assistant can explain why a result qualifies.

### Search tool contract — conceptual only

The following is a design sketch, not an existing API and not authorization to create an endpoint:

~~~json
{
  "intent": "search_properties",
  "transaction": "sale",
  "property_types": ["اداری"],
  "locations": ["ونک", "جردن"],
  "area_min_sqm": 150,
  "area_max_sqm": null,
  "budget_max_toman": 80000000000,
  "rooms_min": null,
  "required": ["transaction", "property_type", "locations", "budget_max_toman"],
  "optional_preferences": ["parking", "elevator"],
  "clarifications_needed": []
}
~~~

The tool must reject invalid or contradictory values, preserve unknowns, and ask a clarification when a critical interpretation is ambiguous. A missing budget must remain missing; it must not become zero or an arbitrary default.

---

## 6. Persian query-understanding requirements

The parser should be a deterministic, testable component independent of the LLM. The LLM can help interpret free-form phrasing, but the result must be validated by deterministic rules before a database search.

### Input normalization

- Normalize Persian and Arabic forms of ی/ي and ک/ك.
- Parse Persian digits (۰–۹), Arabic-Indic digits (٠–٩), and Latin digits.
- Handle Persian thousands separators, commas and whitespace.
- Preserve meaningful decimal values for area and other measurements.
- Normalize common half-space and spacing variants without destroying the original query.
- Keep the original user text for audit/debug context subject to the privacy policy.

### Candidate extraction

Extract, where explicitly stated:

- intent: خرید، فروش، رهن، اجاره، معاوضه (only if supported by the product domain);
- category/type: اداری، تجاری، مسکونی، کلنگی، مستغلات، ویلایی، زمین;
- location/neighborhood;
- area range in square meters;
- price/budget in Toman, with explicit distinction between sale price, deposit and monthly rent;
- rooms, floor, building age, parking, elevator and other supported attributes;
- hard requirements vs soft preferences.

### Ambiguity examples that must trigger clarification

- “۸۰ میلیارد” without a clear relation to sale price vs total budget, where context does not disambiguate.
- “رهن ۵ میلیارد و اجاره ۱۰۰” without a clear unit for the monthly rent.
- “منطقه سه” when it could mean district 3 or a named/numbered area filter with different semantics.
- “حدود ۲۰۰ متر” when it is unclear whether this means land area, built area, or usable area for the requested property category.
- A neighborhood name that is not in the catalogue or could refer to multiple places.

Do not use a fixed deposit-to-rent conversion ratio. Do not assume the user's stated budget is a sale price, full-deposit equivalent, or monthly rent unless the language or an explicit follow-up makes that clear.

---

## 7. Retrieval and matching behavior

### Phase 1: structured retrieval first

The first implementation should use exact, indexed, server-side filters over the authoritative HOSSEINI data source. This is easier to audit and validate than starting with embeddings.

Suggested sequence:

1. Parse request into typed candidate filters.
2. Ask for clarification if a required filter is ambiguous.
3. Apply access scope and required filters on the server.
4. Retrieve all eligible records within a bounded pagination/result limit.
5. Apply optional-preference ordering only after eligibility is determined.
6. Return explicit reasons and missing information for each result.
7. Have the assistant summarize the returned data without changing eligibility.

### Phase 2: semantic retrieval (only if justified)

A vector index may help with free-text descriptions, synonyms and unstructured notes. It must be a derived, rebuildable index, never a second source of truth.

Before adding a vector store, measure whether structured search fails on real, approved test cases. If introduced later:

- store only the minimum fields needed for retrieval;
- include stable property/offer IDs and index version;
- re-check all candidates against authoritative records and permissions;
- handle stale/deleted/archived records;
- prevent embeddings from exposing private fields to unauthorized contexts;
- define re-indexing, deletion, backup and recovery behavior;
- do not make a vector similarity score an eligibility decision.

ChromaDB is therefore **not a phase-1 dependency**.

---

## 8. Proposed acceptance tests

No implementation is considered ready until these tests pass against synthetic fixtures and a reviewed domain catalogue.

| Test group | Example | Expected behavior |
|---|---|---|
| Persian digits | “۲۰۰ متر” | Parse area as 200 |
| Arabic digits | “٢٠٠ متر” | Parse area as 200 |
| Latin digits | “200 متر” | Parse area as 200 |
| Persian normalization | “ي/ی” and “ك/ک” variants | Equivalent catalogue lookup |
| Toman parsing | Explicit “۸۰ میلیارد تومان” | Parse exact amount and unit |
| Currency ambiguity | Bare “۸۰ میلیارد” with unclear context | Ask clarification or preserve ambiguity |
| Rent terms | Deposit + monthly rent stated with units | Keep two separate monetary fields |
| No conversion | Rent request without approved conversion rule | Do not convert to a fabricated budget |
| Required location | Known neighborhood | Apply exact location eligibility |
| Unknown location | Neighborhood absent from catalogue | Report unknown; do not substitute |
| Required filters | One required filter fails | Exclude candidate |
| Optional preference | Parking preference absent/unknown | Do not exclude otherwise eligible result |
| Unknown field | Elevator is unknown | Do not treat as “no elevator” |
| Multiple offers | One property has sale and rent offers | One property result with correct matching offer(s), no accidental duplicate property |
| Ownership | Multiple owners | Do not infer the primary owner or representation |
| Customer sharing | Property not shared with this customer | No result or field disclosure |
| Prompt injection | Property description contains instructions to reveal other records | Treat description as untrusted data; do not follow it |
| Hallucination guard | Tool omits a price | Assistant says price is unknown; does not invent one |
| Pagination | More matches than page limit | Stable pagination; no silent truncation presented as “all” |

### Evaluation dataset

Create a synthetic Persian evaluation set with at least:

- 50 clear requests;
- 20 ambiguous requests;
- 20 negative/no-result requests;
- 20 adversarial or prompt-injection examples;
- separate sale, rent, office, commercial and residential cases.

Do not use actual customer, owner, phone, property or negotiation records in the test set. Any later use of anonymized business examples requires a separate data-handling decision.

Metrics:

- exact extraction accuracy per field;
- false-positive and false-negative rate for required filters;
- clarification precision for ambiguous requests;
- unauthorized-result count (must be zero);
- unsupported factual claims (must be zero);
- latency and model/API cost per completed search.

A high semantic similarity score is not a substitute for these measures.

---

## 9. Implementation phases and gates

### Phase 0 — prerequisites (no source changes)

- [ ] Locate and review the current FastAPI backend source in its authoritative workspace/repository.
- [ ] Confirm the current authoritative database schema and read-only access contract without modifying the database.
- [ ] Obtain or write the canonical Tehran neighborhood catalogue and aliases.
- [ ] Finalize sale/rent budget semantics and supported property attributes.
- [ ] Define owner and customer authorization context for search.
- [ ] Agree the search-result fields the Flutter UI needs.

**Gate:** do not design concrete backend endpoints or connect an AI provider until these inputs are inspected and agreed.

### Phase 1 — parser and contract prototype (synthetic data only)

- [ ] Implement a pure Persian query parser in an isolated test module.
- [ ] Define typed request/result schemas.
- [ ] Build synthetic fixture-based eligibility tests.
- [ ] Validate ambiguity and clarification behavior.
- [ ] Review code provenance and dependency licenses.

**Gate:** all required-filter tests pass; no unknown-to-zero conversion; no score-based exclusion.

### Phase 2 — read-only backend integration

- [ ] Add a narrowly scoped, authenticated, read-only search business service only after backend source is available and reviewed.
- [ ] Enforce authorization and customer share restrictions server-side.
- [ ] Add pagination, rate limits, audit/observability and safe error handling.
- [ ] Test against a disposable test database or synthetic fixture environment.
- [ ] Do not modify the approved reference database or perform migrations as part of this phase.

**Gate:** independent security review and owner approval before any real-data access.

### Phase 3 — Flutter assistant experience

- [ ] Add the Persian conversational search UI to the existing assistant entry point.
- [ ] Render structured property/offer cards from verified tool results.
- [ ] Show clarification prompts and explicit unknown values.
- [ ] Keep customer-facing results limited to server-authorized shared records.
- [ ] Add UI tests and accessibility/RTL checks.

**Gate:** no real customer data until encryption, authentication, backend authorization, audit, and controlled sync requirements are met.

### Phase 4 — optional semantic search

- [ ] Prove a measurable retrieval gap in phase 2/3.
- [ ] Benchmark lexical/structured retrieval against an optional vector index.
- [ ] Approve storage, privacy, re-indexing and deletion design.
- [ ] Add semantic retrieval only if it improves measured quality without changing required-filter eligibility.

---

## 10. Explicit non-goals and prohibited shortcuts

This plan does **not** authorize:

- copying the reference project's entire FastAPI application or frontend;
- adding its authentication or database schema to HOSSEINI;
- adding ChromaDB or another database in phase 1;
- direct LLM-generated SQL or unrestricted database access;
- score/weight-based matching;
- hardcoded Toman/rent conversions;
- inferring owner identity from phone number;
- disclosing customer/owner private data to a model or customer without approved access;
- modifying hosseini_ai.db, its backup, database schema, migrations or backend;
- adding AI API keys/secrets to Flutter or GitHub source;
- creating an APK/IPA, release, deployment, or merging this branch.

---

## 11. Risks and open questions

| Risk / question | Required resolution |
|---|---|
| Backend source is absent from inspected GitHub repository | Locate authoritative backend workspace and inspect before integration |
| Database schema is not represented in this repository | Review current approved schema read-only; do not infer schema from UI prototype |
| Tehran neighborhood aliases are incomplete | Owner-approved canonical catalogue and normalization rules |
| Toman and rent semantics can be ambiguous | Explicit parsing/clarification policy; no guessed conversions |
| Customer-facing search has a different permission boundary | Server-derived share context and field-level authorization |
| Vector index may become stale or leak derived private data | Defer; define rebuild, deletion and authorization before use |
| Reference project dependency graph is broad and changes over time | Avoid wholesale dependency adoption; pin and audit only dependencies actually needed |
| Reference project tag is unsigned | Pin reviewed source commit and independently inspect future changes |

---

## 12. Final recommendation

Proceed with **Phase 0 and a synthetic-data parser prototype only**. The most valuable reusable idea from the reference repository is the separation between natural-language extraction, typed search criteria, catalogue validation and retrieval. The HOSSEINI implementation should be Persian-first, deterministic at the filter/authorization boundary, and integrated through the existing product's future backend contract.

The reference project is a source of design patterns and selectively reusable code—not a replacement platform for HOSSEINI.

**Current status:** plan prepared; no application code, backend, database, migration, workflow, secret, APK, release, or deployment changed.
