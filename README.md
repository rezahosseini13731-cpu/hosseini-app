# HOSSEINI REAL ESTATE — Flutter mobile UI foundation

This private repository contains an early Flutter UI foundation for the HOSSEINI REAL ESTATE Android/iOS application. It is not a production-ready real-estate system.

## Current implementation

- Active Flutter entry point: lib/main.dart
- App setup and localization: lib/app/hosseini_app.dart
- Launch screen and shared assistant identity: lib/app/screens/launch_screen.dart and lib/core/widgets/hosseini_orb.dart
- Five-position navigation: Home, Files, centered Create (+), Customers, Follow-ups
- Tehran business date converted to Jalali for the Home and Follow-ups headers
- iOS-inspired page transition behavior applied consistently across Android and iOS
- Original HOSSEINI 3D head asset: logo.png
- Launcher icon configuration: flutter_launcher_icons in pubspec.yaml
- Current property/person flows, photo gallery, and validity/review/visit controls: lib/app/screens/record_flows.dart
- Generated iOS photo-library permission setup: tool/configure_platform_scaffolding.py
- Approved UI decisions: docs/APPROVED_UI_DESIGN_SPEC.md
- Latest detailed owner-approved UX decisions (Files, property detail gestures, registration wizard, field controls, Wheel Picker): docs/UX_DECISIONS_LOG_2026-12-15.md
- UI architecture and next increments: docs/UI_ARCHITECTURE.md

## UI and data status

The dashboard uses empty states instead of fabricated KPIs or sample appointments. The Create sheet shows five approved actions; property and customer forms are connected to the existing in-memory demo store. Visit, follow-up, and quick-note actions are not operational yet.

The active UI still uses mock/in-memory records. Data resets when the process ends. Selected property photos are referenced by local file paths only; they are not copied into durable app storage and may become unavailable if the operating system clears the picker cache. Property validity, last-reviewed, and last-visited fields are also process-memory-only. No real data persistence, encrypted media storage, backend upload, production authentication, authorization, sync, conflict resolution, audit service, customer link service, or AI provider is connected. Do not enter real customer, owner, or property information.

## Product architecture

The target is a Flutter mobile app for Android and iOS, backed by FastAPI. The server is the source of truth. Offline access must use encrypted local storage and controlled synchronization; conflicts must be preserved for an explicit owner decision. Customer access is through secure, expiring links that expose only information explicitly shared by the owner.

## Verification

A new Flutter CI workflow runs dependency resolution, Android/iOS project scaffolding, iOS photo-library usage-description configuration, launcher icon generation, static analysis, and regression tests on the working branch and pull requests. When generating local iOS scaffolding with `flutter create`, run `python3 tool/configure_platform_scaffolding.py` before building or running the app.

The latest full verification is [GitHub Actions run 49468305107](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49468305107): dependency resolution, Android/iOS scaffolding, launcher-icon generation, static analysis, and all 30 regression tests passed. This is CI validation, not a physical-device test or a distributable APK/IPA build.

The previous successful Android debug build was run against main, not the current UI work branch. No APK has been built from the current UI changes. iOS build validation remains outstanding. The committed dependency lockfile remains a pre-merge requirement.

## Local HOSSEINI AI synthetic test harness

A separate local-only harness is available at `sandbox/hosseini-ai-local-test`. It uses a deterministic mock parser and fictional fixtures to test the read-only tool boundary, calculations, matching evidence, and authorization checks. It is not an LLM quality test and does not connect to a provider, the Flutter app, FastAPI, or any database.

Requires Node.js 20+. Run `npm test` from that directory; `npm run demo` starts the command-line demo; `npm start` starts a temporary HTTP service bound only to `127.0.0.1:8787`. The local service has no real authentication and must not be exposed to a LAN, tunnel, or public host. See the harness README for exact restrictions. No real business data may be entered.

## Repository safety

1. Keep development on work/foundation-hardening and integrate only through a reviewed pull request.
2. Keep main untouched until reviewed and explicitly approved by the owner.
3. Never commit databases, backups, customer data, private media, secrets, signing keys, or local environment files.
4. Do not modify the approved reference database, backup, backend, or migrations during Flutter UI work.
5. Do not merge, publish, release, or deploy without explicit owner approval.
