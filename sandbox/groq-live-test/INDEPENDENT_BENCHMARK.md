# Independent Groq vs Cloudflare benchmark

## Scope
Ten matched Persian/English scenarios (20 prompts per provider; 40 API calls total across both providers) test structured tool selection and arguments: baseline filters, negation/correction, numeric bounds, multi-constraint requests, follow-up context retention, unknown-location preservation, status/type filters, person-name handling, and property calculations.

## Fairness

The benchmark runs the same 10 scenarios in both Persian and English, yielding 20 prompts for each provider and 40 API calls total.
Both providers receive identical system instructions, tool schemas, messages, temperature (0), output-token cap, and evaluator. Requests are interleaved by case and language. Provider-specific differences are limited to endpoint, authentication, and model ID. No retries or provider-specific semantic adapters are used.

The report retains raw arguments and reports raw exact accuracy separately from a narrow representation-normalized score. Normalization is limited to Unicode NFC, Persian/Arabic digit conversion, and whitespace cleanup. It does not translate or transliterate names, neighborhoods, or property types; rewrite property IDs; or repair semantic errors. Personal names preserve the input script (Persian سارا expects سارا; English Sara expects Sara). Unknown locations are preserved exactly as supplied.

Provider/API errors are counted separately from model accuracy. A provider failure stops further calls to that provider while the other continues. There are no automatic retries. Maximum 20 requests per provider (40 total), paced at 2.5 seconds per provider. Latency is client-observed and includes network/provider response time. Token usage is reported when returned. Monetary cost is not estimated until current official prices are verified.

## Safety
Synthetic prompts and expected arguments only. The model selects one read-only tool; no tool is executed. No database, backend, production app, customer records, write/delete/share/message/SQL tool, or APK is involved. Credentials are GitHub Actions secrets and never written to source or artifacts. Artifacts expire after seven days.

## Run
GitHub Actions → HOSSEINI AI — Independent Groq vs Cloudflare Benchmark → Run workflow. Keep run_live_comparison false for offline validation. Enable it only when you intend to spend the bounded requests and all three secrets are configured.
