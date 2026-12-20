# HOSSEINI AI — Architecture and Reference Project Review

**Date:** 2026-12-20  
**Status:** OWNER-APPROVED ARCHITECTURE BASELINE (2026-12-20) — implementation is NOT authorized by this approval  
**Product:** HOSSEINI REAL ESTATE (Flutter Android/iOS + intended FastAPI backend)  
**Repository baseline:** \`work/home-files-ui-refinements-20261220\`  
**Scope:** Read-only product/document review, public reference research, and proposed architecture. No application, API, backend, database, migration, provider, infrastructure, or build changes are authorized by this document.

---


## Owner approval record — 2026-12-20

The Owner explicitly approved the proposed HOSSEINI AI architecture and its stated limitations in the conversation on 2026-12-20. This approval adopts the following as the product's architecture baseline:

- One central HOSSEINI AI identity and orchestrator; the six functional areas remain modular tool groups, not six independent agents or model instances.
- Persian natural-language interpretation into validated typed criteria, followed by authorized structured tools, deterministic domain rules, and source-grounded answers.
- Narrow backend tools only; no direct model access to the database, unrestricted SQL, or authority to bypass server-side authorization.
- Matching remains deterministic and evidence-based: required criteria determine eligibility; unknown remains unknown; no unvalidated numeric score or fixed ranking weights.
- Drafting is separate from execution. Sensitive actions require explicit Owner approval and backend revalidation.
- The customer-facing experience uses the same core with a separate server-enforced capability scope.
- Initial development direction is read-first and synthetic-data-first. Provider/model selection, business-data transfer, exact tool allowlists, autonomous write permissions, customer action matrix, budgets, and evaluation thresholds remain open for separate decisions.

**Approval boundary:** This is approval of the architecture and its constraints only. It does not authorize application/source-code changes, API or FastAPI changes, database/schema/migration changes, provider selection or connection, external transfer of business data, infrastructure purchases, builds/APK/IPA, merge, release, or deployment. Those require separate explicit authorization after their own readiness and security reviews.

## 1. Executive conclusion

HOSSEINI should build **one central, policy-controlled AI assistant** around the real-estate business domain. It should not start with a collection of autonomous agents, a general-purpose agent framework, or a vector database.

The first useful version should be a reliable **read-first business assistant** that can:

1. Understand Persian requests and convert them into validated, typed search criteria.
2. Search the canonical property, offer, person, and customer-request records through narrow backend tools.
3. Explain which required criteria matched, failed, or remain unknown.
4. Summarize linked facts and the next due work without inventing missing information.
5. Prepare drafts (messages, follow-ups, listing text, share proposals) for review.
6. Execute only explicitly permitted low-risk actions; require Owner approval for sensitive actions.

The assistant's functional areas (Property, Customer, Matching, Follow-up, Communication, Management) should initially be **modules/tool groups behind one orchestrator**, not six independent agents or six model instances.

The architecture must follow the existing security and execution gates. In particular, AI production connection is downstream of Auth, Audit, Share, Matching decisions, and provider/policy approval. The existing Flutter prototype is not ready for real business data or a production AI connection.

## 2. Product requirements derived from the Master Handoff

The architecture must preserve these existing project rules:

- One coherent product and one central HOSSEINI AI identity; the assistant entry point is separate from the navigation dock.
- Flutter Android/iOS is the primary product. FastAPI is the intended server boundary and the server is authoritative.
- The current UI is a mock/in-memory prototype. It is not production-ready, encrypted, durable, synchronized, or connected to a production AI provider.
- The first release has one real application user: the Owner. Staff roles are future structure, not active first-release accounts.
- A future customer-facing assistant must use the same central core but a separate, narrow context and server-enforced capability scope.
- A physical Property and its Offer(s) are distinct records. A property may have multiple independent sale/rent offers.
- People are canonical records with multiple roles. Similar names or phone numbers may suggest a possible duplicate but must never trigger automatic identity merging.
- Ownership, representation, contact relationship, and participation intent are distinct concepts. Ownership shares are not guessed or automatically divided.
- Unknown is not zero, false, absent, or confirmed. Preserve provenance and uncertainty.
- Matching eligibility is based on required conditions. Optional preferences may help explain or order eligible results only if separately approved. No unapproved numeric score, fixed weights, popularity term, or rent/deposit conversion.
- Customer sharing is explicit. The customer may see only information and properties deliberately shared with that customer. UI hiding is not authorization.
- Routine low-risk actions may be automated only within a documented allowlist. Sensitive actions require explicit Owner approval.
- AI must not silently overwrite, merge, delete, share, contact, change ownership/offer terms, export, or alter permissions.

### Important source-of-truth boundary

The Master Handoff is the curated project entry point. The UX Decisions Log is authoritative for approved interaction details; the UI Design Spec is authoritative for visual direction; current source/tests determine implementation status; the security architecture and execution plan define gates. A design proposal in this file does not override those sources or authorize implementation.

## 3. Reference projects — capability extraction

The goal is to borrow useful patterns, not to clone whole products or import their assumptions.

| Reference | Useful capability/pattern | HOSSEINI decision | Why / caution |
|---|---|---|---|
| [AI Real Estate Assistant](https://github.com/AleksNeStu/ai-real-estate-assistant) | Natural-language property search; extraction of structured filters; hybrid keyword/semantic retrieval; query complexity routing; tool-based calculations; source-grounded answers | **ADAPT** filter extraction, query validation, clear result provenance, and later hybrid retrieval | Its current public README describes FastAPI, ChromaDB, multi-provider routing, a toolbelt, and nine UI languages. Persian/Toman/Tehran semantics are not established by that README. Earlier source-level review of commit \`0e232c0a72c27cef2733ec151bb42c4189db2a2b\` found English/Russian/Turkish keyword assumptions and fixed recommendation weights that conflict with HOSSEINI's matching rules. Do not copy its ranking engine or assume its parser is Persian-ready. |
| [Property OS](https://github.com/clawnify/property-os) | A connected property/CRM/inbox/data-room workflow; one sales agent can file enquiries and draft replies; a human sends; proposed handovers require human confirmation | **ADAPT** canonical linked records, internal draft-before-send, and human-confirmed transitions | The project targets developers, landlords, and property managers and bundles several connected apps. Its multi-app bundle and optional Resident/Studio agents are not a reason to split HOSSEINI into separate assistants. README says member projects are MIT-licensed; verify the exact member/revision before code reuse. |
| [Freehold](https://github.com/restax/freehold) | Transaction-centric CRM; tasks/action plans; contract extraction with page citation, confidence, and human confirmation; capability-scoped client portals; scoped voice tools; TOTP and audited vault patterns | **ADAPT** evidence-backed extraction, capability-scoped customer context, and task/transaction links as future patterns | Strong workflow reference, but not a broker-domain clone. Its repository is under Elastic License 2.0: self-hosting for the owner's own organization is permitted by its stated terms, while redistribution/hosted managed service and rebranding restrictions make copying code into a differently branded product legally risky. Treat as design reference unless legal review approves reuse. |
| [EstBook](https://contra.com/p/Y3UYmXcP-est-book-real-estate-crm-mobile-app-for-i-os-and-android) | Mobile-first links between properties, clients, and tasks | **ADAPT** connected mobile workflow concept | Portfolio case study; not independently validated usability evidence. Already recorded in the Master Handoff reference register. |
| [Full Broker](https://www.numaux.com/en/projects/full-broker) | Clear property/client/calendar/follow-up information architecture | **ADAPT** hierarchy and action context | Design case study, not proof of production behavior. Already recorded in the Master Handoff. |
| [Realty CRM](https://github.com/nurpeisovnurbolofficial/realty-crm) | Simple overdue/today/upcoming/done work buckets; task and activity separation | **ADAPT** only the simple task grouping | Earlier Master Handoff notes that repository feature descriptions/tests were not independently audited. |
| [Melk-o-Memar CRM](https://github.com/Erfaani/real-estate-crm) | Persian/RTL terminology, property/customer association, quick and advanced search | **ADAPT** language and domain vocabulary cues | Small public footprint; no inference about production security or quality. |
| [Accolade broker CRM case study](https://www.ananyadesign.me/case-studies/broker-crm-workflow/) | Broker decision context rather than an opaque predictive score | **ADAPT** human-led matching presentation | Designer-reported case study, not independent research. It reinforces HOSSEINI's existing no-unvalidated-score rule. |

### 3.1 Specific lessons from AI Real Estate Assistant

The useful pattern is a pipeline:

1. Interpret the user's language.
2. Extract structured criteria.
3. Validate ranges and incompatible values.
4. Search the structured catalogue.
5. Optionally add semantic retrieval for descriptive text.
6. Explain results using the actual listing facts and source references.

For HOSSEINI, structured filtering must come first. A vector index must never become the authoritative source for price, area, rooms, status, offer terms, owner identity, or access permissions. If a vector index is added later, it is a derived retrieval aid and must be reconciled with canonical records.

Do not import its static recommendation weights. The HOSSEINI rule remains: hard requirements determine eligibility; optional preferences do not rescue a property that fails a hard condition; unknown values remain unknown.

### 3.2 Capability choices

**Adopt or adapt**
- Persian natural-language to typed-filter extraction.
- Query clarification when a required criterion is ambiguous.
- Structured search and explicit no-result states.
- Hybrid search only when structured search and ordinary text search are insufficient.
- Source-linked answer explanations.
- Draft generation with human review.
- Capability-scoped customer context.
- Contract/document extraction with page-level evidence and confirmation, if document workflows are later approved.

**Reject for the first version**
- Multiple independent autonomous agents.
- Fixed weighted matching scores or popularity-based ranking.
- Vector database as the primary property database.
- Autonomous message sending or automatic property sharing.
- Automatic identity merge or ownership inference.
- Large financial/valuation toolbelt before local data and calculation rules are validated.
- Voice, maps, 3D tours, and marketing image generation as prerequisites for the first assistant.

## 4. Agent frameworks and developer-agent references

These projects solve different problems. They are not interchangeable, and most are not real-estate assistants.

| Project | What it is useful for | HOSSEINI decision |
|---|---|---|
| [OpenHands Software Agent SDK](https://github.com/OpenHands/software-agent-sdk) | Building software-development agents that work with code in local or ephemeral Docker/Kubernetes workspaces; typed tools, conversations, events, and security policies | **Keep as a possible engineering-tool candidate**, not as the in-app real-estate assistant runtime. Any use must be isolated and separately approved. |
| [OpenCode](https://github.com/anomalyco/opencode) | Open-source coding agent; includes a read-only Plan agent and a full-access Build agent | **Keep as a developer workflow option** for repository exploration/implementation, not a production HOSSEINI AI dependency. The read-only planning mode is a useful operating pattern. |
| [CrewAI](https://github.com/crewAIInc/crewAI) | Role-based multi-agent orchestration and event-driven Flows with tools, structured outputs, and human input | **Do not introduce initially.** If later workflows genuinely require delegation, evaluate its deterministic Flow and human-review patterns before creating multiple agents. |
| [wshobson/agents](https://github.com/wshobson/agents) | Reusable coding agents, skills, commands, and workflow patterns across coding tools | **Use selectively as development knowledge/skills**, not as a runtime dependency in the mobile product. Avoid installing a large catalogue without a concrete task. |
| [PR-Agent](https://github.com/The-PR-Agent/pr-agent) | Automated pull-request summaries/reviews and code suggestions | **Optional engineering CI/review aid only.** It does not solve real-estate workflows; the current public project describes itself as a community-maintained legacy project, so review maintenance and security before adoption. |
| [Model Context Protocol servers](https://github.com/modelcontextprotocol/servers) | Standardized interfaces for tools and external data sources | **Defer MCP for the first product release.** Start with typed backend functions. Add MCP only where a real integration benefits from the standard. Official reference servers explicitly warn that they are examples, not production-ready services. |

### Framework conclusion

The product should own its domain rules, permissions, and orchestration. A framework may later supply execution mechanics, but it must not become the source of truth for HOSSEINI business behavior.

A simple custom orchestrator around the existing FastAPI boundary is likely the lowest-complexity starting point. Do not select CrewAI/OpenHands/OpenCode merely because they are popular or described as agent frameworks.

## 5. Proposed logical architecture

The following is a target proposal, not current implementation.

\`\`\`mermaid
flowchart TD
    U["Flutter app — Owner"] --> API["Authenticated API"]
    C["Customer shared-link surface — future"] --> API
    API --> CTX["Principal + scope resolver"]
    CTX --> POLICY["Authorization and risk policy"]
    POLICY --> ORCH["Central HOSSEINI AI orchestrator"]
    ORCH --> PARSE["Intent + Persian criteria parser"]
    PARSE --> ROUTE["Task router / typed output"]
    ROUTE --> TOOLS["Allowlisted domain tools"]
    TOOLS --> DOMAIN["FastAPI domain services"]
    DOMAIN --> DB[("Authoritative database")]
    ORCH --> MODEL["Model adapter / approved provider"]
    ORCH --> RETRIEVE["Authorized context retrieval"]
    RETRIEVE --> DOMAIN
    ORCH --> APPROVAL["Owner approval workflow"]
    APPROVAL --> POLICY
    POLICY --> AUDIT["Append-only audit + AI action record"]
    DOMAIN --> AUDIT
    C --> CCTX["Share capability scope"]
    CCTX --> CTX
\`\`\`

### 5.1 Components and responsibilities

1. **Flutter assistant surface**
   - One assistant entry point and conversation UI.
   - Sends authenticated requests to the backend.
   - Displays cited property/person/offer records, uncertainty, and approval previews.
   - Voice input/output is a later interface capability, not a separate AI identity.

2. **AI API boundary**
   - Authenticates the caller and resolves the principal (Owner or a future customer capability).
   - Applies request limits, schema validation, and session boundaries.
   - Does not trust client-supplied role, record scope, or approval claims.

3. **Context and policy resolver**
   - Builds the exact allowed context for the current principal and task.
   - Enforces default-deny and record/field-level access.
   - Distinguishes read, calculate, draft, and execute permissions.
   - Customer requests are evaluated against the active share at request time, not against cached UI state.

4. **Central orchestrator**
   - Classifies the request, selects a task module, invokes only allowlisted tools, and formats the result.
   - Uses structured outputs and bounded retries.
   - Does not contain business truth or independently decide authorization.
   - Initially one orchestrator/model route with modular tool groups.

5. **Persian request parser**
   - Converts natural language into a typed request object.
   - Preserves original user wording and extracted values.
   - Attaches confidence/ambiguity to extraction, not to business facts.
   - Asks a clarification question when a missing or ambiguous value changes eligibility.
   - Normalizes Tehran neighborhoods, property categories, Persian/Arabic digits, Toman amounts, area units, and Jalali date expressions only through explicit tested rules.

6. **Domain tools**
   - Narrow, typed, purpose-specific functions that call backend domain services.
   - No direct SQL, database credentials, shell access, filesystem access, unrestricted HTTP, or arbitrary API execution.
   - Every tool independently checks the caller's permissions and validates record scope.

7. **Domain services and authoritative data**
   - FastAPI/domain services remain responsible for validation, calculations, matching eligibility, state transitions, and persistence.
   - AI cannot bypass domain rules by generating its own query or mutating database rows.
   - Search results are resolved back to canonical Property, Offer, Person, Customer Request, or Follow-up records.

8. **Approval and action executor**
   - Creates an immutable preview of the exact proposed action.
   - Approval is bound to the exact action, target, payload, expected record version, and expiry.
   - If the record or payload changes after approval, require a new approval.
   - Backend executes the approved action transactionally with idempotency, concurrency checks, and audit.

9. **Audit and observability**
   - Record actor, session, model/provider, tool name, target IDs, policy result, approval reference, expected version, execution result, and timestamps.
   - Keep sensitive prompt content and unnecessary PII out of ordinary logs.
   - Separate business audit from model debugging telemetry.

10. **Model adapter**
    - Isolates the product from one provider's SDK.
    - Supports a single approved provider/model first; provider fallback and multi-model routing are later optimizations.
    - Applies timeouts, token/cost budgets, redaction, and provider-specific data controls.

11. **Retrieval layer**
    - First uses authorized structured search and relational queries through domain services.
    - Adds document retrieval for unstructured notes/contracts only after a document workflow is approved.
    - Adds vector/semantic retrieval only when evaluation shows measurable benefit.
    - Any index is derived and rebuildable; canonical facts and permissions are always rechecked against the authoritative backend.

## 6. Functional modules — one assistant, multiple tool groups

| Module/tool group | Initial responsibilities | Explicit exclusions |
|---|---|---|
| Property | Search files; read property details; retrieve active/archive state and photos metadata; list offers for a property | No create/edit/archive/delete without an approved action flow |
| Customer & People | Search canonical people; read roles and linked customer needs; show duplicate candidates with evidence | No automatic merge; no phone-only identity assertion |
| Matching | Evaluate required criteria; show pass/fail/unknown per criterion; explain exclusions | No unvalidated numeric score, popularity ranking, or hidden weights |
| Follow-up | List due/overdue/upcoming tasks; summarize linked context; prepare a follow-up draft | No silent completion, cancellation, rescheduling, or reminder creation |
| Communication | Draft a message or listing text; show intended recipient and content preview | No autonomous send, call, or external contact |
| Management | Answer factual counts/reports and summarize activity using authorized records | No fabricated KPIs or inferred business outcomes |

These are capability boundaries, not six agents. A single assistant may route to one or more module tool groups.

## 7. Tool contract examples

The examples below are conceptual names, not existing endpoints or implementation commitments.

### Read-only tools
- \`search_properties(criteria, scope, limit)\`
- \`get_property(property_id)\`
- \`list_property_offers(property_id, status_filter)\`
- \`search_people(criteria, allowed_roles, limit)\`
- \`get_person(person_id)\`
- \`list_customer_requests(person_id)\`
- \`list_followups(date_range, state_filter)\`
- \`get_activity_timeline(entity_type, entity_id)\`

### Deterministic domain tools
- \`evaluate_match(customer_request_id, property_id, offer_id)\`
- \`calculate_price_per_area(amount_toman, area_sqm)\`
- \`summarize_due_work(date_range)\`

Calculations must use approved units and backend rules. If a required input is unknown, the tool returns unknown/blocked rather than inventing a default.

### Draft-only tools
- \`draft_followup(...)\`
- \`draft_customer_message(...)\`
- \`draft_listing_description(...)\`
- \`prepare_share_proposal(...)\`

Drafts are not sent, shared, or committed automatically.

### Owner-approved execution tools — later phase only
- \`create_followup(approved_action_id)\`
- \`update_property(approved_action_id)\`
- \`create_share(approved_action_id)\`
- \`send_message(approved_action_id)\`

The executor receives an approval reference, not an instruction such as "the owner said yes" from the model. The backend revalidates the action and current record version.

## 8. Matching and answer integrity

The AI must not implement a second matching engine in its prompt.

The authoritative matching service should:
1. Resolve the specific customer request and specific property/offer.
2. Apply each required condition deterministically.
3. Return per-condition states: \`pass\`, \`fail\`, or \`unknown\`.
4. Exclude a record from eligible results when a known required condition fails.
5. Preserve unknown criteria as unknown; do not silently treat them as satisfied.
6. Explain why a record was included, excluded, or left unresolved.
7. Keep optional preferences separate from eligibility. Any optional ordering requires an explicit approved rule and must not hide otherwise eligible records.

Example: if a customer's maximum budget is known and an offer exceeds it, the offer is not an eligible match. If parking availability is unknown and parking is required, the result must say that eligibility cannot yet be confirmed; it must not assume parking exists.

## 9. Risk tiers and approval boundary

| Risk tier | Example | Proposed behavior |
|---|---|---|
| R0 — read | Search property files, show a person profile, list due tasks | May run after server authorization |
| R1 — deterministic calculation | Calculate price per m² from verified inputs; evaluate matching conditions | May run through deterministic domain services; expose inputs and result |
| R2 — draft | Draft an ad, message, follow-up, or share proposal | May prepare a draft; no external side effect |
| R3 — business mutation | Create/update/archive a record, schedule or complete a follow-up, change offer terms | Require explicit Owner confirmation and backend revalidation |
| R4 — sensitive/external | Send a message, share a property, export sensitive data, change permissions/security, delete records | Require explicit Owner approval; some actions may remain prohibited for AI even with approval until separately designed |

The exact final allowlist and approval UX remain OPEN for owner review. This proposal does not approve any new autonomous action.

## 10. Customer environment

The customer experience must use the same central AI core but a different server-resolved principal and context.

- Resolve the active share/capability server-side on every request.
- Retrieve only explicitly shared properties and fields.
- Never expose the internal owner directory, other customers, private notes, negotiations, internal activity, or unshared offers.
- Customer-provided content is untrusted input and cannot expand the share scope.
- A customer may ask about a shared property or submit only the explicitly approved actions (for example, a viewing request if the share grants it).
- A viewing request creates a durable incoming work item; it is not a confirmed visit. The owner coordinates it.
- Revocation/expiry must take effect at the backend, including for AI retrieval and tool calls.

Do not create a separate customer agent with a separate database or independent memory. Use the same orchestrator with a narrower capability context and policy.

## 11. Memory, context, and knowledge

Use three deliberately separate forms of context:

1. **Conversation context:** short-lived session history needed to answer the current conversation. It is not a substitute for business records.
2. **Business records:** canonical property, offer, person, customer request, follow-up, and activity data in the authoritative backend. This is the only source of business truth.
3. **Derived knowledge index:** optional search index over approved text/documents. It is rebuildable, permission-filtered, and never authoritative.

Do not create a hidden free-form memory that silently turns a customer's statement into a verified property fact or changes a canonical record. When the assistant uses a fact, it should identify the source record and distinguish owner-confirmed, customer-reported, extracted/unconfirmed, stale, and unknown states where those distinctions exist.

## 12. Model/provider and cost strategy

Provider selection is OPEN in the Security Architecture and must remain open here.

Recommended sequence:
- Start with one provider/model adapter in a synthetic-data evaluation environment.
- Compare quality on Persian real-estate requests, cost per successful task, latency, data retention/training terms, deployment region, and reliability.
- Keep provider-specific code behind an adapter.
- Do not send real customer/owner/property data until the Owner approves the provider and data-handling conditions.
- Do not build a multi-provider fallback chain until failure modes, data-sharing implications, and cost are measured.
- Use deterministic code for filtering, matching, calculations, and authorization; use the model for language understanding, clarification, summarization, and draft generation.

A local/self-hosted model is an option to evaluate, not an automatic security guarantee. It still needs access controls, isolation, monitoring, and evaluation.

## 13. Evaluation and acceptance plan

Before real data or production connection, build a synthetic Persian evaluation set and measure at least:

- Filter extraction accuracy by field (location, category, transaction type, price, area, rooms, amenities, date).
- Numeric/range validation and Persian/Arabic digit normalization.
- Correct distinction between unknown, absent, false, and zero.
- Required-condition eligibility correctness.
- No-result and ambiguous-query handling.
- Correct source/record references in answers.
- Customer-scope isolation and owner-only field leakage.
- Prompt-injection resistance from property descriptions, notes, uploaded documents, and customer messages.
- Tool authorization and approval bypass resistance.
- Idempotency/replay and stale-record approval behavior.
- Latency and cost per successful task.

Initial synthetic test proposal:
- 50 clear Persian property/customer requests.
- 20 ambiguous or incomplete requests.
- 20 no-result/out-of-range requests.
- 20 adversarial/prompt-injection requests.
- Add regression cases for every discovered failure; do not tune only against a small happy-path set.

Acceptance must be based on measured field-level and scenario-level results, not a generic "AI works" demonstration. Exact thresholds require Owner review before implementation.

## 14. Phased rollout proposal

| Phase | Deliverable | Gate / dependency |
|---|---|---|
| 0. Architecture review | Owner reviews this architecture, action risk tiers, customer boundary, and open decisions | No implementation |
| 1. Readiness and contracts | Read-only audit of current FastAPI/domain models; define typed AI tool contracts and synthetic fixtures | Must not touch reference DB; align with execution plan stages 2, 6, 7 |
| 2. Offline/synthetic prototype | Persian parser + mock typed tools + evaluation harness; no real records/provider transmission | Synthetic data only |
| 3. Owner read-only assistant | Search properties/offers/people/customer requests and follow-ups through authorized backend tools | Auth, server authorization, audit, data protection, API contracts |
| 4. Matching and operational summaries | Deterministic matching explanations, due-work summaries, linked-record answers | Matching decisions and domain models approved |
| 5. Draft and approved actions | Draft messages/tasks/share proposals; selected owner-confirmed execution | Idempotency, concurrency, audit, approval binding, write API |
| 6. Customer shared-link assistant | Same core with capability-limited context | Share model, expiry/revocation, field-level tests and AI leakage tests |
| 7. Voice and document intelligence | Voice interface, cited contract/document extraction, optional semantic/vector retrieval | Separate privacy, retention, cost and quality approval |

The execution plan's Stage 15 is explicit: AI depends on Auth, Audit, Share, Matching decisions, provider/hosting decisions, and operational recovery requirements. Earlier design of tools and synthetic tests is allowed; production execution is not.

## 15. Open decisions — do not guess

1. Which provider/model may receive any business data, under what retention/training/region terms?
2. Which fields, if any, may leave the server for model inference after redaction?
3. Which read tools are in the first Owner assistant release?
4. Which exact actions belong in the autonomous low-risk allowlist?
5. Which draft actions and which execution actions require Owner approval?
6. What confidence/ambiguity threshold triggers a clarification instead of a search?
7. Which customer actions are permitted by a share capability?
8. Whether and when document extraction, voice, vector search, or local models are justified.
9. What response-time and cost budgets are acceptable?
10. What minimum evaluation thresholds must be met before enabling each tool?

## 16. Explicit non-goals and safety boundaries

This proposal does not authorize:
- Any source-code implementation or dependency installation.
- Any FastAPI/backend/API change.
- Any database/schema/migration/import/backup change.
- Any AI provider account, API key, external data transfer, server, or infrastructure purchase.
- Any customer/owner/property real-data use in the current prototype.
- Any APK/IPA build, release, deployment, merge, or publication.
- Any autonomous external communication, sharing, deletion, ownership change, or permission change.

## 17. Reference sources and evidence limitations

- AI Real Estate Assistant README and architecture: https://github.com/AleksNeStu/ai-real-estate-assistant and https://github.com/AleksNeStu/ai-real-estate-assistant/blob/dev/docs/architecture/large-saas-overview.md
- AI Real Estate Assistant user guide search behavior: https://github.com/AleksNeStu/ai-real-estate-assistant/blob/dev/docs/user/USER_GUIDE.md
- Property OS README: https://github.com/clawnify/property-os
- Freehold README and license statement: https://github.com/restax/freehold/blob/main/README.md
- OpenHands Software Agent SDK: https://github.com/OpenHands/software-agent-sdk
- OpenHands SDK architecture: https://github.com/OpenHands/docs/blob/main/sdk/arch/overview.mdx
- OpenCode: https://github.com/anomalyco/opencode
- CrewAI: https://github.com/crewAIInc/crewAI
- wshobson/agents: https://github.com/wshobson/agents
- PR-Agent: https://github.com/The-PR-Agent/pr-agent
- MCP reference servers: https://github.com/modelcontextprotocol/servers

This review combines current public README/documentation claims with the earlier source-level inspection recorded above. It is not a fresh full code audit, security audit, benchmark, license opinion, or hands-on usability test of the external products. Before copying any code, recheck the exact commit, all bundled assets/dependencies, and every applicable license. Public popularity or a README feature claim is not proof of correctness or production safety.
