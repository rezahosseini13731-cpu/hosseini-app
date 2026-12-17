# HOSSEINI REAL ESTATE — Version 3 Implementation Scope

**Date:** 2026-12-17  
**Status:** Owner-approved scope; implementation and verification tracked separately  
**Working branch:** `work/foundation-hardening`  
**Pull request:** #1 — Draft, open, unmerged

This document is the consolidated Version 3 delivery checklist. It is not a release authorization. Items are not considered complete merely because they appear in this document or have been committed; each item must pass its focused tests and CI before being marked VERIFIED.

## Guardrails

- Mobile-first Flutter Android/iOS remains the primary product.
- Work in this increment is limited to the UI prototype and in-memory workflows.
- Do not modify FastAPI/backend, database schema, migrations, database files, backups, production settings, secrets, or credentials.
- Do not create APK/IPA, publish, deploy, release, or merge the PR without separate explicit approval.
- Never use real customer/property data in this prototype. Current in-memory records and preferences are not secure durable storage.
- Unknown values remain unknown; do not convert unknown parking/elevator values to false.
- Free-text references in a follow-up are descriptive notes only; they must not create or mutate canonical person/property records.

## Version 3 scope

### A. App shell and navigation

- [x] Five primary destinations remain: Home, Files, Create (+), Customers, Follow-ups.
- [x] Customer navigation label is “مشتری‌ها”; icon-only dock labels remain accessible through semantics/tooltips.
- [x] Floating capsule navigation and separate AI entry remain distinct.
- [ ] Verify dock and assistant hit targets at compact and standard viewport sizes.
- [ ] Verify assistant transition behavior and reduced-motion handling.

### B. Home dashboard

- [x] Daily quote appears outside a bordered card below the HOSSEINI brand area.
- [x] Owner-provided quote is included: «تا وقتی که می‌تونی بلند بشی، یعنی هنوز می‌تونی ادامه بدی.»
- [x] Replace “فایل‌های اخیر” with “آگهی‌های فعال”.
- [x] Active listing cards are horizontally swipeable.
- [x] Increase “برنامه‌های امروز” and “پیگیری‌های مهم” cards slightly with a 76px minimum height and balanced padding.
- [ ] Verify the active listing cards use the approved property-card visual treatment.
- [x] CI and widget-test verification for dashboard content, daily quote, and active-listing cards.

### C. Property files and forms

- [x] Add direct archive action to a property file with explicit confirmation and activity history.
- [x] Provide one shared archive entry for all property categories; preserve sold/rented/stopped/archived distinctions and history. CI verification pending.
- [ ] Explain/rework validity and review indicators; do not silently delete or auto-archive records.
- [x] Remove manually entered property case title. Derive display title from property type + transaction type for new and edited records; no DB schema change.
- [x] Neighborhood suggestions and an explicit add-neighborhood action; new values are reusable in the current prototype session.
- [x] Sale: separate total price and price per square meter.
- [x] Rent: separate deposit and monthly rent.
- [x] Add reusable Persian/Arabic digit parser, three-digit formatter and integer amount-to-words helper; numeric parsing accepts grouped values and preserves decimals.
- [x] Reject completely empty property drafts; allow partial drafts only when at least one meaningful field or attachment is present.
- [x] Show monetary amount in Persian words beneath relevant price fields.
- [x] Parking and elevator use exactly: دارد / ندارد / نامشخص wherever applicable, including office parking.
- [x] Property cards: photo fills the card area; lower information plaque overlaps the photo and leaves a narrow photo strip visible; price is on the plaque; separate type badge removed.
- [x] CI and widget-test verification for property creation, rent price fields, in-session drafts, archive actions, property cards and media.
- [x] Focused automated tests cover the current property form and card workflows; visual owner acceptance remains separate.

### D. Customer and contact profiles

- [x] Simplify the contact history presentation without deleting phone numbers or contact history.
- [ ] Verify native phone and SMS app launching on both Android and iOS; platform handlers could not yet be confirmed in the current repository snapshot.
- [x] Add Telegram and Instagram handle fields and show icons only when an exact handle/URL is explicitly saved.
- [x] Never infer social accounts from a phone number.
- [x] Do not show social icons when exact account data is absent.
- [ ] Verify external URL opening on Android and iOS; the MethodChannel action currently fails gracefully if a native handler is unavailable.
- [x] Automated profile, role, phone-validation, social-handle-preservation and missing-data workflow tests.

