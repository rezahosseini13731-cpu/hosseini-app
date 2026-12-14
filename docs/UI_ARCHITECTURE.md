# HOSSEINI REAL ESTATE — UI Foundation

## Delivered in this increment
- Modular Flutter entry point and application shell.
- Material 3 design tokens and light/dark themes.
- Persian RTL navigation and initial dashboard, property, people, calendar, and assistant screens.
- Reusable section heading and create-item bottom sheet.
- Previous prototype preserved under lib/legacy for reference.

## Important boundaries
All values and records shown in the new UI are mock content. The new active screens do not load or persist real data. The create-item sheet is a visual placeholder and does not save records. No backend, authentication, authorization, encrypted offline store, sync, conflict resolution, audit service, Jalali date engine, or AI provider is connected.

Do not enter real customer, owner, or property data into the old prototype. Its SharedPreferences persistence is not encrypted. The old prototype is retained only for source reference and regression-test continuity.

## Next increments
1. Run Flutter analysis and tests in the approved Flutter 3.50.2 environment.
2. Review screen layouts on target Android/iOS device sizes and both themes.
3. Build typed domain models and mock repositories, then implement property/person detail and edit flows.
4. Implement approved Jalali date handling and calendar interactions.
5. Connect only after secure backend and local-storage contracts are approved.
