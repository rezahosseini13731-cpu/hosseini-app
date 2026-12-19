# HOSSEINI REAL ESTATE — Next Chat Start Here

**Purpose:** This is the short, operational continuity file for a fresh AI conversation. It is designed to restore project context from GitHub without relying on previous chat history. It is not a replacement for `docs/PROJECT_MASTER_HANDOFF.md`, which remains the authoritative detailed product/decision history.

## Mandatory resume procedure

When the owner says “read GitHub”, “continue HOSSEINI”, or equivalent:

1. Read this file completely.
2. Read `docs/PROJECT_MASTER_HANDOFF.md` completely or search within it for the latest dated updates and the relevant product area.
3. Read the current branch ref for `work/foundation-hardening`; do not assume the commit SHA recorded below is still HEAD.
4. Read PR #1 and verify its current state, head SHA, base branch, and draft/merge status.
5. Inspect GitHub Actions for the current HEAD commit. Identify the latest relevant run and inspect its jobs/steps. A queued or in-progress run is not a pass. If failed, inspect logs and diagnose the actual failure before proposing a fix.
6. Compare the current source with this document. The live repository and latest successful evidence outrank stale snapshots in chat or older paragraphs in documents.
7. Before editing, state the next concrete action and respect the owner-approval boundaries below. Make only the smallest justified change.
8. After a meaningful implementation or verification, update this file and the master handoff with exact commit/run evidence. Never claim an action succeeded until GitHub confirms it.

Useful GitHub locations:
- Repository: https://github.com/rezahosseini13731-cpu/hosseini-app
- Working branch: https://github.com/rezahosseini13731-cpu/hosseini-app/tree/work/foundation-hardening
- PR #1: https://github.com/rezahosseini13731-cpu/hosseini-app/pull/1
- Actions: https://github.com/rezahosseini13731-cpu/hosseini-app/actions
- Detailed master handoff: [PROJECT_MASTER_HANDOFF.md](PROJECT_MASTER_HANDOFF.md)

## Product in one paragraph

HOSSEINI REAL ESTATE is a mobile-first Flutter app for Android and iOS for a Tehran real-estate business, with one central HOSSEINI AI experience. It is intended to manage properties, people, offers, matching, visits, follow-ups, and customer communication. The current repository is an early UI foundation/prototype, not a secure production CRM. The longer-term architecture includes the existing FastAPI backend, PostgreSQL target, encrypted offline data, controlled synchronization, and server-side authorization.

## Current verified project snapshot — 2026-12-19

- Repository: `rezahosseini13731-cpu/hosseini-app`.
- Active working branch: `work/foundation-hardening`.
- Snapshot branch HEAD: `371f9943b1dabf0e2f82dfb1b143e0f45fa0d78d` — documentation update recording the follow-ups verification. Always re-check live HEAD before acting.
- PR #1: Open, Draft, Unmerged; base is `main`. Keep it that way unless the owner explicitly approves a merge.
- CI run #937: [50475842990](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50475842990), completed SUCCESS on commit `371f9943b1dabf0e2f82dfb1b143e0f45fa0d78d). Flutter 3.50.2 setup, enforced lockfile verification, temporary Android/iOS scaffolding, static analysis, and regression-test step all passed.
- CI run #936: [50475461766](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50475461766), completed SUCCESS on code/test commit `b6684af8e7d5ab6f4d2b076a9ad9a38f59c963d9`.
- Follow-ups UI increment: independent «پیگیری‌ها» bottom-navigation destination plus «ثبت پیگیری» in Create (+), connected to the existing quick follow-up composer. Navigation and UI smoke tests cover the destination and create path.
- Run #935 failed due to a test expecting exactly one visible «پیگیری‌ها» label when multiple matches were valid. The assertion was corrected to at-least-one; tests were not deleted and product behavior was not weakened. Run #936 passed.
- Run #937 verified the documentation-only handoff update. A new continuity document commit will itself trigger another CI run; re-check it after the push.

CI success means automated static analysis and regression checks passed for that exact commit. It does **not** prove complete UI acceptance, real-device Android/iOS behavior, security, backend integration, data durability, or production readiness.

## Where work stands / next sensible task

The two owner-approved follow-up UI changes have been implemented and CI-verified. The next work is a controlled UI audit, not a broad rewrite.

Previously identified items not yet changed or verified:
1. Home dashboard search bar appears to be visual-only and may not execute real property/customer search.
2. Call action from a person profile opens the dialer, but a call-attempt event may not be recorded in the person's history. Opening the dialer is not proof a call connected.
3. Home dashboard needs the owner-approved «مشتریان نیازمند توجه» area; verify current code before concluding it is still missing.
4. Continue visual/interaction review of Home, Files/Properties, Customers/People, and Follow-ups against the master handoff and approved notes.

Do not automatically implement all these. First inspect the current code and tests, report the exact finding and a minimal proposed change, and obtain owner approval for the next change unless the owner has already explicitly approved that exact item. Do not duplicate already implemented functionality.

## Permanent product decisions and domain constraints

Use the master handoff for full detail. Critical points:
- Mobile Flutter Android + iOS is the primary product; web-only is not an acceptable replacement.
- Tehran office/commercial first; residential supported. Toman only. Jalali UI and `Asia/Tehran`; store timestamps in UTC.
- One shared canonical people directory; a person can have multiple roles. Never merge people solely by phone number.
- Ownership is not representation. Do not infer or auto-split ownership shares. Total declared ownership above 100% is forbidden; below 100% means unknown remainder.
- Matching must distinguish required filters from optional preferences. Unknown is not zero. Do not invent a numeric score before validation.
- Customer sharing must expose only explicitly shared information and must be enforced server-side.
- Low-risk AI actions may be automated; sensitive actions require owner approval.
- Follow-up states, reminder behavior, incoming requests, completed vs rejected/cancelled, and history must preserve the distinctions documented in the master handoff.

## Hard approval and safety boundaries

These are mandatory unless the owner gives separate, explicit approval:
- Work only on `work/foundation-hardening`; do not commit product work to `main`.
- Keep PR #1 Open / Draft / Unmerged. Never merge it without explicit approval.
- Do not build APK or IPA. Do not release, publish, or deploy.
- Do not modify FastAPI/backend, `hosseini_ai.db`, its independent backup, database schema, migrations, production settings, secrets, or credentials.
- Do not change `pubspec.lock`; preserve `flutter pub get --enforce-lockfile` in CI.
- Do not remove or weaken tests to hide failures. Fix the underlying issue or correct only a demonstrably invalid test expectation.
- Do not use the prototype with real confidential customer/property data. Secure persistence, encryption, server authorization, backend integration, controlled sync, and conflict handling are not established by UI CI.
- Do not claim native phone/SMS/Telegram/Instagram launch behavior is verified without actual supported-device or simulator evidence.
- Keep changes narrow, reviewable, and tied to an explicit owner-approved task.

## How to report progress to the owner

Always distinguish:
- **Implemented:** code exists.
- **CI verified:** exact commit and run passed.
- **Visually/device verified:** inspected on the relevant platform/device.
- **Production-ready:** only when the complete security, data, backend, operational, and acceptance requirements are actually met.

For every status report, include the commit SHA, CI run URL/status, PR state, what changed, what did not change, and any remaining uncertainty. Never imply that a green CI run means the app is finished.
