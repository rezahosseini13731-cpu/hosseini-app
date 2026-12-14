# Interactive Record Flows — UI Increment

## Included
- In-memory demo record store for property and person records.
- Property search and sale/rent filters, detail view, create form, edit form, and required-field validation.
- Property forms expose conditional field groups for residential apartments, office/commercial, independent estates/villas, land, and old/participation properties.
- Residential apartments: building age, floor, building unit count, bedrooms, parking, elevator, and storage.
- Office/commercial: building age, floor, building unit count, ceiling height, parking, elevator, and storage. Ceiling height is deliberately not a generic field for every property.
- Independent estates/villas: land area, total building area, building age, frontage, and parking.
- Land: land area and frontage.
- Old/participation properties: land area, existing building area, frontage, and a separate owner participation-intent field.
- Old/participation records default participation intent to «نامشخص»; property classification never implies owner willingness to participate.
- Property-specific values are retained in the in-memory PropertyDetails value object and shown on the property detail screen.
- Person search and owner/customer role filters, detail view, create/edit form, and phone-format validation.
- A person may hold both owner and customer roles on the same record; phone numbers are not used to merge identities.
- Global create sheet opens the matching property or person form.
- UI smoke tests cover form navigation, required-field validation, conditional property fields, and the explicit unknown participation default.

## Data and safety boundary
The demo store is process-memory only. It is not a database, is not encrypted storage, and is not synchronized. Records reset when the app process ends. All seeded values are fictional. Do not enter real customer, owner, or property information. No destructive delete action is provided.

## Explicitly not implemented in this increment
- Real owner-to-property relationships, multiple owner records, ownership percentages, and the 100% share-total validation flow.
- Offer records and separate sale/rent offer lifecycles.
- Media upload, audit history, persistent local database, server API, offline sync, Jalali date engine, or task scheduling.

These excluded areas remain separate domain workflows. Owner identity must not be inferred from a phone number, ownership shares must not be silently normalized, and owner participation intent must remain independent from ownership.
