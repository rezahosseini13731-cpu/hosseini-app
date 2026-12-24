# Property Experience — Implementation Report

**Date:** 2026-12-16  
**Branch:** `work/foundation-hardening`  
**Source commit:** `1ffec4fa2c65e4c8542d09736c5de333149f6b6a`  
**Status:** Implemented in the Flutter prototype; CI verified.

## Scope delivered

### Property directory
- Added property-status filtering in advanced filters: active, paused, sold, rented, unavailable, archived and all statuses.
- Search now includes property facts, offer terms/status, registered owner name/phone, validity status and the supported type-specific detail fields.
- List layout now uses the property's selected cover image when available, with a safe fallback.
- Newest and latest-updated sorting use explicit prototype timestamps; price and area sorting remain available.
- Category counts respect the selected status filter.

### Property detail
- Preserved the approved large rounded photo hero, gradient overlay and information hierarchy.
- Added a factual property-status label to the hero.
- The hero supports horizontal photo paging. Tapping it opens a full-screen gallery with paging, visible count, close control, pinch zoom and downward dismissal.
- Media thumbnails open the gallery at the selected image. The media section is collapsed by default and supports add, cover selection and removal.
- Owner, validity/review, property history, offer, property specifications and notes sections use collapsed-by-default progressive disclosure.
- Existing ownership rules remain: ownership only through explicit registered links; shares are not inferred or silently normalized.
- Property facts, source/validity, owner relationships and transaction offers remain separate.

### Offers and history
- Sale and rent offers remain independent records attached to one physical property.
- Each offer now has its own append-only prototype activity history for creation and edits, while the property timeline also records the related offer change.
- Property created/updated timestamps are maintained in the in-memory prototype. Any factual property activity refreshes updated time, so latest-updated sorting reflects owner, validity, media and offer changes.

### Connected customers and work
- Added a compact «مشتریان مرتبط و درخواست‌ها» accordion to the property record.
- It shows only incoming items and tasks explicitly linked to that exact property.
- Rows show the canonical person and exact offer context where those links exist.
- Task rows open the authoritative full Follow-up record.
- Converted incoming items are not repeated beside the task created from them.
- No customer interest is inferred from file sharing, opening a record or an unanswered interaction.

## Regression evidence

Flutter CI run [#49846712158](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49846712158) completed successfully:
- Flutter 3.50.2 dependency lockfile verification: passed.
- Android/iOS CI scaffolding generation: passed.
- Static analysis: passed.
- Regression tests: **62 passed**.

The tests include explicit property created/updated timestamps and independent offer history. The UI regression test was updated to open the now-collapsed media, validity and offer sections before interacting with their controls.

## Deliberate limitations

- Property, offer, ownership, activity, customer relations and Follow-up records are still process-memory-only. They can be lost when the app process ends.
- Image references remain local file paths. No durable media copy, encryption, server upload, backup, or video support was added.
- Incoming work in this prototype is manually recorded. Customer-portal intake and live matching suggestions are not connected.
- There is no dedicated offer-detail route; offer context remains inside the property record and linked Follow-up detail.
- No map, LiDAR, floor-plan editor, 3D tour, virtual tour or external area-data integration was added.
- No APK/IPA build, physical-device validation, release or deployment was performed.

## Security and data boundary

No authentication, authorization, encryption, backend, API, database, migration, sync or security-hardening work was performed. The owner explicitly deferred the security phase. The prohibition on real customer/property data remains in force.

## Repository boundary

PR #1 remains Open / Draft / Unmerged. No merge to `main`, release or deployment was performed.


## Regression follow-up — 2026-12-16

The earlier 62-pass result above belongs to CI run #49846712158 and its earlier source head. It does **not** establish that the later adjacent-property swipe correction passed.

- Source head `3130b91b6a1b3fea7d0e4dd5eb7bc984ce444d26` had a failing CI run [#49862914395](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49862914395): static analysis passed; **62 tests passed and 1 failed**. The failing test was the adjacent-property horizontal swipe test; the second property's title was not found after the gesture.
- Source inspection found the recognizer attached outside the nested photo hero/gallery. The test's previous gesture origin was the center of the whole ListView and did not explicitly target the area below the hero.
- Test-only correction commit: `a3467a6709ed45ab4483c93bd61e6da07379a0c5`. The test now starts both swipe directions at `Offset(240, 520)`, explicitly below the hero. No production widget code was changed in this correction.
- Follow-up CI run [#49865188932](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49865188932) was **in progress** when this note was written. Its result is intentionally not claimed here; consult the linked run and the Master Handoff's latest append-only entry for the final outcome.

The security/data boundary and all prototype limitations above remain unchanged. PR #1 remains Open / Draft / Unmerged; no release or deployment.
