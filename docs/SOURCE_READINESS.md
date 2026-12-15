# Source readiness checklist

Status date: 2026-12-15

This checklist tracks source preparation separately from APK creation. **This document does not authorize an APK build.** All changes remain on `work/foundation-hardening`; do not merge this branch into `main` without a separate review and approval.

## Completed on work/foundation-hardening

- [x] Keep all work off `main`.
- [x] Remove the unapproved fixed rent/deposit conversion ratio from prototype matching.
- [x] Remove score-based candidate ranking from the prototype.
- [x] Keep incomplete matching values separate from confirmed matches.
- [x] Stop silently selecting the first neighborhood or transaction option in forms.
- [x] Disable permanent property/client deletion in the prototype until archive, recovery, and audit behavior exists.
- [x] Add an in-app warning that prototype storage is not encrypted and real data must not be entered.
- [x] Add regression tests for known match, incomplete data, known mismatch, rent uncertainty, and transaction mismatch.
- [x] Require a manual workflow dispatch with `build_approved=true` and an explicitly approved source branch before an APK build.
- [x] Keep analyzer info messages visible without making them fatal; warnings and errors remain fatal.
- [x] Document the actual repository limitations and Android/iOS gap.
- [x] Add Persian Material, Widgets, and Cupertino localization delegates to the active app.
- [x] Require explicit transaction selection in the property form instead of silently defaulting to sale; add regression coverage.
- [x] Add a CI artifact step to publish a candidate `pubspec.lock` generated from this working branch using Flutter 3.50.2 (run #130 is the first run with this step; artifact and completion are pending at the time of this edit).
- [x] Change the manual APK workflow to require an already committed `pubspec.lock` and run `flutter pub get --enforce-lockfile`; it no longer generates a lockfile during the APK build.

## Latest CI verification snapshot

- Runs #128 (push) and #129 (pull request) completed successfully on the previous working-branch head: dependency resolution, static analysis, platform scaffolding/icon generation, and all 34 regression tests passed.
- Run #130 was triggered by the lockfile-candidate workflow change. Its final status and artifact must be checked before the candidate lockfile can be reviewed or committed.
- The older run #20 artifact inspected during this work came from `main` at commit `7983ffbbec249b673e115099fd6a7975ef0daf73`; it is **not** a valid lockfile candidate for this working branch and must not be committed here.
- No current-branch APK build has been dispatched. The manual workflow remains gated by explicit owner approval.

## Remaining source-readiness work

- [ ] Wait for run #130; confirm its dependency-resolution step succeeds and retrieve the candidate `pubspec.lock` artifact generated from this branch.
- [ ] Review the generated lockfile against this branch's `pubspec.yaml`; commit the exact generated file (never hand-author it).
- [ ] Run CI with the committed lockfile and verify `flutter pub get --enforce-lockfile` succeeds.
- [ ] Re-run analysis and all tests after the lockfile commit; review the remaining informational analyzer notices.
- [ ] Verify `logo.png` dimensions, transparency, and aspect ratio; confirm launcher assets are generated at correct densities.
- [ ] Generate and review native Android and iOS project scaffolding. Add and verify camera/photo usage descriptions for iOS.
- [ ] Add a macOS iOS build/test workflow when the iOS project is ready.
- [ ] Inspect all changed files and the complete PR diff again.
- [ ] Review the three commits by which `main` is ahead of this branch and the full branch divergence before considering any merge. Do not merge automatically.

## Product blockers — not solved by a debug APK

These are architectural requirements, not small CI fixes:

- FastAPI backend and documented API contract are absent from this repository.
- Owner authentication, TOTP/recovery, session/device management, and server-side authorization are absent.
- `shared_preferences` is plaintext/non-encrypted and is not approved for real customer data.
- Encrypted offline database and encrypted media handling are absent.
- Controlled sync, conflict resolution, idempotency, and immutable server-side audit are absent.
- Approved property/person/offer ownership models, lifecycle states, archive/recovery, and retention rules are not implemented here.
- Customer expiring/revocable share links and backend-enforced field/property access are absent.
- Full matching eligibility rules still need formal specification and implementation.

## APK authorization gate

The APK workflow remains manual-only and requires `build_approved=true` plus the explicitly approved source branch. A successful debug APK is not a production release and does not make the prototype safe for real data.
