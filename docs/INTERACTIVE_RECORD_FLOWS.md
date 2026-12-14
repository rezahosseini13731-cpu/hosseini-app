# Interactive Record Flows — UI Increment

## Approved property taxonomy
The property file taxonomy is seven categories, separate from the transaction type:
1. Administrative (اداری)
2. Residential (مسکونی)
3. Commercial (تجاری)
4. Multi-unit / income property (مستغلات)
5. Villa / independent home (ویلایی)
6. Land (زمین)
7. Old / redevelopment property (کلنگی)

Sale and rent remain transaction choices, not property categories. The property list provides independent transaction and category filters.

## Category-specific form fields
- Administrative: building age, floor, parking notes, and elevator.
- Residential: building age, floor, room count, parking, elevator, and storage.
- Commercial: use, goodwill status/amount, frontage, doorway width, main ceiling height, and clear height below a suspended ceiling.
- Multi-unit / income property: unit count, total built area, and current rental income.
- Villa / independent home: land area, building area, floor count, yard area, and parking.
- Land: land area, frontage, length, width, and land use.
- Old / redevelopment: land area, existing building area, frontage, plot dimensions, existing floor count, building age, and a separate participation-intent field.

Old / redevelopment classification never implies owner willingness to participate. Participation intent defaults to «نامشخص».

## Other interactive flows
- In-memory demo record store for property and person records.
- Property search, category and sale/rent filters, detail view, create/edit form, and validation.
- Property-specific values are retained in PropertyDetails and shown on the property detail screen.
- Person search and owner/customer role filters, detail view, create/edit form, and phone-format validation.
- A person may hold both owner and customer roles on the same record; phone numbers are not used to merge identities.

## Data and safety boundary
The demo store is process-memory only. It is not a database, is not encrypted storage, and is not synchronized. Records reset when the app process ends. All seeded values are fictional. Do not enter real customer, owner, or property information. No destructive delete action is provided.

## Explicitly not implemented
- Owner-to-property relations, multiple owners, ownership percentages, and strict 100% completeness validation.
- Independent sale/rent offer records and their separate lifecycle states.
- Media upload, audit history, persistent local database, server API, offline sync, Jalali date engine, or task scheduling.

Owner identity must not be inferred from a phone number, ownership shares must not be silently normalized, and owner participation intent must remain independent from ownership.
