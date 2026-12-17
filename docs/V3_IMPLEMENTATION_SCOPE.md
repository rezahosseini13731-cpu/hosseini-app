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
- [ ] Increase “برنامه‌های امروز” and “پیگیری‌های مهم” cards without distorting smaller screens.
- [ ] Verify the active listing cards use the approved property-card visual treatment.
- [ ] CI and widget-test verification.

### C. Property files and forms

- [ ] Add direct archive action to a property file.
- [ ] Provide one shared archive entry for all property categories; preserve sold/rented/stopped/archived distinctions and history.
- [ ] Explain/rework validity and review indicators; do not silently delete or auto-archive records.
- [ ] Remove manually entered property case title. Derive display title from property type + transaction type; do not change DB schema.
- [ ] Neighborhood suggestions and an explicit add-neighborhood action; reuse newly added values during the current prototype session.
- [ ] Sale: separate total price and price per square meter.
- [ ] Rent: separate deposit and monthly rent.
- [ ] Build reusable Persian/Arabic digit parser and three-digit formatter; formatting must not change the underlying numeric value or decimal dimensions.
- [ ] Show monetary amount in Persian words beneath relevant price fields.
- [ ] Parking and elevator use exactly: دارد / ندارد / نامشخص wherever applicable.
- [ ] Property cards: image fills the photo area; lower information plaque overlaps the photo slightly; price is on the plaque, not over the image; remove the extra type heading above the card.
- [ ] Verify all property-form and card changes with focused tests.

### D. Customer and contact profiles

- [ ] Simplify the “ارتباطات و شماره‌های تماس” presentation without deleting phone numbers or contact history.
- [ ] Verify native phone and SMS app launching on both Android and iOS; do not claim support until native handlers are confirmed.
- [ ] Add Telegram and Instagram actions only when an exact handle or URL has been explicitly saved.
- [ ] Never infer social accounts from a phone number.
- [ ] Keep WhatsApp/Telegram/social actions unavailable when their exact account data is absent.
- [ ] Test profile actions and missing-data states.

### E. Follow-ups

- [x] Calendar icon is standalone and opens an in-app Jalali month grid.
- [x] “ثبت پیگیری” is positioned immediately below the calendar area.
- [x] Hide “ورودی‌های جدید” and its review list from the ordinary Follow-ups screen.
- [x] Preserve incoming items and their history in the underlying in-memory store; do not delete them.
- [x] “شخص مرتبط” and “ملک مرتبط” are free-text fields in both follow-up creation paths.
- [x] Free-text references are stored as descriptive notes only; canonical person/property IDs remain unset.
- [x] Surface save errors instead of failing silently.
- [ ] Run and pass regression tests for both dialog and modal-sheet save paths.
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
