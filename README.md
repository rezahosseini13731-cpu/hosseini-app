# HOSSEINI REAL ESTATE — Flutter app

This repository currently contains the **early Flutter client prototype** for HOSSEINI REAL ESTATE. It is not yet the complete or production-ready system.

## Current repository scope

- Flutter application source: `lib/main.dart`
- App branding asset: `logo.png`
- Android debug build workflow: `.github/workflows/build-apk.yml`
- The FastAPI backend is **not currently included in this repository**.
- No production authentication, server-authoritative data layer, encrypted offline store, controlled synchronization, or conflict-resolution implementation has been verified in this repository.

## Important security limitations

The current prototype stores property, client, and task records with `shared_preferences`. This is not an encrypted database and must not be treated as suitable storage for real customer or business-sensitive information.

Property photos are copied into the app's documents directory. The current code does not establish an encrypted media-storage or backup policy.

**Do not use this prototype with real customer data or as a production system.** Do not commit databases, backups, credentials, signing keys, real customer records, or private media. The repository's `.gitignore` excludes common local database and secret-file patterns, but ignore rules are not a substitute for reviewing every commit.

## Build status

The GitHub Actions workflow produces a **debug APK** for development/testing only. It does not create a signed production release.

- Flutter version: 3.50.2
- Runner: GitHub-hosted Ubuntu
- Trigger: manual `workflow_dispatch`
- Artifact retention: 7 days
- GitHub Actions are pinned to full commit SHAs.

### Dependency reproducibility is not complete

At the time this README was written, `pubspec.lock` is absent from the repository. The current workflow therefore runs `flutter pub get` without `--enforce-lockfile`. This permits dependency resolution to change between builds.

Before treating CI builds as reproducible, generate and review `pubspec.lock` using the approved Flutter environment, commit it, and then change CI to `flutter pub get --enforce-lockfile`. Do not invent or hand-write a lockfile.

## Approved product direction

The intended product is a mobile-first Flutter app for Android and iOS, backed by a FastAPI service. The server is the source of truth. Offline access must use encrypted local storage and controlled synchronization; conflicts must be surfaced for an explicit owner decision rather than silently overwritten.

The current prototype is not evidence that these requirements have been implemented.

## Working rules for this repository

1. Keep development changes on a dedicated work branch and integrate through a reviewed pull request.
2. Keep the default `main` branch untouched until changes are reviewed and explicitly approved.
3. Never add the reference database, working databases, backups, customer data, secrets, or local signing material.
4. Do not change database schemas, migrations, or backend behavior as part of Flutter-only maintenance.
5. Treat debug APKs as test artifacts, not releases.
