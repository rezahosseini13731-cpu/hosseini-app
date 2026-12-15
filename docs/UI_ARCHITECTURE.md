# HOSSEINI REAL ESTATE — UI Foundation

## Current UI increment
- Flutter Android/iOS app shell with Persian RTL and Material 3 themes.
- A short, text-free launch screen using the original HOSSEINI head artwork inside a restrained glass orb.
- The original head identity is reused for the floating assistant entry point and the app launcher icon configuration.
- Five-position bottom navigation: Home, Files, centered Create (+), Customers, Follow-ups.
- Calendar is part of Follow-ups, not a separate bottom-navigation destination.
- Home uses Tehran business date conversion to Jalali, a quiet daily-plan empty state, and compact operational sections without fabricated KPIs or sample records.
- App-wide page transitions use a consistent iOS-inspired motion treatment on Android and iOS.
- Create sheet lists the five approved quick actions. Property and customer forms are connected; visit, follow-up, and note actions are visibly present but are not yet operational.
- Files workspace now includes global search, sale/rent transaction filters, all seven always-visible category tiles and counts, selectable category filters, active-filter chips, a separate advanced-filter sheet, sort controls, card/list presentation, and an empty state.
- Property and offer records are now separate in-memory models. A property can own multiple sale/rent offers; the Files filter selects properties by linked offers without duplicating the physical property. Property status and each offer status are independent.
- Property detail shows linked offers and supports adding/editing each offer through a dedicated flow. Property editing no longer edits offer terms.
- Property detail now uses a shared-element Hero transition from the property card artwork into a larger detail hero. The hero overlays property title, neighborhood, area, category, and the primary linked offer terms. The current artwork remains a gradient/icon placeholder until approved property photos are connected.
- Property detail includes an owner/share section: multiple registered owner contacts can be linked with integer percentages; duplicate owners, non-owner contacts, invalid percentages, and totals above 100% are rejected. Totals below 100% are explicitly marked incomplete; no automatic normalization or inferred remainder is applied.
- Property detail includes an append-only, in-memory activity timeline for property creation/edits, owner-share changes, and offer creation/edits. Event timestamps are stored as UTC and displayed using the Tehran business-time offset and Jalali date.
- The current file cards use restrained visual placeholders, not actual property photography. Real media/cover-photo handling remains future work.

## Product boundaries
All active screens still use mock or in-memory UI state. No backend, production authentication, authorization, encrypted offline store, sync, conflict resolution, audit service, customer link service, or AI provider is connected. Do not enter real customer, owner, or property information.

## Existing functionality preserved
- Property/person in-memory create, edit, list, and detail flows.
- Seven approved property categories and explicit sale/rent selection in the current prototype form.
- Explicit category and transaction selection in the property form.
- Conservative matching prototype and regression tests.

## Files workspace limitations
- Category counts are derived from the current in-memory sample records, not production data.
- Search, category, transaction, sort, and layout controls are UI behavior over the current prototype records only.
- The current prototype stores `PropertyRecord`, `OfferRecord`, owner-share links, and property activity events in process memory only. Offer validation restricts transaction type, required price/terms, and transaction-specific statuses. Ownership validation enforces unique registered owners, integer shares from 1–100, and a maximum total of 100%; incomplete totals remain explicit. The activity timeline is not a durable audit log: events are lost when the process restarts and there is no server-side actor identity or tamper resistance.
- "Newest" and "recently updated" ordering currently use the prototype record ID as a temporary ordering proxy because the mock model has no creation/update timestamps. Price and area sorting parse the first numeric value from the current display strings; this must be replaced with typed numeric fields in the domain model.
- Card artwork is a gradient/icon placeholder until approved property media is connected.

## Verification
- GitHub Actions run [49464351142](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49464351142) completed successfully after owner-share management, the property activity timeline, and the shared-element property hero were added. Flutter dependency resolution, Android/iOS scaffolding and launcher-icon generation, static analysis, and all 24 regression tests passed.
- This is CI validation, not a device-tested release. Native iOS build validation, Android/iOS device layout review, reduced-motion verification, and a distributable APK/IPA build remain outstanding.
- The committed dependency lockfile remains a pre-merge requirement.

## Next UI increments
1. Property detail hero/media, approved photo handling, and shared-element transition.
2. Customer stages, unified timeline, expiring-link activity, and quick customer creation flow.
3. Follow-up records, calendar interactions, reminders, and visit flow.
4. HOSSEINI AI listening/processing/speaking states and owner approval interactions.
5. Replace process-memory Property/Offer models with approved typed persistence and server contracts only after security, audit, and sync design.
6. Review Android and iOS layouts on real target devices and verify reduced-motion behavior.
