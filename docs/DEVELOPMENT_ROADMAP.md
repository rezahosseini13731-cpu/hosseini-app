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
3. **Offer lifecycle prototype — implemented, CI run [49412475211](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49412475211) passed static analysis and regression tests on the current branch.** Property detail shows linked offers and supports adding/editing offers independently. Offer transaction types, required financial terms, and sale/rent-specific statuses are validated. Editing property details no longer edits offer terms. Property status and offer status remain separate.
4. **Known prototype limitations.** Counts and results use in-memory sample records. Property cards use placeholder artwork, not property photos. The "newest/recently updated" order uses ID as a temporary proxy, and price/area sorting parses display strings. These shortcuts must be replaced with typed fields and timestamps before production use.

## Ordered stages
1. **Property detail experience** — hero/media presentation, primary information, supplementary details, owners and ownership shares, full offer management, history, and shared-element transition.
2. **Property/Offer persistence and audit** — migrate the current in-memory prototype models into the approved durable domain and add audit/event history only after storage, server, and sync contracts are approved. No production persistence or reference-database migration is authorized in this UI phase.
3. **Ownership domain** — tracked in [Issue #2](https://github.com/rezahosseini13731-cpu/hosseini-app/issues/2): stable person IDs, property-owner relationships, multiple owners, integer ownership shares, strict 100% completeness, under-100 incomplete, over-100 invalid, no auto-normalization. Participation intent is independent from ownership.
4. **Property validity and review** — source/verification flags, last reviewed/visited, needs-update workflow.
5. **Customer experience** — quick creation stages, customer needs, distinct stage/priority/activity, unified timeline, phone-number history, no identity merge by phone alone, and expiring-link activity with privacy safeguards.
6. **Follow-ups and calendar** — calls, reminders, visits, negotiations, Jalali calendar interactions, and visit flow.
7. **HOSSEINI AI experience** — ready/listening/processing/speaking states and owner approval interactions. Do not represent a mock UI as a connected AI provider.
8. **Quality and device gates** — CI analysis/tests for each increment; Android/iOS builds; real-device layout checks; accessibility and reduced-motion review.
9. **Backend and secure storage contracts** — only after domain approval: encrypted offline store, server source of truth, authorization, immutable audit, controlled sync, and explicit conflict resolution.
10. **Release readiness** — Android/iOS build verification and release checklist only after all prior gates and explicit owner approval.

## Current safety boundary
The current Flutter UI is a mock, process-memory-only prototype. It is not encrypted, persistent, or synchronized. Do not enter real owner, client, or property information. Do not modify the approved reference database or merge this branch without explicit approval.
