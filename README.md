# HOSSEINI REAL ESTATE — Flutter client prototype

This repository is an early Flutter prototype, not the complete HOSSEINI REAL ESTATE product and not suitable for production use.

## Current repository scope

- Flutter prototype source: \`lib/main.dart\`
- Brand asset: \`logo.png\`
- Conservative matching regression tests: \`test/matching_test.dart\`
- Android debug-build workflow: \`.github/workflows/build-apk.yml\`
- The FastAPI backend is not included in this repository.
- No production authentication, server-authoritative data layer, encrypted offline store, controlled synchronization, conflict resolution, or audit service has been implemented or verified here.

## Security warning

The prototype stores property, client, and task records in \`shared_preferences\`. This is not encrypted storage. Property photos are copied into the app's documents directory without an encrypted media-storage or backup policy.

**Do not enter real customer, owner, or property information. Do not use this prototype operationally.**

The in-app warning and disabled record deletion are safeguards for the prototype; they do not make its storage secure. The app still lacks the approved archive, recovery, audit, and retention implementation.

## Matching behavior

The previous score/ratio presentation has been removed. The prototype now:
- rejects known transaction/area/size/budget contradictions;
- keeps missing values as incomplete rather than treating them as zero;
- does not apply an unapproved rent/deposit conversion ratio;
- does not rank candidates by a fabricated score.

This is only a conservative prototype rule, not the final matching engine. The full approved eligibility model still needs a formal specification and server-side implementation.

## Build policy

No APK is built automatically. The GitHub Actions workflow is manual-only and requires the explicit \`build_approved=true\` input. Before it can proceed, it also requires:
1. a reviewed \`pubspec.lock\` generated with Flutter 3.50.2;
2. successful \`flutter pub get --enforce-lockfile\`;
3. successful \`flutter analyze\`;
4. successful \`flutter test\`.

The lockfile is currently absent. Do not hand-write or invent it. Generate it in the approved Flutter 3.50.2 environment, review it, and commit it on the work branch. The workflow has intentionally not been run as part of this preparation.

The workflow creates an Android **debug APK only**, never a signed production release. The generated APK must not be used with real data. The Android launcher icon still needs a proper density-aware asset-generation step; the workflow deliberately no longer copies one raw PNG into every density folder.

## Android and iOS

The product target is Android and iOS. The current workflow only creates Android project files and an Android debug APK. iOS project scaffolding, camera/photo permission descriptions, and a macOS iOS build/test pass remain outstanding.

## Approved product architecture

The intended product is a mobile-first Flutter app for Android and iOS, backed by a FastAPI service. The server is the source of truth. Offline access must use encrypted local storage and controlled synchronization; conflicts must be preserved for an explicit owner decision. Customer access is through a secure, expiring link that exposes only information explicitly shared by the owner.

The current prototype is not evidence that these requirements have been implemented.

## Repository safety rules

1. Keep changes on a dedicated work branch and integrate only through a reviewed pull request.
2. Keep \`main\` untouched until reviewed and explicitly approved by the owner.
3. Never add reference databases, working databases, backups, customer data, secrets, signing keys, or private media.
4. Do not modify the approved reference database, backup, backend, or migrations during Flutter prototype hardening.
5. Do not build an APK, publish, release, deploy, or merge without the owner's explicit approval.
6. Treat every debug artifact as a temporary test artifact, not a release.
