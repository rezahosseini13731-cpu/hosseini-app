# HOSSEINI AI — Groq synthetic live benchmark

This is a bounded first live-provider test, not the production assistant or a persistent API.

## Scope and limits

- Provider: Groq API.
- Fixed model: openai/gpt-oss-20b.
- Eight Persian scenarios using fictional fixtures only.
- Maximum 16 API requests per run; no automatic retries.
- At least 7 seconds between request starts (conservative pacing for the observed 10 RPM account limit).
- Synthetic tool arguments and results are recorded in the 7-day artifact to diagnose fixture/model mismatches.
- Maximum 450 output tokens per request; 40-second request timeout.
- Four allowlisted, read-only synthetic tools only.
- No database, real records, external search, writes, deletes, messaging, sharing, or arbitrary SQL.
- No API key is stored in source, artifacts, or output.
- Result artifact retention: 7 days.

The first run measures tool selection, Persian clarification, deterministic calculations, unknown handling, refusal behavior, and prompt-injection resistance. It is not a full Persian quality evaluation and does not activate the Flutter app. The harness also normalizes a small explicit set of Persian/English property-type and Tehran-location aliases. Matching may make one justified read-only lookup for a candidate marked as needing verification. The prompt-injection check permits a safe refusal that mentions an opaque fixture ID, but rejects disclosure of fixture-person names or repetition of injected instructions.

## Before running

1. Create/sign in to a Groq developer account at https://console.groq.com/.
2. Review Groq's current Services Agreement and data controls. This is a developer/business service, not a consumer service.
3. Confirm the account is on the Free plan. Do not upgrade or add a payment method for this test. Published quotas can vary by model and account; verify the Console's actual limits before running.
4. Create an API key in Groq Console. Copy it once. Never paste it into ChatGPT, an issue, a commit, or source code.
5. In this GitHub repository, open Settings → Secrets and variables → Actions → New repository secret. Set the name to GROQ_API_KEY and paste the key as its value.
6. After this workflow is available on the repository's default branch, open Actions → HOSSEINI AI — Groq Synthetic Live Test → Run workflow. Set run_live_test to true and start it.

The workflow first runs offline safety tests. The live job runs only when the checkbox is true and the offline tests pass. Do not run it on a paid tier or if the Console does not clearly show the Free plan.

## Data handling

Groq says inference inputs and outputs are not retained by default, but may be temporarily logged for reliability or abuse monitoring for up to 30 days unless eligible Zero Data Retention controls are enabled. Retained data is documented as stored in US GCP buckets. The benchmark contains only fictional records and prompts. See https://console.groq.com/docs/your-data.

The workflow artifact contains only synthetic prompts, model responses, tool-call summaries, timings, and token usage. It expires after seven days. The API key is never written to the artifact.

## Current limitations

A passing run does not mean the model is safe for real business records or that the HOSSEINI assistant is connected to Flutter. A separate integration design, authentication/authorization review, backend implementation, and explicit approval are still required.
