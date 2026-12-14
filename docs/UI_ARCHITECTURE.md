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

## Product boundaries
All active screens still use mock or in-memory UI state. No backend, production authentication, authorization, encrypted offline store, sync, conflict resolution, audit service, customer link service, or AI provider is connected. Do not enter real customer, owner, or property information.

## Existing functionality preserved
- Property/person in-memory create, edit, list, and detail flows.
- Seven approved property categories and separate sale/rent transaction selection.
- Explicit category and transaction selection in the property form.
- Conservative matching prototype and regression tests.

## Verification
- The previous successful Android debug build was run against main, not the current UI work branch.
- This increment adds a PR/push CI workflow for static analysis and regression tests. The UI work is not considered verified until that workflow completes successfully on the current branch.
- Native Android/iOS project scaffolding is still generated during the manual build workflow; iOS build validation remains outstanding.
- The committed dependency lockfile remains a pre-merge requirement.

## Next UI increments
1. Files search, category tiles/counts, card/list switch, advanced filters, and offer-aware result behavior.
2. Property detail hero, owner and offer sections, history, and shared-element transition.
3. Customer stages, unified timeline, expiring-link activity, and quick customer creation flow.
4. Follow-up records, calendar interactions, reminders, and visit flow.
5. HOSSEINI AI listening/processing/speaking states and owner approval interactions.
6. Review Android and iOS layouts on real target devices and verify reduced-motion behavior.
