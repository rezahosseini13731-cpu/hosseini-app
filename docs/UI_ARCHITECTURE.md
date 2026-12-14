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
CI run #14 on Flutter 3.50.2 passed static analysis when analyzer info messages were treated as non-fatal. Widget tests then exposed missing Persian localization delegates. The delegates have been added to the active app; the full test suite and Android debug build still need a fresh run.

## Next increments
1. Re-run the complete Flutter test suite and fix any remaining failures.
2. Review screen layouts on target Android/iOS device sizes and both themes.
3. Add explicit owner-to-property relations, multiple owners, ownership percentages, and strict 100% completeness validation without automatic normalization.
4. Model independent sale/rent offer records and their separate lifecycle states.
5. Add property validity/source flags, review date, and visit status.
6. Connect only after secure backend and local-storage contracts are approved.
