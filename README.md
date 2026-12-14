# HOSSEINI REAL ESTATE — Flutter mobile UI foundation

This private repository contains an early Flutter UI foundation for the HOSSEINI REAL ESTATE Android/iOS application. It is not a production-ready real-estate system.

## Current structure

- Active app entry point: `lib/main.dart`
- App setup and navigation: `lib/app/`
- Shared Material 3 themes: `lib/core/theme/hosseini_theme.dart`
- Reusable UI components: `lib/core/widgets/`
- Initial dashboard, calendar, and assistant screens: `lib/app/screens/screens.dart`
- In-memory property/person list, detail, create, and edit flows: `lib/app/screens/record_flows.dart`
- Archived earlier prototype: `lib/legacy/prototype_app.dart`
- Conservative matching regression tests: `test/matching_test.dart`
- UI architecture notes: `docs/UI_ARCHITECTURE.md`
- Brand asset: `logo.png`
- Manual Android debug workflow: `.github/workflows/build-apk.yml`

## UI status

The current active UI is a modular visual foundation with Persian RTL navigation, Material 3 light/dark themes, and first-pass screens. All property records, people, counts, dates, and tasks shown in the UI are mock values. The create-item sheet opens validated property/person forms. Records exist only in process memory and reset when the app process ends; no permanent save occurs.

The old prototype is retained for reference and matching-test continuity. It used `shared_preferences` for plaintext storage and copied photos to app documents without an approved encrypted media policy. **Do not enter real customer, owner, or property information into that prototype.**

## Not implemented or verified

- FastAPI backend and server-authoritative data access
- Production authentication, TOTP, recovery, authorization, and session management
- Encrypted offline database and encrypted media storage
- Controlled synchronization and owner-mediated conflict resolution
- Immutable audit trail, archive/recovery, and retention enforcement
- Final matching eligibility specification and server-side matching
- Real property/person create, edit, detail, and archive flows
- Functional Jalali calendar, holidays, reminders, and notification center
- Connected HOSSEINI AI provider and approval workflow
- iOS project scaffolding, platform permission review, and macOS build validation

The current UI must not be used operationally or with real customer data.

## Matching prototype

The conservative matching helper rejects known contradictions, keeps missing values incomplete, and does not apply an unapproved rent/deposit conversion ratio. It is not the final matching engine.

## Build and verification policy

No APK is built automatically. The GitHub Actions workflow is manual-only and requires `build_approved=true`. It also requires a reviewed `pubspec.lock`, successful `flutter analyze`, and successful `flutter test`. The lockfile must be generated and reviewed using Flutter 3.50.2; do not hand-write it.

The workflow creates an Android debug APK only. It has not been run as part of this UI increment. Do not trigger it, merge the PR, publish, release, or deploy without explicit owner approval.

## Product architecture

The target is a Flutter mobile app for Android and iOS, backed by FastAPI. The server is the source of truth. Offline access must use encrypted local storage and controlled synchronization; conflicts must be preserved for an explicit owner decision. Customer access is through secure, expiring links that expose only information explicitly shared by the owner.

## Repository safety

1. Keep development on a dedicated work branch and integrate only through a reviewed pull request.
2. Keep `main` untouched until reviewed and explicitly approved by the owner.
3. Never commit databases, backups, customer data, private media, secrets, signing keys, or local environment files.
4. Do not modify the approved reference database, backup, backend, or migrations during Flutter UI work.
5. Do not build an APK, publish, release, deploy, or merge without explicit owner approval.