### E. Follow-ups

- [x] Calendar icon is standalone and opens an in-app Jalali month grid.
- [x] “ثبت پیگیری” is positioned immediately below the calendar area.
- [x] Hide “ورودی‌های جدید” and its review list from the ordinary Follow-ups screen.
- [x] Preserve incoming items and their history in the underlying in-memory store; do not delete them.
- [x] “شخص مرتبط” and “ملک مرتبط” are free-text fields in both follow-up creation paths.
- [x] Free-text references are stored as descriptive notes only; canonical person/property IDs remain unset.
- [x] Surface save errors instead of failing silently.
- [x] Run and pass regression tests for both dialog and modal-sheet save paths.
- [ ] Verify calendar month boundaries, selection, and compact-screen layout.

### F. Customer-facing and future scope

- [ ] Keep customer access restricted to explicitly shared records; no separate customer app in this increment.
- [ ] Do not implement AI provider execution, customer authentication, encrypted persistence, sync, or backend integration in this UI-only increment.
- [ ] 3D tours, floor plans, and separate ad-management workspace remain future scope.

## Acceptance and handoff rules

1. Every [x] item above means implemented in the working branch, not yet necessarily verified.
2. Only mark an item VERIFIED after its focused tests and the relevant GitHub Actions run pass.
3. Record unresolved failures and skipped tests explicitly.
4. Update the owner-feedback plan, UI architecture, and project handoff when a feature's status changes.
5. Keep PR #1 Draft/open/unmerged. No APK/IPA, release, publish, or deployment is included in Version 3 preparation.


## Verification history — 2026-12-17

### First manual run against the default branch

- Run `50142185157` failed at dependency lockfile verification because the run tested `main`, not the intended working source.
- The default-branch workflow was updated in commit `590dec97e9a3a71071f10fd967ec3131f2ea0cd1` with a required source-branch choice and default `work/foundation-hardening`.
- This workflow change on `main` does not merge product code and does not build an APK.

### First run against the selected working source

Run `50142940150`:
- Dependency lockfile verification: PASS.
- Temporary Android/iOS scaffolding and launcher icon generation: PASS.
- Static analysis: PASS.
- Regression tests: **74 passed, 11 failed**.
- Overall: FAIL.

The 11 failures exposed compact dashboard/customer dropdown overflows, Create sheet title mismatch, test scrolling-helper selection, off-screen assistant hit target, repeated-label assertion assumptions, Snackbar overlap between follow-up validation paths, and the monthly rent field visibility in its widget test.

### Corrective commits — verified by final CI run

- `676efb1c7ed4ac9df2e78866ea4423c8dbe92bcd`: dashboard header width constraint.
- `98dc2da782b2bbe0e3767b8d54ef225c58ed65c6`: Create heading updated to «ایجاد مورد جدید» and assistant entry moved beside the navigation capsule with a stable key.
- `0e6488797642864895a86c5c2ecfcfc63282881b`: customer-stage dropdown made width-safe.
- `5383b401392c59448019493bf736be1c842ec126`: target-aware Scrollable selection, repeated-label expectations, and monthly rent field visibility.
- `87235b8d6c33ac6211e8a3f48dd56d40890d56dd`: follow-up Snackbar timing isolated in the test.

Final verification is recorded below: run `50147673803` completed successfully against code commit `3fe304e3f6f6c53c95e011c6c7502b792960e3ae`, with 85 tests passed and no test failures. This verifies the automated correction set only; remaining native, device, persistence, security, backend and visual acceptance items remain separate.

The GitHub Actions workflow runs dependency verification, temporary platform scaffolding, static analysis, and regression tests only. It does not create an APK. Native Android/iOS external-app actions remain separately unverified.


## Final CI gate — PASS (2026-12-17)

Run `50147673803` completed successfully on code commit `3fe304e3f6f6c53c95e011c6c7502b792960e3ae`:

- Dependency lockfile verification: PASS.
- Temporary Android/iOS scaffolding and icon generation: PASS.
- Static analysis: PASS.
- Regression tests: **85 passed, 0 failed**.
- Overall CI: **SUCCESS**.

The corrective items recorded above are now verified by this automated run. This does not mark untested real-device/native actions, persistence, security, backend integration, synchronization, or all visual acceptance items as complete. APK/IPA build, merge, release, publish and deploy remain outside scope without separate explicit approval.
