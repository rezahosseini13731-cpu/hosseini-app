# HOSSEINI AI — Parallel Test Lane and Next APK Plan

**Date:** 2026-12-20  
**Status:** OWNER-DIRECTED PLAN / DOCUMENTATION ONLY  
**Branch:** `research/hosseini-ai-tool-contracts-20261220`  
**Purpose:** Keep ongoing Android UI testing unblocked while preparing a safe, genuinely testable HOSSEINI AI path.

## 1. Owner direction

The Owner clarified that the project is currently in a testing phase. UI testing through GitHub Actions debug APKs must continue and must not wait for production security/backend completion. The Owner also wants the next APK to allow testing HOSSEINI AI through the assistant entry already designed in the UI.

This instruction changes sequencing: UI testing and isolated AI testing proceed as parallel tracks. It does **not** waive security requirements for real business data or production use.

## 2. Current verified baseline

### Mobile UI and assistant entry

- The Flutter app already contains a separate HOSSEINI AI assistant entry in the app shell, identified by `assistant-entry-button`.
- The current `AssistantScreen` in `lib/app/screens/screens.dart` is presentation-only: it shows the HOSSEINI AI identity and three suggested prompts, but no message input, send action, AI service, or executable assistant behavior.
- The current screen explicitly says assistant connection, voice input, and action execution are not active.
- The existing UI direction keeps the assistant entry separate from bottom navigation.

### Current source and APK workflow

- The repository's default branch is `main`; the APK workflow is manual and requires `build_approved=true`.
- The current `main` APK workflow's approved source choice is `work/offer-archive-followup-20261220`.
- The current UI work is stacked across Draft PRs: PR #1 (`work/foundation-hardening`), PR #3 (`work/launch-mascot-home-20261220`), PR #4 (`work/offer-archive-followup-20261220`), and PR #5 (`work/home-files-ui-refinements-20261220`). PRs #3–#5 are not merged.
- PR #5 is based on PR #4 and contains later UI refinements. Therefore, the currently approved APK source choice does **not** yet point to the latest stacked UI head in PR #5.
- Before the next APK, the build workflow must be deliberately aligned to the exact reviewed source head that contains the desired UI and AI test changes. Do not silently build an older branch or merge the PR stack.

### Existing AI architecture decisions

- One central HOSSEINI AI identity/orchestrator; no six independent model instances.
- Initial capability scope remains property search, people (owner/customer) search, and property-to-customer-request matching with evidence-based explanations.
- No direct model database/ORM access, unrestricted SQL, or authorization bypass.
- Matching remains hard eligibility criteria plus explicit optional preferences, with per-condition pass/fail/unknown; no unvalidated numeric score or fixed conversion.
- Provider/model selection and real-data transfer remain unapproved.

## 3. Two parallel tracks

### Track A — Keep mobile UI testing moving

This track is independent of production backend/security completion.

