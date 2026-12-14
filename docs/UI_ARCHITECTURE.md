# HOSSEINI REAL ESTATE — UI Foundation

## Delivered in this increment
- Modular Flutter entry point and application shell.
- Material 3 design tokens and light/dark themes.
- Persian RTL navigation and initial dashboard, property, people, calendar, and assistant screens.
- Persian Material, Widgets, and Cupertino localization delegates registered for the active `fa` locale.
- Property transaction type is required and is never silently defaulted to sale.
- Property/person in-memory create, edit, list, search, and detail flows.
- Approved seven-category property taxonomy: administrative, residential, commercial, multi-unit/income property, villa/independent home, land, and old/redevelopment.
- Transaction type (sale/rent) remains independent from property category.
- Independent property-category filter and transaction filter on the property list.
- Conditional category-specific fields, including commercial main/clear ceiling heights and doorway width, plus separate old-property participation intent.
- Property classification and explicit owner participation intent are kept separate.

## Important boundaries
All values and records shown in the new UI are mock content. The new active screens do not load or persist real data. No backend, authentication, authorization, encrypted offline store, sync, conflict resolution, audit service, Jalali date engine, or AI provider is connected.

Do not enter real customer, owner, or property data into the old prototype. Its SharedPreferences persistence is not encrypted. The old prototype is retained only for source reference and regression-test continuity.

## Verification status
CI run #20 on Flutter 3.50.2 passed dependency resolution and static analysis, but 3 of 15 tests failed because the shared test helper looked for a Scrollable below a ListView instead of above it. The test helper now uses `tester.ensureVisible`. The property form also now uses an eager scroll view so all required fields are included in validation, and new records require explicit property-category and transaction selections. Run #20 attempt 2 has now passed dependency resolution, static analysis, all tests, and Android project generation. The Android debug APK build is still running; artifact upload is not yet confirmed.

## Next increments
1. Re-run the complete Flutter test suite and fix any remaining failures.
2. Review screen layouts on target Android/iOS device sizes and both themes.
3. Add explicit owner-to-property relations, multiple owners, ownership percentages, and strict 100% completeness validation without automatic normalization.
4. Model independent sale/rent offer records and their separate lifecycle states.
5. Add property validity/source flags, review date, and visit status.
6. Connect only after secure backend and local-storage contracts are approved.
