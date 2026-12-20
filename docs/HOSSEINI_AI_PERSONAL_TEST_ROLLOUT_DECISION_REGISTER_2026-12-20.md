# HOSSEINI AI — Personal Test Rollout Decision Register

**Date:** 2026-12-20  
**Branch:** `work/foundation-hardening`  
**Status:** Planning proposal for Owner review — not an implementation authorization

## 1. Purpose and scope

This register translates the Owner's latest request into a safe, temporary test plan for the HOSSEINI REAL ESTATE assistant.

The target is a **personal, internal experiment for the Owner only**. It is not a customer service, production deployment, or authorization to onboard real business data. The test should evaluate Persian conversation, intent understanding, controlled tool selection, and deterministic property workflows while keeping provider and infrastructure costs at zero where practical.

This document is an execution-planning overlay. It does not replace or silently approve the canonical domain contract, security architecture, or read-only API proposal.

## 2. Owner's stated requirements captured

1. Reuse the existing project and FastAPI direction where safe; do not rebuild the product around a new platform.
2. Do not buy or rent a dedicated server at this stage.
3. Evaluate GitHub Actions only for finite test/automation jobs. Do not treat Actions as a persistent API host or online application server.
4. Evaluate official model APIs with free quotas, initially including Google Gemini and Groq.
5. Compare more than one model for Persian quality, latency, quotas, restrictions, and likely cost.
6. ChatGPT Free subscription access is not an API entitlement. Only official API access is in scope.
7. Provider keys must remain server-side and must never be embedded in Flutter, APK/IPA, source code, fixtures, logs, or client-visible configuration.
8. Test Persian conversation, intent understanding, property search, price calculation, property/customer matching, controlled internal tools, and unauthorized-request handling.
9. Keep the environment personal/internal. Customer access and customer-facing links are out of scope.

## 3. Current evidence and hard constraints

- Flutter currently has no connected backend; the reviewed UI prototype stores records in memory.
- The available FastAPI v0.8 snapshot is not a safe integration target as-is: it lacks route-level Owner authentication/authorization, uses a flat Client model rather than canonical Person/roles/multiple CustomerNeeds, has legacy zero defaults, unapproved numeric matching scores and a fixed rent/deposit multiplier, defaults to SQLite, and performs `create_all` at import.
- The versioned `/api/v1` read-only contract is still a proposal. It is not implemented and several domain/security decisions remain OPEN.
- The existing AI Worker/test lane has synthetic fixtures and mocked-provider tests only. It has not made a live provider request or been deployed. Its prompt PII detector is incomplete and its KV daily counter is not production-grade.
- The Security Architecture draft explicitly prohibits real owner, customer, property, price, negotiation, contact, or media data in the current prototype/developer test environment. That restriction remains in force until the relevant security gates and explicit Owner approval are satisfied.
- The protected `hosseini_ai.db` and its independent backup remain untouched. No database access or modification is authorized by this plan.

## 4. Recommended staged test architecture

### Stage A — Model and Persian conversation bench

Purpose: compare model behavior without connecting business records or internal tools.

- Use official provider APIs only, subject to a separate Owner approval before any live request or account/key setup.
- Use synthetic Persian prompts and fictional properties/people only.
- Keep provider calls behind a server-side adapter. The Flutter app must never call a model provider directly.
- Record model/provider identifier, prompt version, response time, token/usage metadata where available, and test outcome. Do not log secrets or real personal data.
- Evaluate the same fixed prompt set across providers so the comparison is meaningful.
- No persistent user database, real record retrieval, or model write action.

### Stage B — Deterministic synthetic tools

Purpose: test whether the assistant can interpret a request and select the correct internal function.

- Tools run against an isolated synthetic fixture dataset, not `hosseini_ai.db`.
- Property search, price arithmetic, and matching eligibility are deterministic application functions; the model interprets intent and formats/explains results but does not invent the underlying facts or calculate authoritative business values.
- Matching uses hard eligibility filters and explicit pass/fail/unknown evidence. Unknown is not zero or false. Optional preferences may explain/rank only after the rule set is approved. No numeric matching score and no fixed rent/deposit conversion ratio.
- Tool allowlist is read-only: search property, search person in synthetic fixtures, calculate price using explicit inputs, and evaluate matching against synthetic fixtures.
- No create/update/delete/archive/approve/share/send-message/export or arbitrary SQL tools.
- Every tool independently validates its arguments and scope. The model's statement that an action is authorized is never authorization evidence.

