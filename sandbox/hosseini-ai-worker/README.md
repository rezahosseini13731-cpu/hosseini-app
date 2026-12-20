# HOSSEINI AI — isolated synthetic test Worker

This is a **separate, test-only service**. It is not the maintained FastAPI backend and must never connect to the protected reference database, the FastAPI prototype, or real property/person/customer data.

## What it tests

- A real OpenAI model parses Persian user requests into a strict typed JSON contract.
- The Worker runs deterministic property search, people search, and matching against the synthetic fixtures in `src/fixtures.js`.
- Matching reports per-condition `pass`, `fail`, or `unknown`; it does not calculate a numeric score.
- The model receives only the user's test prompt. The synthetic fixture records stay inside the Worker and are not sent to the model.
- No write tools, SQL, customer share links, messages, or production operations exist.

The current candidate is `gpt-6-luna`. It is a provider/model candidate for the first evaluation, not a production selection. The app/API credential is not included in this repository.

## Required configuration

Create a Cloudflare Workers account and a KV namespace for the test counter. Workers Free currently includes 100,000 requests/day; this is infrastructure allowance, not free model usage. Model tokens are billed separately. See the Cloudflare pricing page before deployment.

Create the namespace:

```sh
npx wrangler kv namespace create AI_TEST_LIMITS
```

Copy the returned namespace ID into `wrangler.toml`, replacing `REPLACE_WITH_CREATED_KV_NAMESPACE_ID`.

Set secrets through the Cloudflare secret store; never put them in `wrangler.toml`, GitHub files, or the APK:

```sh
npx wrangler secret put OPENAI_API_KEY
npx wrangler secret put OWNER_TEST_TOKEN
```

The owner test token is a separate access credential. Enter it manually in the app during the test; it is not compiled into the APK or persisted by the app. The Flutter client accepts only HTTPS endpoints under `*.workers.dev` and rejects arbitrary hosts/user-info to reduce accidental token disclosure.

Deploy only after explicit Owner approval:

```sh
npx wrangler deploy
```

Then use the returned `workers.dev` URL as the Flutter build-time endpoint:
`--dart-define=HOSSEINI_AI_TEST_API_URL=https://YOUR-WORKER.workers.dev`

## Limits and safety

- The Worker accepts only `POST /v1/chat` and `GET /health`.
- Request body is streamed and capped at 4 KiB even when `Content-Length` is absent or inaccurate; prompt length is limited to 1,200 characters.
- The Worker exposes no wildcard browser CORS policy. The supported client is the native Flutter app; browser-based cross-origin access is intentionally not enabled.
- Required matching features are evaluated through a finite allowlist (parking, elevator, storage, and balcony/terrace aliases). Missing property data and unsupported feature names remain `unknown`; they are never treated as a pass.
- Iranian mobile numbers (including Persian and Arabic-Indic digits) and email addresses are rejected to reduce accidental personal-data transfer. This is only a guardrail, not comprehensive PII detection; never enter real names, addresses, prices, documents, or other real business information.
- The daily counter is capped at 40 requests per owner token using KV. KV counters are not atomic under concurrent requests; this is acceptable only for a low-volume, single-owner test lane and is not a production billing limiter.
- Provider timeout is 15 seconds; output is capped at 500 tokens; Responses application-state storage is disabled with `store: false`. This does not disable default abuse-monitoring retention, which may retain API prompts/responses for up to 30 days. See https://developers.openai.com/api/docs/guides/your-data.
- Request bodies and provider credentials are not logged.
- Do not enter real names, phone numbers, emails, addresses, prices, documents, or other real business information. Use the synthetic records only.
- This test lane is not production-ready and must not be used by customers or staff.

## Local tests

Requires Node.js 20 or newer:

```sh
npm test
```

The tests mock the model provider; they do not incur API charges and do not prove live provider connectivity.
