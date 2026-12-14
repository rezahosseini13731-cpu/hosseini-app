# HOSSEINI REAL ESTATE — Development Roadmap

This roadmap is the working order for implementation on the protected-by-process feature branch `work/foundation-hardening`. It is not authorization to merge, release, or change the reference database.

## Working rules
- Implement one coherent stage at a time and document its boundaries.
- Keep all work on `work/foundation-hardening`; do not merge to `main` without explicit owner approval.
- A debug APK is a test artifact only and requires a deliberate manual workflow dispatch with `build_approved=true`.
- Do not modify the approved reference database, backups, FastAPI backend, or migrations as part of UI-only work.
- Do not connect real data until encrypted local storage, server authorization, audit, and sync contracts are approved.
- Mark tests as written, not passed, unless they have actually run in the approved Flutter environment.

## Ordered stages
1. **Property file taxonomy and category forms** — seven approved categories (administrative, residential, commercial, multi-unit/income property, villa, land, old/redevelopment); sale/rent is a separate transaction dimension. Category filters and conditional fields are implemented. Persian localization delegates are registered. Both category and transaction now require explicit selection. CI run #20 passed analysis but 3 widget tests failed due an incorrect test scrollable finder; the helper and form scrolling/validation structure have been corrected. Run #20 attempt 2 has passed analysis, all tests, and Android project generation; the Android debug APK build is still in progress.
2. **Ownership domain** — tracked in [Issue #2](https://github.com/rezahosseini13731-cpu/hosseini-app/issues/2): stable person IDs, property-owner relationships, multiple owners, integer ownership shares, strict 100% completeness, under-100 incomplete, over-100 invalid, no auto-normalization. Participation intent is independent from ownership.
3. **Offer domain** — multiple independent offers per physical property; sale and rent lifecycle/statuses must not deactivate each other.
4. **Property validity and review** — source/verification flags, last reviewed/visited, needs-update workflow.
5. **People and relationship history** — preserve phone-number history; no identity merge by phone; one person may have multiple roles.
6. **Quality gate** — run `flutter analyze --no-fatal-infos` and `flutter test` on approved Flutter 3.50.2 environment; review both themes and Android/iOS layouts.
7. **Backend and secure storage contracts** — only after the domain is approved: encrypted offline store, server source of truth, authorization, audit, controlled sync, and explicit conflict resolution.
8. **Release readiness** — Android/iOS build verification and release checklist only after all prior gates and explicit approval.

## Current safety boundary
The current Flutter UI is a mock, process-memory-only prototype. It is not encrypted, persistent, or synchronized. Do not enter real owner, client, or property information.
