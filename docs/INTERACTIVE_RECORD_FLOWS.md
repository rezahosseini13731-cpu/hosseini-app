# Interactive Record Flows — UI Increment

## Included
- In-memory demo record store for property and person records.
- Property search and sale/rent filters, detail view, create form, edit form, and required-field validation.
- Person search and owner/customer role filters, detail view, create/edit form, and phone-format validation.
- A person may hold both owner and customer roles on the same record; phone numbers are not used to merge identities.
- Global create sheet now opens the matching property or person form.
- UI smoke tests cover form navigation and required-field validation.

## Data and safety boundary
The demo store is process-memory only. It is not a database, is not encrypted storage, and is not synchronized. Records reset when the app process ends. All seeded values are fictional. Do not enter real customer, owner, or property information. No destructive delete action is provided.

## Not included in this increment
No real ownership relations, percentage shares, offers, media upload, audit history, persistent local database, server API, offline sync, Jalali date engine, or task scheduling. These require their approved domain and security contracts.
