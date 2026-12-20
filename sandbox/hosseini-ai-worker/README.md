# HOSSEINI AI — isolated synthetic test Worker

This is a **separate, test-only service**. It is not the maintained FastAPI backend and must never connect to the protected reference database, the FastAPI prototype, or real property/person/customer data.

## What it tests

- Cloudflare Workers AI runs `@cf/zai-org/glm-4.7-flash) to parse Persian requests into a strict typed JSON contract.
- The model provider is isolated behind `src/model-provider.js`; the orchestrator does not depend on a vendor-specific response format.
- The Worker runs deterministic property search, people search, and matching against synthetic fixtures in `src/fixtures.js`.
- Matching reports per-condition `pass`, `fail`, or `unknown`; it does not calculate a numeric score.
- The model receives only the user's test prompt and the extraction instructions. Synthetic fixture records stay inside the Worker and are not sent to the model.
- No write tools, SQL, customer share links, messages, or production operations exist.

The current provider is `cloudflare-workers-ai` and the model is `@cf/zai-org/glm-4.7-flash`. A future provider can be added behind the same `generateStructured()` contract without changing the deterministic domain functions.

## Required configuration

Create a Cloudflare Worker and a KV namespace for the test counter. Workers AI inference is usage-based; review Cloudflare's current Workers AI pricing and account limits before live use.

Create the namespace:

```sh
npx wrangler kv namespace create AI_TEST_LIMITS
```

Copy the returned namespace ID into `wrangler.toml), replacing the placeholder.

The non-secret provider selection is set in `wrangler.toml`:

- `AI_PROVIDER = "cloudflare-workers-ai"`
- `AI_MODEL = "@cf/zai-org/glm-4.7-flash"`

Set all credentials through the Cloudflare secret store; never put them in `wrangler.toml`, GitHub files, source code, or the APK:

```sh
npx wrangler secret put CLOUDFLARE_ACCOUNT_ID
npx wrangler secret put CLOUDFLARE_API_TOKEN
npx wrangler secret put OWNER_TEST_TOKEN
```

The Cloudflare API token must be allowed to run Workers AI inference for this account. The owner test token is a separate access credential. Enter it manually in the app during the test; it is not compiled into the APK or persisted by the app. The Flutter client accepts only HTTPS endpoints under the dedicated `hosseini-ai-synthetic-test.*.workers.dev` hostname and rejects arbitrary hosts/user-info to reduce accidental token disclosure.

The Worker calls Cloudflare's OpenAI-compatible Chat Completions endpoint with JSON Schema output. Provider credentials and provider response bodies are never returned to the client or written to logs. Provider errors are mapped to a small sanitized error vocabulary; the Worker does not retry automatically.

Deploy only after explicit Owner approval:

```sh
npx wrangler deploy
```

Then use the returned `workers.dev` URL as the Flutter build-time endpoint:
`--dart-define=HOSSEINI_AI_TEST_API_URL=https://YOUR-WORKER.workers.dev`

The previous `OPENAI_API_KEY` and `OPENAI_MODEL` settings are no longer read by this Worker. Do not remove any existing secret until you have confirmed the new Cloudflare deployment works; after migration, the obsolete OpenAI secret can be deleted from the Worker separately.

## Limits and safety

- The Worker accepts only `POST /v1/chat` and `GET /health`.
- Request body is streamed and capped at 4 KiB even when `Content-Length` is absent or inaccurate; prompt length is limited to 1,200 characters.
- The Worker exposes no wildcard browser CORS policy. The supported client is the native Flutter app; browser-based cross-origin access is intentionally not enabled.
- Required matching features are evaluated through a finite allowlist (parking, elevator, storage, and balcony/terrace aliases). Missing property data and unsupported feature names remain `unknown`; they are never treated as a pass.
- Iranian mobile numbers (including Persian and Arabic-Indic digits) and email addresses are rejected to reduce accidental personal-data transfer. This is only a guardrail, not comprehensive PII detection; never enter real names, addresses, prices, documents, or other real business information.
- The daily counter is capped at 40 requests per owner token using KV. KV counters are not atomic under concurrent requests; this is acceptable only for a low-volume, single-owner test lane and is not a production billing limiter.
- Provider timeout is 15 seconds and output is capped at 500 tokens. No request bodies, authorization headers, or provider credentials are logged.
- This test lane is not production-ready and must not be used by customers or staff. No production backend, database, schema, migration, or deployment is changed by repository tests.

## Local tests

Requires Node.js 20 or newer:

```sh
npm test
```

The tests mock the Cloudflare API; they do not incur API charges and do not prove live provider connectivity.
