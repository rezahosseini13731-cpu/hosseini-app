# HOSSEINI AI provider and synthetic sandbox preparation — 2026-12-20

## 1. Owner direction and permissions

On 2026-12-20, the Owner approved sending **synthetic-only test prompts and synthetic test data** to an external AI model provider for evaluation. This does not authorize sending real HOSSEINI property, owner, customer, contact, or business data.

The Owner also directed that payment and purchases be postponed until the preparation work is complete. Accordingly:

- no API credit was purchased;
- no API key or provider account was created;
- no Cloudflare account, KV namespace, Worker deployment, server, or hosting plan was purchased or provisioned;
- no provider request was sent and no model usage was billed.

## 2. Provider comparison

Current public list prices, USD per 1 million tokens:

| Provider/model | Input | Output | Notes |
|---|---:|---:|---|
| OpenAI GPT-6 Luna | $0.20 | $0.75 | Current standard short-context API pricing page; Structured Outputs is documented for the Responses API. |
| Anthropic Claude Haiku 5.5 | $0.10 | $0.50 | Same standard rate for prompts up to 100K tokens; higher rate above 100K. |
| Google Gemini 3.8 Flash | Free tier available for eligible models/accounts | Free tier available | Free-tier prompts may be used to improve Google products. Paid standard rate is $0.75/$3.75 through 2026-12-31, then $1.50/$7.50 from 2027-01-01. |

Sources:
- OpenAI API pricing: https://developers.openai.com/api/docs/pricing
- OpenAI Structured Outputs: https://developers.openai.com/api/docs/guides/structured-outputs
- Anthropic Haiku pricing: https://www.anthropic.com/claude/haiku
- Gemini API pricing and free-tier data-use note: https://ai.google.dev/gemini-api/docs/pricing

### Initial implementation candidate

**OpenAI GPT-6 Luna is the first implementation candidate**, not a final production provider selection. It has a low standard token rate and a documented strict JSON-schema output path. The current isolated Worker code uses the Responses API with Structured Outputs, `store: false`, and a maximum of 500 output tokens.

Illustrative cost for one parse request assuming 3,000 input tokens and 500 output tokens:
- input: $0.00060
- output: $0.000375
- total: approximately $0.000975
- 1,000 such requests: approximately $0.975

Actual charges depend on the complete prompt/schema token count, model rates at the time of use, and any account-level taxes or fees. This estimate is not a spending authorization.

### Provider data retention caveat

The Worker sets `store: false`, which prevents normal Responses application-state storage for this request. It does **not** disable default abuse-monitoring retention: OpenAI states that API abuse-monitoring logs may contain prompts/responses and are retained for up to 30 days by default, unless an approved Modified Abuse Monitoring or Zero Data Retention arrangement applies. OpenAI also states that API data is not used to train/improve models unless the customer opts in. Therefore, this test remains synthetic-only; `store: false` must not be interpreted as zero retention or permission to send real customer data.

Source: https://developers.openai.com/api/docs/guides/your-data

Gemini's free tier may be considered later only if the Owner's account is eligible and the test remains strictly synthetic. Its free-tier data-use terms are different from its paid tier. Haiku 5.5 remains a comparable-cost alternative; neither alternative has been implemented in this test Worker.

## 3. Hosting decision

A rented VPS is not required for this first test. The proposed isolated runtime is **Cloudflare Workers Free**:

- current published allowance: $0/month and up to 100,000 Worker requests per day;
- Workers Free has a 10 ms CPU-time limit per invocation;
- the test service uses one small KV counter binding; published Free KV allowance includes 100,000 reads and 1,000 writes/deletes/lists per day.

Sources:
- https://www.cloudflare.com/plans/developer-platform-pricing/
- https://developers.cloudflare.com/workers/platform/pricing/
- https://developers.cloudflare.com/workers/platform/limits/

This avoids renting and maintaining a VPS for the test. Cloudflare account eligibility, terms, limits, and pricing must be checked at deployment time. Model API usage remains separately billable. No account or service has been provisioned.

## 4. Implemented test-lane design

Implementation is in the dedicated branch `work/hosseini-ai-test-lane-20261220`, proposed by Draft PR #6:
https://github.com/rezahosseini13731-cpu/hosseini-app/pull/6

