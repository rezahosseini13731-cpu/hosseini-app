# Source readiness checklist

Status date: 2026-12-14

This checklist tracks source preparation separately from APK creation. **No APK build is authorized by this document.**

## Completed on work/foundation-hardening

- [x] Keep all work off main.
- [x] Remove the unapproved fixed rent/deposit conversion ratio from prototype matching.
- [x] Remove score-based candidate ranking from the prototype.
- [x] Keep incomplete matching values separate from confirmed matches.
- [x] Stop silently selecting the first neighborhood or transaction option in forms.
- [x] Disable permanent property/client deletion in the prototype until archive, recovery, and audit behavior exists.
- [x] Add an in-app warning that prototype storage is not encrypted and real data must not be entered.
- [x] Add regression tests for known match, incomplete data, known mismatch, rent uncertainty, and transaction mismatch.
- [x] Require a manual workflow dispatch with build_approved=true before an APK build.
- [x] Make CI require a committed lockfile and successful dependency, analysis, and test steps before the APK step.
- [x] Document the actual repository limitations and Android/iOS gap.

## Required before source can be considered build-ready

- [ ] Generate pubspec.lock using Flutter 3.50.2 in the approved environment; review and commit it. Never hand-author it.
- [ ] Run flutter pub get --enforce-lockfile.
- [ ] Run flutter analyze and resolve all reported issues.
- [ ] Run flutter test and resolve all failures.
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

The workflow remains manual-only. Do not run it during source preparation. After every source-readiness checkbox above is completed and reviewed, ask the owner for explicit permission to create a debug APK. Only then dispatch the workflow with build_approved=true.

A successful debug APK is not a production release and does not make the prototype safe for real data.