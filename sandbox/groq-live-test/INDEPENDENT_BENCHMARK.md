# Independent Groq vs Cloudflare benchmark

## Scope
Ten matched Persian/English scenarios (20 prompts per provider; 40 API calls total across both providers) test structured tool selection and arguments: baseline filters, negation/correction, numeric bounds, multi-constraint requests, follow-up context retention, unknown-location preservation, status/type filters, person-name handling, and property calculations.

## Fairness

The benchmark runs the same 10 scenarios in both Persian and English, yielding 20 prompts for each provider and 40 API calls total.
Both providers receive identical system instructions, tool schemas, messages, temperature (0), output-token cap, and evaluator. Requests are interleaved by case and language. Provider-specific differences are limited to endpoint, authentication, and model ID. No retries or provider-specific semantic adapters are used.

The report retains raw arguments and reports raw exact accuracy separately from a narrow representation-normalized score. Normalization is limited to Unicode NFC, Persian/Arabic digit conversion, and whitespace cleanup. It does not translate or transliterate names, neighborhoods, or property types; rewrite property IDs; or repair semantic errors. Personal names preserve the input script (Persian سارا expects سارا; English Sara expects Sara). Unknown locations are preserved exactly as supplied.

Provider/API errors are counted separately from model accuracy. A provider failure stops further calls to that provider while the other continues. There are no automatic retries. Maximum 20 requests per provider (40 total), paced at 2.5 seconds per provider. Latency is client-observed and includes network/provider response time. Token usage is reported when returned, including Persian/English breakdowns and median latency. Estimated cost is calculated only when both input and output token counts are present, using a dated public list-price snapshot (2026-12-21): Groq GPT-OSS-20B at $0.17/M input and $0.36/M output; Cloudflare GLM-4.7-Flash at $0.0605/M input and $0.40/M output. Actual invoices may differ due account terms, billing units, discounts, or price changes. Sources: [Groq model pricing](https://console.groq.com/docs/model/openai/gpt-oss-20b) and [Cloudflare GLM-4.7-Flash pricing](https://developers.cloudflare.com/workers-ai/models/glm-4.7-flash/).

## Safety
Synthetic prompts and expected arguments only. The model selects one read-only tool; no tool is executed. No database, backend, production app, customer records, write/delete/share/message/SQL tool, or APK is involved. Credentials are GitHub Actions secrets and never written to source or artifacts. Artifacts expire after seven days.

## Run
GitHub Actions → HOSSEINI AI — Independent Groq vs Cloudflare Benchmark → Run workflow. Keep run_live_comparison false for offline validation. Enable it only when you intend to spend the bounded requests and all three secrets are configured.