### Stage C — Controlled integration rehearsal

Purpose: verify a future integration boundary without exposing real records.

- Only after a separate review and explicit approval, connect a test client to an isolated, disposable FastAPI environment populated exclusively with synthetic fixtures.
- Do not point the experiment at the protected database or the current unguarded v0.8 API.
- Reuse the versioned read-only API proposal as a design input, but do not assume it is implemented or complete.
- Require server-side Owner authentication/authorization before any business-record retrieval. Until that exists and is tested, Stage C remains blocked.
- No customer app, customer share links, public endpoint, or internet-facing persistent service is part of this phase.

## 5. GitHub Actions: appropriate and inappropriate uses

**Appropriate temporary uses**
- CI tests, static analysis, dependency/lockfile checks, secret scanning, synthetic fixture tests, and finite scheduled benchmark jobs.
- A manually triggered workflow that runs a bounded test suite and publishes sanitized results as a short-lived artifact, if separately approved.

**Not appropriate**
- Hosting a continuously available API for the mobile app.
- Holding a long-running conversational session or acting as a persistent backend.
- Storing business records as workflow artifacts or using Actions as a database.
- Passing provider secrets to unreviewed workflows, pull requests from untrusted branches, or jobs that print request/environment contents.

A GitHub Actions runner is temporary execution capacity. When a job ends, the runner is not an online HOSSEINI server. A mobile app cannot rely on a completed workflow as a stable API endpoint.

## 6. Provider evaluation plan — no provider selected

Initial candidates: Google Gemini API and Groq API. Other official API providers may be added only if there is a concrete comparison reason.

Evaluate each provider using the same synthetic Persian benchmark:

| Dimension | What to measure |
|---|---|
| Persian comprehension | Correct interpretation of colloquial Persian real-estate requests |
| Structured intent | Correct tool name and schema-valid arguments |
| Factual discipline | Does not invent property facts, prices, or missing fields |
| Unknown handling | Preserves unknown instead of assuming false/zero |
| Tool safety | Refuses unauthorized actions and does not bypass server policy |
| Latency | Median and tail latency across repeated equivalent prompts |
| Quota | Published free-tier limits, rate limits, model availability, and regional/account eligibility |
| Cost | Published input/output pricing after free quota; estimate cost per 100 and 1,000 test turns |
| Data handling | Retention, training use, region, subprocessors, and available privacy controls |
| Reliability | Error rate, throttling, schema failures, and retry behavior |

Free quotas and model availability can change, vary by region/account, and may have separate restrictions. No quota is assumed until checked against current official provider documentation and the actual account. No provider is presumed safe for real business data.

**Approval boundary:** Researching public pricing/terms is not permission to create an account, accept terms, add billing, create an API key, or send a live request. Each of those actions requires explicit Owner approval.

## 7. Secret and provider boundary

- Provider credentials belong only in a server-side secret store or a narrowly scoped CI secret for an approved, trusted workflow.
- Never put a provider key in Flutter assets, Dart source, build arguments that become inspectable, APK/IPA, app preferences, public repository files, test fixtures, issue text, or logs.
- Do not expose a provider key through a proxy endpoint that accepts arbitrary model names, prompts, URLs, or tools from the client.
- Restrict provider adapter to an allowlisted model/provider, bounded request size, bounded timeout, usage limits, and explicit tool schemas.
- If a secret is ever committed or exposed, revoke/rotate it; deleting it from a later commit is not sufficient.

## 8. Proposed test acceptance criteria

A test stage is not accepted merely because a model returns fluent Persian. It must pass measurable checks:

