# Source readiness checklist

Status date: 2026-12-14

This checklist tracks source preparation separately from APK creation. **This document does not itself authorize an APK build.**

## Completed on work/foundation-hardening

- [x] Keep all work off main.
- [x] Remove the unapproved fixed rent/deposit conversion ratio from prototype matching.
- [x] Remove score-based candidate ranking from the prototype.
- [x] Keep incomplete matching values separate from confirmed matches.
- [x] Stop silently selecting the first neighborhood or transaction option in forms.
- [x] Disable permanent property/client deletion in the prototype until archive, recovery, and audit behavior exists.
- [x] Add an in-app warning that prototype storage is not encrypted and real data must not be entered.
- [x] Add regression tests for known match, incomplete data, known mismatch, rent uncertainty, and transaction mismatch.
- [x] Require a manual workflow dispatch with build_approved=true and an explicitly approved source branch before an APK build.
- [x] Make CI resolve dependencies, generate a run-local pubspec.lock with Flutter 3.50.2, enforce it for the rest of the run, and upload it as a short-lived artifact.
- [x] Keep analyzer info messages visible without making them fatal; warnings and errors remain fatal.
- [x] Document the actual repository limitations and Android/iOS gap.
- [x] Add the missing Persian Material, Widgets, and Cupertino localization delegates to the active app.
- [x] Require explicit transaction selection in the property form instead of silently defaulting to sale; add regression coverage.

## Latest CI verification snapshot

- Run #20: dependency resolution succeeded.
- Run #20: `flutter analyze --no-fatal-infos` succeeded (13 informational deprecation notices remain; no analyzer warnings/errors blocked the run).
- Run #20: 12 of 15 tests passed; 3 widget tests failed in the shared test scrolling helper with `Bad state: No element`.
- Root cause: the helper searched for a `Scrollable` as a descendant of `ListView`, but Flutter's `Scrollable` is an ancestor of the list.
- The helper now uses `tester.ensureVisible`. The property form was also changed from a lazy `ListView` to an eager `SingleChildScrollView` + `Column`, ensuring all form validators are mounted when Save is pressed.
- New property creation now requires explicit selection of both the seven-category property type and sale/rent transaction type; a regression test covers both.
- Run #20 attempt 2: dependency resolution, static analysis, all 15 tests, and Android project generation succeeded with the latest working-branch changes.
- Run #20 attempt 2: Android debug APK build is still in progress; upload has not completed, so no APK artifact is confirmed yet.

## Required before source can be considered build-ready

- [ ] Generate pubspec.lock using Flutter 3.50.2, review it, and commit it for stable dependency resolution across builds. Never hand-author it.
- [ ] Verify `flutter pub get --enforce-lockfile` using the committed lockfile.
- [ ] Run `flutter analyze --no-fatal-infos`; resolve all warnings/errors and review remaining info messages.
- [ ] Run `flutter test` and resolve all failures.
- [ ] Verify logo.png dimensions, transparency, and aspect ratio; generate Android launcher assets at correct densities instead of copying one raw image to every density.
- [ ] Generate and review native Android and iOS project scaffolding. Add and verify camera/photo usage descriptions for iOS.
- [ ] Add a macOS iOS build/test workflow when the iOS project is ready.
- [ ] Inspect all changed files and the complete PR diff again.

## Product blockers — not solved by a debug APK

These are architectural requirements, not small CI fixes:

- FastAPI backend and documented API contract are absent from this repository.
- Owner authentication, TOTP/recovery, session/device management, and server-side authorization are absent.
- shared_preferences is plaintext/non-encrypted storage and is not approved for real customer data.
- Encrypted offline database and encrypted media handling are absent.
- Controlled sync, conflict resolution, idempotency, and immutable server-side audit are absent.
- Approved property/person/offer ownership models, lifecycle states, archive/recovery, and retention rules are not implemented here.
- Customer expiring/revocable share links and backend-enforced field/property access are absent.
- Full matching eligibility rules still need formal specification and implementation.

## APK authorization gate

The workflow remains manual-only and requires the owner approval input. A successful debug APK is not a production release and does not make the prototype safe for real data.
