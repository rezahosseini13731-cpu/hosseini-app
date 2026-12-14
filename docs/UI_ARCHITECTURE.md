# HOSSEINI REAL ESTATE — UI Foundation

## Delivered in this increment
- Modular Flutter entry point and application shell.
- Material 3 design tokens and light/dark themes.
- Persian RTL navigation and initial dashboard, property, people, calendar, and assistant screens.
- Reusable section heading and create-item bottom sheet.
- Property/person in-memory create, edit, list, search, and detail flows.
- Conditional property field groups for residential apartment, office/commercial, independent estate/villa, land, and old/participation property records.
- Property classification and explicit owner participation intent are kept separate.
- Previous prototype preserved under lib/legacy for reference.

## Important boundaries
All values and records shown in the new UI are mock content. The new active screens do not load or persist real data. The create-item sheet opens in-memory forms only. No backend, authentication, authorization, encrypted offline store, sync, conflict resolution, audit service, Jalali date engine, or AI provider is connected.

Do not enter real customer, owner, or property data into the old prototype. Its SharedPreferences persistence is not encrypted. The old prototype is retained only for source reference and regression-test continuity.

## Next increments
1. Add explicit owner-to-property relations, multiple owners, ownership percentages, and strict 100% completeness validation without automatic normalization.
2. Model independent sale/rent offers and their separate lifecycle states.
3. Add property validity/source flags, review date, and visit status.
4. Run Flutter analysis and tests in the approved Flutter 3.50.2 environment.
5. Review screen layouts on target Android/iOS device sizes and both themes.
6. Connect only after secure backend and local-storage contracts are approved.