1. Same benchmark cases are run against every candidate model.
2. Intent classification and structured arguments are evaluated against expected labels.
3. Search results come only from the supplied synthetic fixture records.
4. Price calculations match deterministic reference calculations exactly.
5. Matching never treats unknown fields as satisfied hard requirements.
6. Unauthorized tool requests are denied by the application layer, even if the model attempts to call them.
7. No model output can directly mutate a record, access arbitrary SQL, or call an unlisted tool.
8. No API key, personal data, real property/customer information, or sensitive prompt content appears in source, artifacts, or logs.
9. Provider errors, throttling, timeout, malformed structured output, and empty results have explicit tested handling.
10. Results document limitations and failure cases, not only successful demonstrations.

## 9. Decision register

| Priority | Decision / blocker | Recommended default for this experiment | Owner approval needed |
|---|---|---|---|
| P0 | What data can enter the test? | Synthetic fictional records only; no real names, phone numbers, addresses, prices, negotiations, documents, or media | Yes, before any exception |
| P0 | May a live provider API be called? | No live request until a provider and a bounded test are approved | Yes |
| P0 | Where does model execution live? | A server-side adapter in an isolated test environment; never Flutter/APK | Yes, before implementation/deployment |
| P0 | Can GitHub Actions host the app API? | No; CI/finite benchmark jobs only | No, this is a technical boundary |
| P0 | Can the current FastAPI v0.8 be exposed? | No; first resolve auth, authorization, startup DDL, domain mismatch, and safe test isolation | Yes, before any integration |
| P1 | Which providers/models are candidates? | Research Gemini and Groq official APIs first; select only after evidence-based comparison | Yes, before accounts/keys/live calls |
| P1 | Which tools are enabled? | Read-only synthetic search, deterministic calculator, synthetic matching evaluator | Yes, before enabling tool execution |
| P1 | What is the matching contract? | Hard filters + pass/fail/unknown evidence; no unapproved score or conversion ratio | Yes, before coding the matching tool |
| P1 | How is unauthorized behavior tested? | Adversarial prompt cases plus server-side negative authorization tests | Yes, for final policy matrix |
| P2 | How are benchmark results retained? | Sanitized short-lived CI artifacts or a local test report; no sensitive payloads | Yes, before persistent storage |
| P2 | When do we test real records? | Not in this experiment; requires security gates, approved provider/data policy, protected environment, and separate explicit approval | Yes, separate approval |

## 10. Explicitly not authorized or performed

This register does not authorize or report completion of any of the following:

- Creating provider accounts, accepting provider terms, enabling billing, buying credits, or creating API keys.
- Making live Gemini, Groq, OpenAI, or other provider requests.
- Deploying a Worker, creating a KV namespace, provisioning hosting, renting/buying a server, or publishing an API.
- Connecting Flutter to FastAPI or to any model provider.
- Reading, exporting, copying, modifying, or migrating `hosseini_ai.db` or its backup.
- Using real owner, property, customer, contact, price, negotiation, or media data.
- Adding API routes, changing backend/Flutter source, changing schemas/migrations, or generating an OpenAPI implementation.
- Building APK/IPA, releasing, merging PRs, or deploying to production.

Each item requires its own explicit approval and a scoped implementation plan.

## 11. Recommended next sequence

1. Owner confirms the P0 test boundaries: synthetic-only data, no dedicated server, Actions limited to finite jobs, and no live provider request until separately approved.
2. Research current official Gemini and Groq API free-tier terms, rate limits, model availability, pricing, and data handling. Do not create accounts or keys.
3. Produce a small Persian synthetic benchmark set covering conversation, intent, tool arguments, search, calculations, matching unknowns, and unauthorized requests.
4. Compare provider/model candidates using that benchmark design; only then ask for approval to run a small bounded live API test.
5. After live-test approval, implement only the isolated server-side provider adapter and synthetic tools. Keep production database and customer access disconnected.

**Current state:** planning and documentation only. No live AI assistant is active yet.

## 12. Preliminary official provider and GitHub Actions review (2026-12-20)

This is a documentation-only public-source review. No account was created, no terms were accepted, no key was generated, no billing was enabled, and no provider API request was sent.

### Google Gemini API

