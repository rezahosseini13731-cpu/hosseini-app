# HOSSEINI REAL ESTATE — Development Roadmap

This roadmap is the working order for implementation on the feature branch `work/foundation-hardening`. It is not authorization to merge, release, or change the reference database.

## Working rules
- Implement one coherent stage at a time and document its boundaries.
- Keep all work on `work/foundation-hardening`; do not merge to `main` without explicit owner approval.
- A debug APK is a test artifact only and requires a deliberate manual workflow dispatch with `build_approved=true`.
- Do not modify the approved reference database, backups, FastAPI backend, or migrations as part of UI-only work.
- Do not connect real data until encrypted local storage, server authorization, audit, and sync contracts are approved.
- Mark tests as passed only when the current commit has a successful CI result.

## Current implementation status
1. **Flutter UI foundation — verified in CI.** Persian RTL shell, Home, five-position navigation, assistant entry point, quick-create sheet, property/customer in-memory forms, and the initial follow-ups screen are implemented. The current UI remains a prototype.
2. **Files workspace — implemented and verified in CI.** Search, sale/rent filter, seven category tiles/counts, category selection, active-filter chips, advanced sort/search-scope sheet, card/list presentation, and empty state are present. Category and transaction filtering now use separate in-memory PropertyRecord and OfferRecord models, keeping one physical property in one result row even when it has multiple offers.
3. **Offer lifecycle prototype — implemented and verified in CI.** Property detail shows linked offers and supports adding/editing offers independently. Offer transaction types, required financial terms, and sale/rent-specific statuses are validated. Editing property details no longer edits offer terms. Property status and offer status remain separate.
4. **Ownership and property activity prototype — implemented and verified in CI run [49463527304](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49463527304).** Property detail can link multiple registered owner contacts with integer percentage shares. Duplicate/non-owner links and totals above 100% are rejected; totals below 100% remain explicitly incomplete. The append-only in-memory timeline records property creation/edits, owner-share changes, and offer creation/edits with UTC timestamps displayed in Tehran/Jalali time. This is not a durable audit log.
5. **Property photo gallery prototype — implemented and verified in CI run [49466736811](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49466736811).** Property detail can select multiple photos from the device gallery, display them in a grid, set/remove the cover, and reuse the cover in the Files card and detail Hero. Photo paths and gallery metadata are process-memory-only; no durable file copy, encrypted storage, upload, video, or share service exists. The CI scaffolding step applies the required iOS photo-library usage description. All 27 regression tests passed.
6. **Property validity and visit tracking — implemented and verified in CI run [49468305107](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49468305107).** Property detail exposes four explicit validity states and separate last-reviewed/last-visited timestamps. Changing validity, recording a review, and recording a physical visit are independent actions; the prototype does not infer one from another. These fields and events remain in memory only. All 30 regression tests passed.
7. **Known prototype limitations.** Counts and results use in-memory sample records. Properties without an available selected cover retain placeholder artwork. The "newest/recently updated" order uses ID as a temporary proxy, and price/area sorting parses display strings. These shortcuts must be replaced with typed fields and timestamps before production use.

## Ordered stages
1. **Property detail experience — shared-element hero and photo gallery prototype implemented and verified in CI run [49466736811](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49466736811).** Card-to-detail transition, title/location/area/primary-offer overlay, gallery selection, cover selection, and local photo display are in place. Real-device transition review remains outstanding. Current ownership, offers, media references, and local history are prototype workflows.
2. **Property/Offer persistence and audit** — migrate the current in-memory prototype models into the approved durable domain and add server-side immutable audit/event history only after storage, server, and sync contracts are approved. No production persistence or reference-database migration is authorized in this UI phase.
3. **Ownership domain hardening** — tracked in [Issue #2](https://github.com/rezahosseini13731-cpu/hosseini-app/issues/2): durable stable person IDs, ownership history, and persistence. The current prototype already validates unique registered owners, integer shares, under-100 incomplete, over-100 invalid, and no auto-normalization. Participation intent remains independent from ownership.
4. **Property validity and review — initial prototype implemented.** The current UI supports the four approved validity states and separate review/visit timestamps. Future work: field-level evidence/source references, durable history, reminders, and needs-update workflows based on explicit review rules.
5. **Customer workflow prototype — implemented and verified in CI run [49472107475](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49472107475).** The customer tab filters registered people by the customer role and opens a dedicated customer file. A customer can have multiple independent needs (sale/rent, property type, areas, budget, and optional area range), a separate workflow stage and priority, and a chronological in-memory activity timeline for explicit contacts, messages, notes, file-send entries, visits, negotiations, and stage/priority/need changes. Customer identity remains linked to the shared PersonRecord; no phone-based identity merge occurs. Flutter analysis and all 34 regression tests passed. This is not yet a complete unified timeline: person edits and phone-number history are not tracked, customer-link events are not connected, and all profile/activity data are process-memory-only.
6. **Follow-ups and calendar** — calls, reminders, visits, negotiations, Jalali calendar interactions, and visit flow.
7. **HOSSEINI AI experience** — ready/listening/processing/speaking states and owner approval interactions. Do not represent a mock UI as a connected AI provider.
8. **Quality and device gates** — CI analysis/tests for each increment; Android/iOS builds; real-device layout checks; accessibility and reduced-motion review.
9. **Backend and secure storage contracts** — only after domain approval: encrypted offline store, server source of truth, authorization, immutable audit, controlled sync, and explicit conflict resolution.
10. **Release readiness** — Android/iOS build verification and release checklist only after all prior gates and explicit owner approval.

## Current safety boundary
The current Flutter UI is a mock, process-memory-only prototype. It is not encrypted, persistent, or synchronized. Do not enter real owner, client, or property information. Do not modify the approved reference database or merge this branch without explicit approval.


## 2026-12-16 — Property Experience prototype increment

The first property-management experience increment is implemented and CI-verified:
- Property directory status filters, owner-aware search, cover thumbnails and explicit recency sorting.
- Preserved property hero with swipeable images and full-screen paged gallery.
- Collapsed media, validity, ownership, offer, specifications, notes and history sections.
- Independent offer histories, property updated timestamps and exact property-linked incoming/tasks.
- Flutter CI passed static analysis and 62 regression tests.

Still open for later increments: numeric area/price range search refinement, dedicated offer-detail navigation, customer portal intake/live matching, durable media and storage, video, maps, floor plans, LiDAR, 3D tours, and real-device validation.

Security and backend persistence remain deferred by explicit owner instruction. No real business data, APK/IPA release, merge or deployment is allowed at this stage.


## 2026-12-25 — Customer / Property matching architecture recorded

Owner-approved product direction is documented in [CUSTOMER_PROPERTY_MATCHING_ARCHITECTURE_v1.md](CUSTOMER_PROPERTY_MATCHING_ARCHITECTURE_v1.md): multiple independent active needs per customer, one deterministic shared matching service, offer-aware matching, and bidirectional navigation from property files and customer profiles. The current prototype supports multiple in-memory customer needs, but the shared matching engine and both result views are not yet implemented. Backend, persistence, real-data access, migrations, and APK work are outside this documentation increment and remain separately gated.