- `sandbox/hosseini-ai-worker/` is a new, separate test-only Worker. It is not the existing FastAPI backend and does not assume or modify the FastAPI prototype.
- Synthetic fixtures cover a small set of test properties/offers, people with multiple roles/shared-phone-group metadata, and one customer request.
- The model receives only the user's test prompt and returns typed intent/criteria. Synthetic records stay inside the Worker; deterministic code performs the actual fixture search and pass/fail/unknown matching.
- No direct database access, SQL, write action, external messaging, customer share link, or production operation exists.
- Requests require a server-side Owner test token; the app asks the Owner to enter it manually and holds it only in memory. It is not compiled into the APK or persisted.
- The Worker rejects email/mobile-looking contact data, caps request size and output, disables response storage, and uses a KV-based 40-request/day test counter.
- The KV counter is not atomic under concurrency and is explicitly not a production-grade rate/billing limiter.
- Node tests mock the provider and do not incur API charges.

Flutter changes in the same branch:
- `AssistantScreen` is now an interactive chat UI with input, send action, suggestions, and a test-only warning.
- `HosseiniAiTestService` connects only to a configured HTTPS test endpoint and never sends the provider key from the app.
- If the endpoint is not configured, the UI clearly reports that the model is not connected; it does not pretend a deterministic response is a real AI response.
- Flutter tests cover the chat input, test-token control, synthetic-data warning, and unconfigured-endpoint state.

## 5. APK workflow preparation

The current manual APK workflow on `main` does not yet allow the AI test branch. Draft PR #7 proposes:
https://github.com/rezahosseini13731-cpu/hosseini-app/pull/7

It preserves the existing source branch, adds the AI test branch, and accepts an optional non-secret HTTPS Worker endpoint as a build-time define. It retains the explicit `build_approved=true` gate.

Neither PR has been merged. No APK workflow was dispatched and no APK was built.

## 6. Remaining prerequisites

1. Complete and review CI for PR #6; do not mark it verified until the run is complete and all relevant steps pass.
2. Review PR #6 and PR #7; do not merge without explicit Owner approval.
3. When ready, create/confirm the Cloudflare account, create the KV namespace, and configure the Worker secrets `OPENAI_API_KEY` and `OWNER_TEST_TOKEN`. Never place either secret in GitHub source files or the APK.
4. Deploy the Worker only after explicit Owner approval and record its HTTPS endpoint.
5. After the endpoint exists and is verified, manually dispatch the APK workflow with `build_approved=true`, the exact approved source ref, and the HTTPS endpoint. APK creation still requires explicit Owner approval.
6. Only after the Owner funds the provider account should the first live model request be made. The first call should use a synthetic Persian prompt and be checked for actual token usage and cost.

## 7. Explicit non-goals and restrictions

- No production FastAPI/backend/API changes.
- No database, backup, schema, or migration access or changes.
- No real business/customer/owner data in the test lane.
- No provider credentials or API requests until the Owner funds/activates the selected provider.
- No server purchase, paid hosting, deployment, APK/IPA build, merge, release, or production onboarding from this document.
- WP1-P production security remains mandatory before any real-data or customer-facing AI access.


## 8. Provider data handling and retention caveat

The current OpenAI API data-control documentation states that API data is not used to train or improve OpenAI models unless the customer explicitly opts in. However, default abuse-monitoring logs may contain prompts/responses and may be retained for up to 30 days. Setting `store: false` on the Responses API disables application-state storage for that response, but does **not** disable abuse-monitoring retention. Zero Data Retention / Modified Abuse Monitoring require eligibility and prior approval.

Source: https://developers.openai.com/api/docs/guides/your-data

Consequences for this test lane:
- Keep all prompts strictly synthetic; do not send real names, addresses, prices, phone numbers, emails, files, or business records.
- `store: false` is a minimization measure, not a zero-retention guarantee.
- The current contact detector blocks Iranian mobile numbers (including Persian and Arabic-Indic digit forms) and email patterns, but is only a guardrail, not comprehensive PII detection.
- No live provider request has been sent yet.


## 9. Pricing correction and expanded CI coverage — 2026-12-20

The OpenAI API pricing page currently lists GPT-6 Luna at **$0.20 per 1M input tokens and $0.75 per 1M output tokens** for standard short-context processing. This supersedes the earlier $0.10/$0.50 estimate in section 2. At the illustrative 3,000-input/500-output-token assumption, the estimate is about **$0.000975 per request** or **$0.975 per 1,000 requests**, excluding taxes and any other account charges. Pricing must be checked again immediately before enabling billing.

Source: https://developers.openai.com/api/docs/pricing

The synthetic Worker test suite was expanded to cover mocked-model end-to-end paths for property search, people search, and matching with pass/unknown evidence. These tests remain mocked and do not send provider requests or incur token charges.
