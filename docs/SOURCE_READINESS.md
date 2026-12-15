# Source readiness checklist

Status date: 2026-12-15

This checklist tracks source preparation separately from APK creation. The working branch is `work/foundation-hardening`; the pull request remains Draft and unmerged. `main` has not been modified.

## Completed

- [x] Keep all implementation changes on the working branch.
- [x] Preserve a pre-sync backup branch: `backup/foundation-hardening-pre-sync-20261215`.
- [x] Preserve a second backup branch including the generated lockfile: `backup/foundation-hardening-with-lock-20261215`.
- [x] Remove the unapproved fixed rent/deposit conversion ratio and score-based candidate ranking from prototype matching.
- [x] Keep incomplete matching values separate from confirmed matches.
- [x] Stop silently selecting the first neighborhood or transaction option in forms.
- [x] Disable permanent property/client deletion in the prototype until archive, recovery, and audit behavior exists.
- [x] Add an in-app warning that prototype storage is not encrypted and real data must not be entered.
- [x] Add regression coverage for matching, incomplete data, and customer workflows.
- [x] Require an explicit manual workflow dispatch with `build_approved=true` and an approved source branch before creating an APK.
- [x] Keep analyzer info messages visible without making them fatal; warnings and errors remain fatal.
- [x] Generate a branch-specific `pubspec.lock` with Flutter 3.50.2 and commit it as `97da65cadd9013842fb0c9e6e5c3ea0a1e1f3ab4`.
- [x] Make CI require the committed lockfile and verify it with `flutter pub get --enforce-lockfile`.
- [x] Keep CI read-only: `contents: read`, checkout credentials disabled, and no workflow step that writes back to the repository.
- [x] Review all three commits that were ahead on `main`. Their workflow changes are represented in the working tree; the current branch incorporates the stricter committed-lockfile gate.
- [x] Integrate the current `main` history into the working branch with merge commit `c9a1bd9f4c0fdc6e4344709597ee413275668854`. The branch is 186 commits ahead and 0 behind `main`; no changes were pushed to `main`.
- [x] Inspect the logo file: PNG, 432×432 pixels, 8-bit RGBA with alpha transparency.

## Verified CI

- Run [#133](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49508016729): successful; generated the candidate lockfile, generated Android/iOS scaffolding and launcher icons, passed static analysis and all 34 regression tests.
- Run [#135](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49509559414): successful; committed the generated lockfile from the workflow workspace, generated Android/iOS scaffolding and icons, passed static analysis and all 34 regression tests.
- Run [#136](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49509926913): successful; verified the committed lockfile with `flutter pub get --enforce-lockfile`, generated Android/iOS scaffolding and icons, passed static analysis and all 34 regression tests.
- The lockfile artifact inspected before committing was 20,245 bytes and had SHA-256 `f66360510d5b594acf615b417cf475cdd23e3d227a4b3449e724c9acea2db6b1`. The committed file is present on the working branch and has the same 20,245-byte content length.
- The older APK run #20 artifact came from `main` and was explicitly excluded; it was not used as the working-branch candidate.
- A final read-only CI run is pending after the latest workflow permission hardening.

## Remaining engineering checks

- [ ] Verify generated launcher assets at the required Android densities and iOS sizes.
- [ ] Review the complete PR diff once more for accidental generated files, secrets, or real data.
- [ ] Add a macOS iOS build/test workflow and perform an iOS build when the iOS project is ready.
- [ ] Perform real-device Android and iOS layout, photo-picker, accessibility, and reduced-motion checks.
- [ ] Create and inspect an Android debug APK artifact. The workflow is manual-only; no APK has been built from the current final branch head yet.

## Product blockers — a debug APK does not solve these

- FastAPI backend and documented API contract are absent from this repository.
- Owner authentication, TOTP/recovery, session/device management, and server-side authorization are absent.
- `shared_preferences` is plaintext/non-encrypted and is not approved for real customer data.
- Encrypted offline database and encrypted media handling are absent.
- Controlled sync, conflict resolution, idempotency, and immutable server-side audit are absent.
- Approved property/person/offer ownership models, lifecycle states, archive/recovery, and retention rules are not fully implemented here.
- Customer expiring/revocable share links and backend-enforced field/property access are absent.
- Full matching eligibility rules still need formal specification and implementation.

## Safety boundary

The current Flutter UI remains a mock, process-memory-only prototype. It is not encrypted, persistent, or synchronized. Do not enter real owner, client, or property information. The approved reference database, FastAPI source, and migrations were not changed in this UI/CI phase. The PR remains Draft and unmerged; no release or deployment was performed.
