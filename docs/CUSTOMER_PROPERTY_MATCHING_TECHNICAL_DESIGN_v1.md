# HOSSEINI Customer–Property Matching — Technical Design v1

**Status:** implementation-scoped design for the in-memory Flutter prototype  
**Date:** 2026-12-25  
**Authority:** derives from the Owner-approved product direction in CUSTOMER_PROPERTY_MATCHING_ARCHITECTURE_v1.md.

## 1. Scope and hard boundaries

This increment implements one deterministic domain service and two read-only match views:
- Customer need → eligible property offers.
- Property offer → customers and their matching needs.

It uses only the existing in-memory CustomerRecords and DemoRecords stores. It does not add persistence, API calls, backend code, database schema, migrations, synchronization, customer sharing, or real customer-data access. It does not create follow-ups, visits, messages, links, or customer-interest events. It does not call an LLM or the GitHub Agent.

## 2. Domain inputs

The matcher receives immutable snapshots:
- MatchNeedInput: canonical person ID/name, need ID, deal, property type, areas, budget, min/max size, active flag.
- MatchPropertyInput: physical property ID/title/type/neighborhood/size/status/verification status.
- MatchOfferInput: offer ID/property ID/deal/price/status.

The UI adapters translate the existing prototype records into these snapshots. The matcher does not import Flutter widgets or screen stores.

Current source model limitations:
- CustomerNeed has no lifecycle/status field. Existing needs are treated as active unless their owning customer profile is in the explicit «بدون نتیجه / بایگانی» stage; archived customers and their needs are excluded from active suggestions. Deleting a need removes it from the in-memory profile.
- The current property form has one free-text budget field and one area string; it does not encode mandatory vs preferred flags. For this MVP, each non-empty criterion is treated as a required constraint. This is intentionally conservative and must be revisited when the Owner approves a richer criterion catalogue.
- Rent budget is not safely comparable because the existing field does not separate deposit from monthly rent. The engine returns REVIEW_REQUIRED when a rent need contains a budget; it never converts deposit/monthly rent or invents a ratio.
- Sale budget is interpreted as a maximum price ceiling. A numeric amount with an explicit or implicit Toman unit is compared only when both sides contain one unambiguous amount; for an offer that explicitly labels both «قیمت کل» and «قیمت هر متر», only the labelled total price is compared. “قیمت توافقی” and other ambiguous multi-number strings remain unknown.
- Area values are interpreted as a list of acceptable exact neighborhood names separated by comma/Arabic comma/semicolon/slash/pipe or «و». Persian/Arabic letter variants and zero-width non-joiner spacing are normalized; broader neighborhood aliases are not inferred.
- Size values are integer square meters. Fractional or multi-number size strings are treated as unknown rather than concatenated into a different integer. Unknown or invalid values remain unknown; they are not zero.

## 3. Eligibility and outcome precedence

1. Inactive need, non-active offer, or property in an explicitly unavailable state (متوقف، بایگانی، ناموجود، فروخته‌شده، اجاره‌رفته) → EXCLUDED.
2. Required deal must match the offer deal.
3. Non-empty, non-نامشخص property type must match exactly.
4. Non-empty area list must contain the property's normalized neighborhood.
5. Present min/max size bounds must be valid and satisfied.
6. For sale only, a present budget is a maximum price ceiling; for rent it remains unknown pending a typed deposit/monthly-rent contract.
7. Property must be active. A non-active but not explicitly unavailable state is review-required.
8. Property verification must be تأییدشده; all other verification states are review-required.

Outcome precedence:
- Any known required failure → NOT_MATCHED.
- Otherwise, any required unknown/unverified criterion → REVIEW_REQUIRED.
- Otherwise → MATCHED.
- No numeric score or percentage is produced.
- Optional preferences are not implemented because the current CustomerNeed model has none. They cannot silently be inferred from descriptive text.

## 4. UI integration

- Under each customer need, a collapsible «املاک منطبق با این درخواست» section groups results by physical property and lists each matching offer separately.
- On property detail, «مشتریان منطبق با این فایل» groups results by canonical person and lists the exact need and offer that produced each candidate.
- Only MATCHED and REVIEW_REQUIRED candidates appear in suggestion views. NOT_MATCHED and EXCLUDED are not shown as suggestions.
- Tapping a property result opens the existing PropertyDetailScreen for the canonical property ID.
- Tapping a customer result opens the existing PersonProfileScreen for the canonical person ID.
- A match view is read-only and has no side effects.

## 5. Re-evaluation strategy

The prototype stores are in-memory and small. Each match view recomputes from current snapshots when either DemoRecords or CustomerRecords notifies listeners. This guarantees the view does not retain stale cached results after edits while avoiding a persisted candidate table or global background recomputation.

A future server implementation must replace this full in-memory evaluation with scoped queries/indexes, versioned inputs, stale-result detection, authorization, audit, and explicit API contracts. None of those are claimed here.

## 6. Test strategy

Unit tests cover:
- sale match when all known criteria pass and verification is confirmed;
- required deal/type/area/size/budget failures;
- unknown size/price and unverified property data;
- unknown rent budget without rent/deposit conversion;
- archived/inactive offers and inactive needs excluded;
- independent sale and rent offers on one property;
- multiple independent needs for one person retain their need IDs;
- Persian/Arabic digits and Toman magnitude parsing;
- outcome precedence (known failure beats unknown).

Widget tests cover both directions, canonical navigation targets, and read-only behavior.

## 7. Explicit non-goals

No database or backup changes; no migrations; no backend/API; no secure persistence; no real records; no numeric ranking; no rent/deposit ratio; no auto-contact/share/follow-up/visit; no status transitions; no GitHub Agent runtime integration; no APK/release/deployment.
