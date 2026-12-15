# Source readiness checklist

Status date: 2026-12-15

This checklist tracks source preparation separately from APK creation. **This document does not authorize an APK build.** All changes remain on `work/foundation-hardening`; do not merge this branch into `main` without a separate review.

## Completed on work/foundation-hardening

- [x] Keep all work off `main`.
- [x] Remove the unapproved fixed rent/deposit conversion ratio from prototype matching.
- [x] Remove score-based candidate ranking from the prototype.
- [x] Keep incomplete matching values separate from confirmed matches.
- [x] Stop silently selecting the first neighborhood or transaction option in forms.
- [x] Disable permanent property/client deletion in the prototype until archive, recovery, and audit behavior exists.
- [x] Add an in-app warning that prototype storage is not encrypted and real data must not be entered.
- [x] Add regression tests for matching, incomplete data, and customer workflows.
- [x] Require a manual workflow dispatch with `build_approved=true` and an explicitly approved source branch before an APK build.
- [x] Keep analyzer info messages visible without making them fatal; warnings and errors remain fatal.
- [x] Add CI artifact publication for a candidate `pubspec.lock` generated from this working branch using Flutter 3.50.2.
- [x] Change the manual APK workflow to require an already committed `pubspec.lock` and run `flutter pub get --enforce-lockfile`.
- [x] Add a narrowly scoped CI step that commits the generated lockfile only on a push to `work/foundation-hardening`; it does not commit on pull-request events or other branches.

## Latest verified results

- CI run #133 on commit `5df1cee10402b105d688ca73ea83b85c51dc6eb3` completed successfully: dependency resolution, Android/iOS scaffolding and launcher icon generation, static analysis, and all 34 regression tests passed.
- CI run #133 generated and uploaded a candidate lockfile. The artifact was retrieved and inspected: `pubspec.lock`, 20,245 bytes, generated with Flutter 3.50.2. SHA-256: `f66360510d5b594acf615b417cf475cdd23e3d227a4b3449e724c9acea2db6b1`.
- The artifact from the older APK run #20 was from `main` and was explicitly excluded; it was not used as the working-branch candidate.
- The latest CI workflow commit is `4941226d28086668286e5efb220da590e1e542b3`. Its push-triggered CI run must be checked. The lockfile has not yet been confirmed committed to the branch.
- No current-branch APK build has been dispatched. The manual workflow remains gated by explicit approval and a source-branch input.

## Remaining source-readiness work

- [ ] Verify that the CI workflow commits the generated lockfile to `work/foundation-hardening`; verify the committed file hash equals the reviewed artifact hash above.
- [ ] Run CI against the committed lockfile and verify `flutter pub get --enforce-lockfile`, analysis, and all tests.
- [ ] Review remaining informational analyzer notices.
- [ ] Verify `logo.png` dimensions, transparency, and aspect ratio; confirm launcher assets are generated at correct densities.
- [ ] Generate and review native Android and iOS project scaffolding. Verify iOS camera/photo usage descriptions.
- [ ] Add a macOS iOS build/test workflow when the iOS project is ready.
- [ ] Inspect all changed files and the complete PR diff again.
- [ ] Resolve the three-commit divergence from `main only after inspecting the exact changes and conflicts. Do not rebase or merge automatically.

## Product blockers — not solved by a debug APK

- FastAPI backend and documented API contract are absent from this repository.
- Owner authentication, TOTP/recovery, session/device management, and server-side authorization are absent.
- `shared_preferences` is plaintext/non-encrypted and is not approved for real customer data.
- Encrypted offline database and encrypted media handling are absent.
- Controlled sync, conflict resolution, idempotency, and immutable server-side audit are absent.
- Approved property/person/offer ownership models, lifecycle states, archive/recovery, and retention rules are not fully implemented here.
- Customer expiring/revocable share links and backend-enforced field/property access are absent.
- Full matching eligibility rules still need formal specification and implementation.

## APK authorization gate

The APK workflow remains manual-only and requires `build_approved=true` plus the explicitly approved source branch. A successful debug APK is not a production release and does not make the prototype safe for real data.