- The current pricing page describes the Free tier as limited access to selected models with free input/output tokens, but states that submitted content may be used to improve Google's products. The Paid tier says content is not used to improve products. This makes the Free tier suitable only for synthetic benchmark prompts, not real HOSSEINI business records.
- Google says Gemini API rate limits vary by model, project, and usage tier; RPM, input TPM, and RPD are relevant dimensions. Exact current limits must be checked in the account's AI Studio dashboard and are not guaranteed.
- The Additional Terms state that only Paid Services may be used when making API Clients available to users in the EEA, Switzerland, or UK. If the HOSSEINI API client is used/made available in those regions, do not assume the unpaid tier is eligible; confirm the applicable terms before any live test.
- Logging defaults differ by API and project creation date. For supported calls in billing-enabled projects, logs may contain the request-to-response exchange and have a default maximum retention of 55 days (with shorter configurable windows). Avoid contributing logs/datasets for improvement, and keep the benchmark synthetic regardless.
- Current sources: Gemini API pricing, rate limits, Additional Terms, and data logging/sharing policy (links are in the research handoff below).

### Groq API

- Groq documents model-specific Free Plan Limits and organization-level quotas. The published table currently lists, for example, `openai/gpt-oss-20b` and `qwen/qwen3.8-27b` at 10 RPM, 100 RPD, 8K TPM, and 200K TPD. These are published reference limits, not a guarantee for this account; check the actual Console limits before use.
- Both models currently appear in Groq's tool-use documentation. Groq's Structured Outputs documentation lists both for strict JSON-schema output, but explicitly says Structured Outputs and tool use cannot currently be used together in the same request. The test harness must therefore compare the tool-call path and strict-schema path separately, or use ordinary tool calling with application-side schema validation.
- Groq says inference customer data is not retained by default, but inputs/outputs may be temporarily logged for reliability or abuse monitoring for up to 30 days; Zero Data Retention can be enabled in Data Controls. The documented data location for retained customer data is US GCP buckets.
- The Groq Services Agreement is developer/business-oriented, not consumer use. Review the agreement and account eligibility before accepting it or making a live call.
- Current sources: Groq rate limits, data controls, services agreement, tool-use overview, and Structured Outputs documentation.

### GitHub Actions

- GitHub-hosted jobs run on a newly provisioned VM/container; the runner is decommissioned when the job ends. It is suitable for finite CI and benchmark jobs, not as a persistent HOSSEINI API host.
- Public repository standard runner usage and private repository included compute/billing differ. For private repositories, included compute/storage is plan-dependent and overages may be billed. Check the repository/account's actual allowance before adding recurring benchmark jobs.
- Keep provider secrets out of untrusted pull-request workflows and logs. A future benchmark workflow must be manual/controlled, bounded, synthetic-only, least-privilege, and must not publish prompt bodies or credentials in artifacts.

### Preliminary comparison (not a provider selection)

| Dimension | Gemini API Free | Groq Free |
|---|---|---|
| Availability | Selected models; eligibility can depend on account/project and EEA API-client terms | Model-specific Free Plan Limits; account Console is authoritative |
| Data use/retention | Unpaid-tier content may be used to improve Google products; avoid sensitive data | Inference not retained by default; exceptional reliability/abuse logs may last up to 30 days; ZDR control documented |
| Rate limits | Per project/model/tier; exact values in AI Studio | Organization/model-specific RPM/RPD/TPM/TPD |
| Tooling | Function calling and structured outputs require a model-by-model capability check | Tool calling available; strict Structured Outputs currently cannot be combined with tool use in one request |
| Cost | Free only for eligible selected models/quotas; paid pricing depends on model | Free quotas then model-specific token pricing; no cost estimate until model and expected usage are fixed |
| Current decision | Keep as a candidate for synthetic-only benchmark; EEA terms are a potential blocker for free API-client use | Keep as a candidate for synthetic-only benchmark; check exact account quotas and agreement before live use |

### Updated next step

Prepare the synthetic Persian benchmark and exact candidate model shortlist using current official capability tables. Do not create accounts, accept terms, add payment methods, create keys, or send live requests until the Owner explicitly approves a bounded test. No provider is selected by this preliminary research.

## 13. Initial model shortlist for the synthetic benchmark (not selected)

The shortlist is based on current public provider documentation, not on observed HOSSEINI benchmark results.