1. Continue Flutter CI, static analysis, regression tests, and device review.
2. Keep the APK workflow manual, owner-approved, and limited to an exact reviewed source ref.
3. Do not wait for production authentication, migrations, encrypted persistence, sync, or customer-share implementation before continuing visual/interaction testing.
4. A debug APK remains a test artifact, not a production release.
5. The next APK source must include the approved current UI stack (including PR #5 if the Owner wants that UI state) plus the separately reviewed AI test increment.

### Track B — Isolated HOSSEINI AI test lane

Create a separate test environment that cannot access the production/reference database or real business records.

Required characteristics:
- Synthetic-only properties, offers, people, and customer requests; authored specifically for testing.
- No connection string, credentials, file path, network route, or fallback to `hosseini_ai.db`, its backup, or the current prototype's real-data source.
- No real customer, owner, property, contact, price, negotiation, document, or media data sent to an AI provider.
- Owner-only test access; no customer-facing access and no share-link behavior in this lane.
- Strict allowlist of read-only test tools; no create/update/delete, external messaging, sharing, archive, or status-change operations.
- Server-side secret storage for any model-provider credential. **Never compile an API key or provider secret into the APK, Flutter assets, source repository, or client configuration.**
- Bounded requests, safe error responses, rate/cost limits, and redacted logs.
- The test lane must be visibly labelled as a test environment and must not imply production readiness.

The sandbox may use a separate disposable synthetic store or in-memory fixtures. It must not import or start the current FastAPI application if doing so could trigger its import-time schema creation or connect to a protected database.

## 4. What the next AI test should cover

Keep v1 narrow:
1. Persian natural-language property search against synthetic records.
2. People search against synthetic owners/customers, including shared-phone and duplicate-candidate cases.
3. Property/Offer versus CustomerRequest matching with evidence and pass/fail/unknown explanations.

The first useful test conversation should demonstrate:
- a clear request parsed into typed criteria;
- a clarification when a material field is ambiguous;
- a bounded search returning synthetic records only;
- a match explanation showing what passed, failed, or remains unknown;
- a refusal when a prompt asks for hidden data, unrestricted SQL, or an unauthorized action.

Follow-ups, customer messaging, voice, autonomous writes, and production customer sessions remain out of v1.

## 5. Genuine model test versus local simulation

These must not be confused:

- A local deterministic simulator can test the Flutter chat flow, typed tool contracts, synthetic search/matching behavior, and error states. It is useful but **is not a real LLM/AI-provider test**.
- A genuine model test requires a separately reachable sandbox service, a selected provider/model, server-side credentials, and approval for sending synthetic-only prompts/data to that provider.
- A provider key must never be embedded in the APK. Direct APK-to-provider calls with a bundled key are prohibited.
- No hosting purchase or production service deployment is authorized by this plan.

Therefore, the actual-model test remains blocked only on the provider/sandbox decision—not on ongoing UI testing or APK creation generally.

## 6. WP1 sequencing — do not make testing wait for production hardening

Split the former broad WP1 into two explicit work lanes:

**WP1-T — Test-lane safety (first, narrowly scoped):**
- establish the isolated synthetic-only boundary;
- confirm no route or credential can reach the protected DB or real backend;
- define Owner-only access and read-only tool allowlist;
- define server-side provider-secret handling if a real model is approved;
- verify prompt-injection and cross-scope isolation using synthetic adversarial cases.

**WP1-P — Production security foundation (separate production gate):**
- authenticated actor/session and Owner/Staff/Customer authorization;
- server-enforced customer-share scope and revocation;
- durable audit and sensitive-action approval;
- removal of import-time DDL and controlled migration/startup;
- safe archive/trash lifecycle, bounded pagination, rate limits, and operational controls.

WP1-P remains mandatory before real-data AI access or production onboarding. It must not block Track A UI testing or a properly isolated WP1-T synthetic AI test.

## 7. Decisions still required before a real model can be exercised

1. Which AI provider/model may be used for a synthetic-only test.
2. Whether the Owner approves sending synthetic test prompts and synthetic records to that provider.
3. Which already-approved hosting/runtime (if any) can host the isolated sandbox; no server or service is assumed available.
4. Exact test credential issuance/revocation and access method.

Until these are decided, do not choose a provider, create credentials, deploy a service, or claim that a real AI model is connected.

## 8. Next implementation sequence

1. Preserve and continue the current UI/APK testing track.
2. Review the exact latest UI branch stack and align the manual APK workflow to a reviewed source ref when a build is requested.
3. Implement a small, isolated synthetic AI test service and interactive AssistantScreen as a dedicated test-only increment; keep it separate from production FastAPI and protected data.
4. Run Flutter tests plus sandbox contract/security tests using synthetic data.
5. Once provider and synthetic-only transfer are explicitly approved, connect the sandbox service to the selected model and test it from the APK.
6. Continue WP1-P production hardening independently; no production AI access until all required gates pass.

No APK build is requested or triggered by this document. The next build still requires explicit Owner approval.

## 9. Actions not authorized by this plan

No production FastAPI/backend/API changes, database access or mutation, schema/migrations, real-data transfer, provider selection, credentials, hosting purchase, deployment, APK/IPA build, merge, release, or production onboarding are authorized by this plan alone.


## 10. Owner approval and implementation progress — 2026-12-20

The Owner approved sending synthetic-only prompts/test data to an external model provider. Real property, owner, customer, contact, and business data remain prohibited. The Owner requested that payments and purchases be postponed until preparation is complete.

- Initial model candidate: OpenAI GPT-6 Luna, using the Responses API Structured Outputs path. This is an implementation candidate, not a final production provider selection.
- Hosting candidate: Cloudflare Workers Free, avoiding a rented VPS for the initial test. Model tokens remain separately billable.
- Initial test-only Worker, synthetic fixtures, interactive AssistantScreen, Flutter service client, and mocked-provider tests have been added on `work/hosseini-ai-test-lane-20261220` (Draft PR #6).
- The Worker has no connection to the protected DB, real FastAPI prototype, or real business records. The model receives only the test prompt; deterministic fixture search/matching remains inside the Worker.
- The app never contains the provider API key. The Owner test token is manually entered and held in memory only. An unset endpoint is reported honestly as unconfigured.
- Draft PR #7 proposes the required manual APK workflow allowlist and optional non-secret Worker URL input. It has not been merged or dispatched.
- CI run #1040 was still in progress when this update was prepared. Do not mark the code increment verified until the run completes and the Flutter tests and Worker tests pass.
- No API key, account, KV namespace, provider call, payment, Worker deployment, APK build, merge, release, or production deployment has occurred.

Next: finish CI/review, then obtain explicit approval before merging either PR, creating Cloudflare resources, deploying the Worker, or dispatching an APK build. Real-data AI remains blocked by WP1-P.


## 11. Additional test-lane guardrails and CI status — 2026-12-20

- Added rejection of Iranian mobile numbers written with Persian or Arabic-Indic digits; explicit tests cover both.
- This is a limited guardrail, not comprehensive PII detection. Never enter real names, addresses, prices, documents, phone/email, or real business/customer information.
- Clarified that OpenAI `store: false` disables Responses application-state storage but not default abuse-monitoring retention (up to 30 days). API data is not used for training unless opted in. Synthetic-only prompts remain mandatory.
- Worker mocked-provider CI passed on commit `fe0b6516a60d97650a9c7e8079f904e3c44753d1`. The Flutter job passed static analysis but was cancelled during regression tests by a superseding push.
- CI run #1046 for the current branch head `871c145f6f75e4fa6e6e4b1dc4a45978c9d187ee` was queued. Full Flutter regression status is pending.
- No payment, provider call, resource provisioning, deployment, APK build, merge, or release occurred.


## 11. Provider retention and synthetic-only guardrails — 2026-12-20

The OpenAI API's current data-control documentation says API data is not used to train/improve models unless the customer opts in, but default abuse-monitoring logs may contain prompts/responses and may be retained for up to 30 days. Responses API `store: false` does not disable abuse-monitoring retention. See https://developers.openai.com/api/docs/guides/your-data.

The Worker now rejects Iranian mobile numbers in Latin, Persian, and Arabic-Indic digits and email patterns. This detector is not comprehensive PII detection; the UI warning and Owner's synthetic-only discipline remain necessary. No live model call has been made.


## 12. Chat visual polish and final CI verification — 2026-12-20

- CI run #1049 passed the full workflow on the pre-polish AI branch head, including Flutter regression tests and mocked-provider Worker tests.
- Chat bubbles and the message composer now use the existing HOSSEINI frosted-glass component.
- Latest AI branch commit is `c0ba9e1fe52d8059edf3052472412f70cfd4209d`; CI run #1050 is the required post-polish verification. Worker tests passed in #1050; Flutter checks were still running when recorded.
- Do not merge PR #6 or dispatch the APK workflow until run #1050 completes successfully and the Owner explicitly approves the next external actions.


## 13. CI run #1050 stage results — 2026-12-20

For the frosted-glass UI commit `c0ba9e1fe52d8059edf3052472412f70cfd4209d`, the isolated Worker job, Flutter lockfile verification, native scaffolding, and static analysis have passed. Flutter regression tests are still in progress. The previous full CI run #1049 passed before this final visual refinement. Do not mark the latest branch fully green until run #1050 completes successfully.


## 14. Final post-polish CI result — 2026-12-20

CI run #1050 completed successfully on `work/hosseini-ai-test-lane-20261220` at commit `c0ba9e1fe52d8059edf3052472412f70cfd4209d`. Both the isolated mocked-provider Worker job and the Flutter analyze/test job passed, including all regression tests after the frosted-glass UI refinement.

The code branch is now CI-green, but remains Draft/Open. No live provider request, API key, account, KV namespace, payment, Worker deployment, APK build, merge, or release has occurred. External actions still require explicit Owner approval.
