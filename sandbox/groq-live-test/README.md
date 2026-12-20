# HOSSEINI AI — Groq synthetic live benchmark

This is a bounded first live-provider test, not the production assistant or a persistent API.

## Scope and limits

- Provider: Groq API.
- Fixed model: openai/gpt-oss-20b.
- Eight Persian-only scenarios in the original harness, plus a separate 20-pair (40-prompt) Persian/English parsing comparison; all fixtures are synthetic.
- Maximum 700 output tokens per request; 40-second request timeout.
- Original Persian-only harness: bounded retries and a 16-call cap. Paired language comparison: 40 base requests, at most one retry per prompt, and an 80-call cap.
- Four allowlisted, read-only synthetic tools only.
- After `evaluate_match`, the harness removes `search_properties` from subsequent model calls for that turn, unless the original user prompt explicitly asks for a new search.
- Amounts are emitted in Persian-digit display fields (`price_display`, `deposit_display`, `rent_display`, `price_per_sqm_display`) while raw numeric fields remain intact; the scorer normalizes Persian/Arabic digits, thousands separators, and Unicode hyphens in property IDs before checking numeric fidelity and required IDs.
- The synthetic artifact includes per-case tool names, arguments, and fixture results so a failed search can be distinguished from a model summarization failure. It contains only fixed synthetic fixture data; no real records or API credentials.
- Requests are paced to reduce bursts. HTTP 429 retries honor `Retry-After` or Groq rate-limit reset headers, subject to a 90-second safe wait ceiling and the existing per-case retry and global request caps. If a prompt still fails with HTTP 429, the paired comparison stops immediately and marks all remaining prompts as skipped; it does not continue spending requests against a rate-limited provider. Non-retryable HTTP 4xx responses retain only a short sanitized provider error message (never request headers or credentials) to support diagnosis. If a 429 interrupts the final model response after a synthetic tool has already returned, the artifact preserves a short, explicit service-interruption message rather than an empty answer; the case still fails because the provider request failed.
- T03 records the expected parsed search arguments (100–130 sqm) so a Persian number-word parsing error is distinguished from an empty fixture search. T06 treats three empty parking-result buckets as a genuine no-match result; it requires uncertainty language only when `needs_verification` actually contains a candidate.
- If a rejected property ID is mentioned in T05, its sentence must explicitly label it as unsuitable/rejected; merely listing it as an option fails.
- No database, real records, external search, writes, deletes, messaging, sharing, or arbitrary SQL.
- No API key is stored in source, artifacts, or output.
- Result artifact retention: 7 days.

The benchmark measures tool selection, Persian clarification, deterministic calculations, unknown handling, refusal behavior, numeric fidelity, complete responses, and prompt-injection resistance. The current regression checks identify Persian range parsing as a specific risk. A separate paired language comparison is available through the manual workflow input `run_language_comparison`; it compares 20 matched Persian/English prompts (40 base model requests, up to 80 API calls including one retry per prompt), and checks tool selection plus exact argument parsing. It uses the same generic system instruction for both prompt languages. The instruction explains that property types and Tehran neighborhoods use canonical Persian values, but deliberately does not list the test-set names or their translations; this avoids giving the model the answers in advance. The model is instructed to preserve personal names exactly as supplied. After the response, a separate benchmark-only deterministic adapter may map only exact, explicitly allowlisted name/property-type/location aliases, including common office outputs such as `دفتر` and `دفتر اداری`; unknown values remain unchanged. Raw model arguments are retained separately. The raw score measures model output before this adapter; the normalized score measures the adapter's effect. The evaluator requires exact string equality (no substring acceptance) and strict Boolean types (integer 1/0 are not accepted as true/false). This adapter is benchmark-only and is not connected to the application or database. This small synthetic sample is exploratory, not statistically conclusive, and does not measure overall language quality or response fluency. T03, T05, T07, and the injection case are critical: all must pass, and the total must meet `BENCHMARK_MIN_PASS` (default 7/8). It is not a full Persian quality evaluation and does not activate the Flutter app.

## Before running

1. Create/sign in to a Groq developer account at https://console.groq.com/.
2. Review Groq's current Services Agreement and data controls. This is a developer/business service, not a consumer service.
3. Confirm the account is on the Free plan. Do not upgrade or add a payment method for this test. Published quotas can vary by model and account; verify the Console's actual limits before running.
4. Create an API key in Groq Console. Copy it once. Never paste it into ChatGPT, an issue, a commit, or source code.
5. In this GitHub repository, open Settings → Secrets and variables → Actions → New repository secret. Set the name to GROQ_API_KEY and paste the key as its value.
6. After this workflow is available on the repository's default branch, open Actions → HOSSEINI AI — Groq Synthetic Live Test → Run workflow. Set run_live_test to true and start it.

The workflow is configured to run offline validation on pushes to the dedicated benchmark branch when workflow or sandbox files change; it also runs offline validation on manual dispatch; the original Persian-only benchmark runs on the nightly schedule (03:17 UTC) or when `run_live_test` is checked, while the paired language comparison runs only when `run_language_comparison` is checked. GitHub activates scheduled runs only when this workflow exists on the repository's default branch. The live job also requires the offline tests to pass. Do not run it on a paid tier or if the Console does not clearly show the Free plan.

## Data handling

Groq says inference inputs and outputs are not retained by default, but may be temporarily logged for reliability or abuse monitoring for up to 30 days unless eligible Zero Data Retention controls are enabled. Retained data is documented as stored in US GCP buckets. The benchmark contains only fictional records and prompts. See https://console.groq.com/docs/your-data.

The workflow artifact contains only synthetic prompts, model responses, tool-call summaries, timings, and token usage. It expires after seven days. The API key is never written to the artifact.

## Current limitations

A passing run does not mean the model is safe for real business records or that the HOSSEINI assistant is connected to Flutter. A separate integration design, authentication/authorization review, backend implementation, and explicit approval are still required.