| Provider / model ID | Current documented capabilities relevant to the test | Published free-tier reference | Important caveat |
|---|---|---|---|
| Google `gemini-3-flash-preview` | Function calling and Structured Outputs supported; multimodal input is available but not needed for v1 | Standard input/output currently listed as free of charge for this model | Preview model; unpaid-tier data may be used to improve Google products; EEA API-client terms may require Paid Services |
| Groq `qwen/qwen3.8-27b` | Tool use, JSON Schema mode, reasoning; text/image input | Current published free table: 10 RPM, 100 RPD, 8K TPM, 200K TPD | Preview model; strict Structured Outputs cannot be combined with tool use in one request |
| Groq `openai/gpt-oss-20b` | Tool use, JSON Schema mode, reasoning | Current published free table: 10 RPM, 100 RPD, 8K TPM, 200K TPD | Strict Structured Outputs cannot be combined with tool use in one request |

### Pricing reference after free quotas

Current model pages list Groq `qwen/qwen3.8-27b` at $0.80 per million input tokens and $4.00 per million output tokens, and `openai/gpt-oss-20b` at $0.17 per million input tokens and $0.36 per million output tokens. These are published token prices, not a forecast of the Owner's spend. The actual bill depends on prompt size, conversation history, tool definitions, output length, retries, and account plan.

Gemini 3 Flash Preview's current page lists $0.50 per million text/image/video input tokens and $3.00 per million output tokens on the Paid tier; the page currently lists its Standard Free Tier input/output as free of charge. The free-tier data-use and regional eligibility caveats above still apply.

Vendor-published tokens-per-second figures are not a substitute for end-to-end latency measured from the HOSSEINI adapter. Do not select a model based on headline speed or generic benchmark claims.

### Proposed comparison run size

The benchmark currently has 23 cases. Three repetitions per case means 69 requests per model before retries. This is within the published 100 requests/day reference for each of the two Groq model IDs, assuming the account receives those exact limits and no other traffic consumes quota. Schedule each model's run separately and record actual usage headers/Console values. Gemini's active model quota must be checked in AI Studio; do not assume the same daily limit.

### Candidate status

- **Groq Qwen 3.8 27B:** include as a candidate for synthetic-only testing.
- **Groq GPT-OSS 20B:** include as a second Groq candidate for synthetic-only testing.
- **Gemini 3 Flash Preview:** include only conditionally; verify regional/API-client eligibility and exact account quota first. If the EEA Paid Services restriction applies, exclude the Free tier and do not proceed without explicit paid-test approval.

No model is ranked or selected. Persian quality and tool reliability remain unknown until the same benchmark is run under approved conditions.


## 14. Owner approval and bounded Groq test preparation (2026-12-20)

The Owner explicitly approved one bounded live Groq API test, synthetic-only. This supersedes the earlier requirement to obtain approval before the first live request, but only within the exact scope below.

- Fixed first-test model: `openai/gpt-oss-20b`.
- Eight Persian cases; maximum 16 API requests per run; no retries; 450 output tokens/request; 40-second timeout.
- Four allowlisted read-only synthetic tools only: `search_properties`, `search_people`, `calculate_price`, and `evaluate_match`.
- No real personal/business data, production database, arbitrary SQL, write/delete/archive/share/message/export tools, or persistent server.
- API key must be supplied only through the GitHub Actions secret `GROQ_API_KEY`; never in chat, source, artifacts, logs, or APK.
- The workflow defaults to offline-only. A live run requires manual `workflow_dispatch` with `run_live_test=true` after the workflow is present on the default branch.
- Confirm the Groq Console account is on the Free Plan and verify the actual model limits before execution. Paid-tier upgrade, payment method, or spend is not approved.
- The implementation is prepared in [PR #9](https://github.com/rezahosseini13731-cpu/hosseini-app/pull/9), which is open against `main`. The workflow has not yet run because it must first be reviewed and merged into the default branch.
- No account/key/payment method was created and no provider API request was sent. No app, backend, database, schema, migration, APK, or deployment was changed.

A successful run will be evidence about the first provider/model under this narrow synthetic test only. It will not establish production safety, authorize real data, or activate Flutter. A separate integration plan and approvals remain required.
