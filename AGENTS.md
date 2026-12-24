# Agent instructions — HOSSEINI REAL ESTATE

Read this file before changing code, workflows, data models, or project configuration.

## Product scope

- Build a mobile-first Flutter application for **Android and iOS**. Do not replace it with a web/PWA-only implementation.
- The intended architecture includes a FastAPI backend. That backend is not currently present in this repository; do not fabricate it or assume its current API.
- Version 1 has one real application account: the owner. Keep the design extensible for future staff roles, but do not implement staff accounts or custom staff permissions in V1.
- The server is the source of truth. Offline property/client access must use encrypted local storage and controlled synchronization. Never silently overwrite conflicting edits; preserve the conflict for an explicit owner decision.
- Customer access is through a secure, expiring link, not a separate customer app. A customer may see only the exact properties and information the owner explicitly shared.

## Security and approval boundaries

- Never commit real databases, database backups, customer/property records, private media, credentials, API tokens, signing keys, or local environment files.
- Never weaken authentication, authorization, encryption, audit logging, or access controls to make a test pass.
- Sensitive actions require explicit owner approval. Routine low-risk work may be automated, but destructive actions, production changes, data migrations, publishing, releases, and irreversible operations must stop for approval.
- Do not modify the approved reference database or its backup. Do not run migrations against real data without a separately approved plan, verified independent backup, and rehearsal.
- Do not assume a local path, connected service, or secret is available. Verify access before relying on it.
- Treat all user data as sensitive. The current prototype's `shared_preferences` storage is not encrypted and is not approved for real customer data.

## Domain rules already approved

- A person may be both an owner and a client; represent one person identity with multiple roles. Phone numbers are not unique identity keys and may be shared. Preserve phone-number history; change the primary number only through an explicit owner action.
- Properties and offers are separate concepts. One physical property may have multiple offers (for example, sale and rent); changing one offer must not implicitly deactivate another.
- A property may have multiple owners, and an owner may have multiple properties. Preserve stable owner identity and ownership relationships; do not use phone numbers as owner IDs.
- For old/participation properties, ownership percentages are explicit integer shares: total 100% is complete, below 100% is incomplete, and above 100% is invalid. Never auto-normalize percentages. An old/participation property does not imply the owner wants to participate; participation intent must be explicit.
- Keep property status, customer status, and data-verification status separate. Paused and archived records are not deleted. Do not automatically change a customer's status merely because time has elapsed.
- Unknown or incomplete matching values are not zero and must remain distinguishable from a genuine mismatch. Do not introduce or tune a matching score/weight system without approval.
- Currency is Toman. UI dates use the Jalali calendar; persist timestamps in UTC and use Asia/Tehran for business-time interpretation. Never guess conversions for legacy timestamps.
- Important mutations require a server-side, immutable audit trail with actor, time, action, and before/after state. Do not build an audit log that users can silently edit or delete.
- Duplicate property handling must preserve history and references. Do not silently hard-delete records.
- Customer share links are time-limited and revocable; enforce the shared-data boundary on the backend, not only in UI prompts.

## Engineering workflow

1. Inspect the existing implementation and tests before proposing changes. Do not assume that a prototype feature is production-ready.
2. Keep changes small, focused, and reversible. Work on a dedicated branch; do not commit directly to `main`.
3. Never merge a pull request, build an APK, publish a release, deploy, or change production settings without explicit owner approval. For APK creation, require a deliberate manual workflow dispatch with `build_approved=true`.
4. Preserve existing database files and migrations unless the task explicitly authorizes work on them.
5. Add or update tests for behavior changes. Report tests that could not be run and the exact reason; never claim an unrun test passed.
6. Keep dependencies reproducible. Commit the reviewed Flutter `pubspec.lock`; CI should use `flutter pub get --enforce-lockfile` once the lockfile has been generated in the approved Flutter environment. Do not hand-write or invent a lockfile.
7. Pin GitHub Actions to full commit SHAs. Keep CI permissions minimal and debug artifacts short-lived.
8. The GitHub Actions APK is a debug/test artifact only, not a signed production release. Do not trigger the workflow during source preparation; first complete and review source, lockfile, analysis, and tests, then obtain explicit owner approval.

## Current repository warning

This repository currently contains an early Flutter prototype. Its use of `shared_preferences` does not provide encrypted local storage, and no production authentication, backend authorization, server-authoritative data layer, controlled sync, or conflict-resolution implementation has been verified here. Do not use the prototype with real customer data.
