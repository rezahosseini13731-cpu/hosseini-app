# HOSSEINI REAL ESTATE — Project Master Handoff

**Document status:** Owner-requested project entry point; maintained as a living handoff.  
**Snapshot date:** 2026-12-19 (latest verified CI run #933 passed; see the dated update below)  
**Repository:** `rezahosseini13731-cpu/hosseini-app`  
**Working branch:** `work/foundation-hardening`  
**Current pull request:** [#1 — Foundation hardening and CI preparation](https://github.com/rezahosseini13731-cpu/hosseini-app/pull/1)  
**PR state at last check:** Open, Draft, not merged.  
**Last repository snapshot checked:** 2026-12-19; latest verified branch commit: `ed8e79da0bbcccfb5d1b4acb2d0da2968d4081fc`; latest CI run: `50470627355` (run #933, SUCCESS; static analysis passed and 92 regression tests passed).  
**Important:** This document is a product and project handoff, not a claim that every approved requirement is implemented or that the current source has just passed a complete engineering audit.

---

## 1. Read this first — purpose of this document

This file is the main entry point for any person or AI agent joining the HOSSEINI REAL ESTATE project.

It explains:
- what product is being built and why;
- the important stages of the project's evolution;
- which owner decisions are approved and which are still open;
- what the repository currently contains and what it does not contain;
- the safety and approval boundaries;
- where the more detailed source documents live;
- the next responsible steps.

This is a **curated handoff**, not a transcript archive. Do not copy entire chat histories into this file. Preserve decisions, rationale, constraints, unresolved conflicts, and links to the detailed records.

### Status vocabulary

Use these labels consistently:

- **APPROVED** — the owner explicitly accepted the product behavior or design direction.
- **IMPLEMENTED (repository evidence)** — the behavior exists in the current code/documentation; this does not automatically mean production-ready.
- **VERIFIED** — a specific test, CI run, or inspection supports the statement. State exactly what was verified.
- **OPEN** — a decision or specification is not final.
- **CONFLICT** — two recorded decisions do not agree; do not silently choose one.
- **HISTORICAL** — true of an earlier project stage or report, not proof of the current state.
- **UNVERIFIED** — not checked against the current source/environment.
- **PROHIBITED WITHOUT OWNER APPROVAL** — do not perform the action without explicit approval.

A design approval is not implementation authorization. A passing CI run is not proof of production readiness. A branch commit is not proof that the product is secure or usable with real data.

---

## 2. Product identity and mission

**HOSSEINI REAL ESTATE** is a mobile-first professional real-estate work application for the HOSSEINI real-estate business.

The primary goal is to help the owner manage property files, people, offers, visits, follow-ups, negotiations, and customer communication in one coherent system, with a central HOSSEINI AI assistant.

The product is intended to reduce fragmented records, repeated data entry, missed follow-ups, uncertain property information, and unsafe or inconsistent matching between properties and customer needs.

### Target platforms and product boundary

- The primary product is a **Flutter mobile application for both Android and iOS**.
- A web/PWA-only implementation is not an acceptable substitute for the mobile application.
- A customer-facing web/link experience is a later product surface, not a replacement for the mobile app.
- The intended architecture includes a FastAPI backend. The server is the source of truth.
- Offline work is a required product capability, but offline storage must be encrypted and synchronization controlled.
- The current Flutter repository is an early UI foundation/prototype, not a finished real-estate management system.

### Core operating principles

1. **One coherent product and one central HOSSEINI AI identity.** Do not create unrelated independent assistants for different screens.
2. **Server is authoritative.** Local offline data is a controlled working copy, not a competing source of truth.
3. **No silent data loss or overwrite.** Preserve synchronization conflicts and require an explicit owner decision where records conflict.
4. **Unknown is not zero, false, absent, or confirmed.** Missing and incomplete values must remain distinguishable.
5. **No inferred identity merges.** Similar names or matching phone numbers can produce warnings/suggestions, never silent merges.
6. **History matters.** Important changes, phone-number history, property/offer history, and relevant activity must not disappear without trace.
7. **Approval proportional to risk.** Routine low-risk assistant actions may be automated; sensitive actions require owner approval.
8. **Security before real data.** The current UI prototype must not be used for real owner, customer, or property information.

---

## 3. Product scope and main domain areas

### Main navigation

The owner-approved five-position bottom navigation is:

1. خانه — Home
2. فایل‌ها — Files
3. ثبت (+) — Create
4. مشتری‌ها — Customers / shared people directory
5. پیگیری‌ها — Follow-ups

Follow-ups is an independent destination. Its detailed workflow remains partly open. Calendar belongs within Follow-ups, not as a separate bottom-navigation destination.

### Property categories

The approved taxonomy has **seven separate categories**:

1. اداری
2. تجاری
3. مسکونی
4. کلنگی
5. مستغلات
6. ویلایی
7. زمین

The correct spelling is **مستغلات**. It is not «مستقلات». مستغلات and ویلایی are distinct categories in UI, domain model, filtering, and records. Do not merge them.

Sale and rent are transaction/offer dimensions, not property categories. One physical property may have multiple independent offers (for example, sale and rent); do not duplicate the physical property record to represent each offer.

### Main property workflow

The approved design direction for property registration is a guided six-step flow:

1. Property category and transaction type.
2. Location.
3. Category-specific specifications.
4. Price and financial terms.
5. Owners, contacts, guard/caretaker, and viewing conditions.
6. Photos, description, review, and save.

Incomplete records/drafts must be supported. The exact mandatory fields, category-specific field dictionaries, and safe persistence mechanics are not fully finalized.

### Shared people directory

There must be one canonical record per real-world person across the app. A person may have multiple roles (customer, owner, guard/caretaker, representative/contact, etc.). Role-based lists are filtered views of the same people directory, not separate duplicate address books.

- The same person must open the same profile from every role-based list.
- Property/transaction-specific negotiations and activity stay attached to their property/transaction context.
- Person-specific communication history belongs on the person timeline.
- Multiple owners are supported; ownership share is optional and must never be guessed, auto-divided, normalized, or silently corrected.
- Representatives are distinct from owners; authority/representation must be explicit.
- A person's phone-number history must be preserved. Changing the primary number requires an explicit action.
- A shared phone number may intentionally be associated with more than one distinct person; do not merge people solely because of a number.

### Person profile

The approved initial direction is a compact identity header with optional photo/default avatar, name, roles, secondary detail, edit action, and quick communication actions (call, SMS, WhatsApp, Telegram) where valid contact details exist.

**Owner-approved messenger verification rule (2026-12-16):** A phone number alone never establishes WhatsApp/Telegram ownership. The app may open the relevant messenger for the owner to inspect, but opening it or locating an account is not verification. The owner may manually confirm the exact messenger contact only after personally satisfying themselves it belongs to the person. Automatic verification is allowed only through a reliable, technically supported, permitted method. Keep distinct not-verified, owner-confirmed, and unknown/unverifiable states; do not show unknown as verified. Verification is tied to the exact contact detail checked; a changed phone number does not inherit the previous verification and must be checked separately. Messenger metadata remains separate from ordinary phone-number history. Exact identifier model, confirmation/audit UI, unverified-launch behavior, and app-unavailable fallback remain open.

Below the header, use one vertically scrollable page with compact expandable sections, in this order:

1. Upcoming appointments and near-term actions.
2. Role-specific information.
3. Communication and follow-up history.
4. Internal notes.
5. Important profile activity/history.

**Owner-approved role-section behavior (2026-12-16):** Within the role-specific information area, show a separate, independently expandable/collapsible section for each role the person actually has (for example, «اطلاعات مشتری» and «اطلاعات مالک» when both apply). Do not create duplicate profiles or show empty sections for roles the person does not have. Keep the overall section order above unchanged.

For customer roles, relevant content includes sent property links, visits, requests/interests, negotiations, and follow-up history. For owner roles, include owned properties, completed transactions (factual summaries only), relevant negotiations/offers, and upcoming appointments.

Exact role-specific fields, empty states, and detailed content for roles beyond customer and owner remain open. The owner has explicitly approved that all applicable role-specific sections start collapsed when the profile is first opened; each can then be expanded independently. This default applies only to role-specific sections, not the other profile sections. This is a design decision only; it does not authorize implementation.

Outgoing calls initiated through the app may be recorded as **call attempts/handoffs** with time and destination number. Opening the native dialer is not proof that the call connected or was answered. Do not promise duration or answer detection without confirmed, permitted platform support. Do not automatically log calls made outside the app.

### Follow-ups, visits, notes, offers

- Follow-ups is a dedicated work area; it must not be reduced to a dashboard card. Calendar belongs inside it. Two reminder behaviors are owner-approved and remain distinct: (1) standalone Google-Tasks-like tasks have a title and exact date/time and notify at that scheduled time; no CRM link is required and this is not a confirmed appointment/visit; (2) ordinary customer follow-ups and similar office actions notify at the start of their due day, appear in Home → **برنامه روزانه**, and remain in the open work list until explicitly marked **انجام‌شده**, then move to **کارهای انجام‌شده**. If still incomplete after the due day, they remain open and are treated as overdue; reminders never auto-complete them. **ردشده / لغوشده** remains distinct from completion. For the initial scope, all reminders are one-time; recurring reminders and repeated daily alerts are not included. Exact notification channel/delivery/deduplication/quiet-hours/OS-permission behavior and detailed calendar/list presentation remain open for later refinement.
- The Follow-ups screen has a distinct **ورودی‌های جدید** section at the top, separate from ordinary open tasks (today, overdue, upcoming) and completed/history items.
- Incoming items include system-generated property/customer match suggestions (owner reviews before any sharing; no automatic sending) and customer-submitted viewing requests from shared links (important notification plus an actionable request initially awaiting coordination, never presumed confirmed).
- Notifications alert the owner but do not replace or complete the underlying Follow-ups item.
- **Device push requirement for customer viewing requests:** an explicit request submitted through a shared property link must trigger a real push notification on the owner's authorized Android/iOS phone, including when HOSSEINI is backgrounded/not open (subject to OS permission/connectivity). Tapping opens the exact request in Follow-ups → **ورودی‌های جدید**. The server-persisted request remains the source of truth and stays **در انتظار هماهنگی** until owner coordination; push delivery/dismissal never completes the work item. Provider, permission UX, lock-screen privacy, retries/deduplication, and multi-device behavior remain open; design approval is not implementation authorization.
 Reviewed incoming items may be explicitly converted into a normal follow-up/task, scheduled visit, sharing action, deferred, or dismissed.
- Keep customer stage, follow-up urgency, property status, match outcome, and visit-confirmation state independent. The owner has approved **انجام‌شده** and **ردشده / لغوشده** as distinct terminal outcomes for follow-ups; completed means the intended work was carried out, while rejected/cancelled means it will not proceed. Preserve this distinction in history/reporting. **در انتظار بررسی** is reserved for new incoming items and is not an ordinary follow-up status. Ordinary follow-ups may cycle repeatedly between **در حال پیگیری** and **منتظر پاسخ**, with every transition preserved in history. Deferral to **به تعویق افتاده** requires a reminder date and time; when due, the item becomes eligible for the due queue/reminder but does not automatically change to **در حال پیگیری**. The exhaustive status vocabulary, remaining transitions, reopening rules, notification behavior, and status behavior for incoming items/visits remain open.
- The Create (+) panel currently lists property, customer, visit, follow-up, and quick note as candidate actions. The five-action inventory is not final.
- Detailed visit, follow-up, and note workflows are not fully designed or operational in the current UI.
- Offers are separate from physical property records and have independent transaction terms/statuses.
- Matching must not invent ranking, fixed rent/deposit conversions, or certainty from incomplete values. Full eligibility rules remain to be formalized.

### Customer sharing

The intended future customer experience uses secure, expiring/revocable links and the same central HOSSEINI AI core with strict access limitations. Customers may see only properties and information the owner explicitly shared. Backend-enforced authorization is mandatory; hiding information only in the UI is insufficient.

### Future roadmap (not current implementation)

Longer-term possibilities include richer visit media, optional LiDAR, drawn floor plans, 3D tours, floor-plan mapping, virtual customer tours, space/layout visualization, and surrounding-area information. These are roadmap ideas, not a reason to expand the current foundation prematurely.

---

## 4. Visual and interaction direction

### Brand and visual language

- Luxury/minimal foundation with restrained modern/technology accents.
- Clean, elegant, low-clutter interfaces.
- Controlled glass/blur surfaces, muted gradients, soft depth, and high-quality property imagery.
- The HOSSEINI brand identity and original smiling 3D head artwork must be preserved.
- The assistant entry point is available across app pages; it is not a bottom-navigation destination.
- The launch screen is intentionally simple and should not delay entry into the app.
- Android and iOS should have equivalent, predictable behavior while respecting native conventions and reduced-motion preferences.

### Light theme

The current approved preliminary direction is a light icy-blue/white palette with a moderately frosted Liquid Glass treatment inspired by the iPhone Dock. The surface should have restrained depth, soft reflections, subtle background transmission, and readable content. Avoid flat white cards, excessive transparency, strong glow, harsh borders, heavy shadows, or a dark/metallic/gold treatment.

The owner supplied these light palette reference colors:

- `#78C6FF`
- `#9DD7FF`
- `#BCE7FF`
- `#D6F0FF`
- `#EAF7FF`
- `#F5FBFF`

Treat these as the owner's palette references. Exact semantic token mapping may still need to be documented.

### Dark theme

**OPEN:** The owner intends to provide a separate dark-mode palette. Do not invent dark-theme colors or claim that the dark palette has been approved.

### Home screen direction

- A short motivational line above the daily plan.
- The main visual/glass panel is for the daily agenda, not a fabricated KPI hero card.
- Replace the old quick-access block with a compact notifications/messages area.
- Use «آگهی‌های فعال» rather than «املاک اخیر» for the property section.
- Do not fabricate appointments, KPIs, or sample business records.
- Exact copy, spacing, dimensions, and interaction details remain open.

### Create (+) interaction

The owner approved a general interaction pattern:

- The action panel opens to approximately one-third of the usable viewport.
- The choices use a two-row, three-column icon grid; the sixth position remains empty for now.
- Selecting an action dismisses the icon panel and transitions to its form as a bottom sheet covering approximately 70% of usable height.
- The panel and selected form must not stack visibly.
- Form includes title, close control, scrollable content, and reachable primary save action.
- Closing the form returns to the action panel; closing the panel returns to the originating screen.
- Entered data is preserved while moving within the flow unless explicitly discarded.
- Heights are responsive proportions, not fixed pixels.
- Keyboard handling is mandatory: focused field remains visible, content scrolls as needed, save stays reachable, and no clipping/jumps/scroll traps occur.
- Validate on both Android and iOS.

The current five candidate actions are property, customer, visit, follow-up, and note. This list is provisional; do not invent a sixth action.

---

## 5. Approved UX decisions — detailed source of truth

The following decisions are owner-approved and recorded in the UX log. The list below is a high-level index, not a replacement for the detailed requirements in that file.

### Files workspace

- The Files landing page must not be empty.
- Show a compact, newest-first overview of active files with small photos and key details.
- Show search and advanced filters.
- Show all seven category tiles in a three-column arrangement, including zero counts.
- Individual category lists use a single-column vertical list with larger property photography and a concise information plaque.
- Each category has its own active and archive areas.
- Sold, rented, and paused records are archived with distinct statuses; archive is not deletion.
- Search works across categories and relevant structured property/owner fields.
- Advanced filters combine with the text query; active filters are visible and removable.
- Unknown values remain unknown; archived files are excluded from normal results unless archive is explicitly requested.

### Property detail and gestures

- Use expandable/collapsible sections rather than topic tabs.
- Hero photo contains title, location, price/offer, and status over a restrained dark gradient.
- Sections include specifications/amenities, owner/contact, media, negotiations/offers, and history/activity.
- Horizontal swipes inside the hero change photos; tapping opens the gallery.
- Horizontal swipes outside the hero navigate adjacent properties in the current list context.
- Vertical movement remains ordinary page scrolling.
- Full-screen viewer supports horizontal photo paging, downward dismissal, and a visible back control.
- The previously discussed “swipe up to go back two screens” idea was abandoned and must not be implemented.

### Property data entry

- Use structured selection for finite domain values and free text for genuinely open-ended information.
- Provide «نامشخص» where missing information must not be confused with «ندارد» or zero.
- Long option sets (such as neighborhoods) should be searchable.
- Floor selection uses a compact wheel picker; values above the ordinary range and lower basement levels may be entered manually.
- Building-age options are defined at the UX level, but the underlying domain representation remains open.
- Allow draft creation and preserve entered values when moving backward. Minimum required fields remain open.

### People and owners

- One shared canonical person directory with multiple roles.
- Role-based views for all people, customers, owners, and other people.
- Matching suggestions require explicit selection; no automatic identity merge.
- Support multiple phone numbers and preserve history.
- Support multiple property owners; shares are optional and never inferred or auto-corrected.
- Ownership total below 100% is incomplete; above 100% is invalid.
- One owner may be designated primary property contact while preserving all owners and history.
- Participation intent is separate from ownership.

### Quick customer creation — latest owner direction

The approved quick-customer information includes:
- required full name;
- required mobile number;
- optional budget range;
- optional desired property-area minimum/maximum;
- optional multi-select preferred areas plus custom area;
- optional free-text company/occupation.

Only valid name and mobile are needed for initial save. Name is trimmed safely; whitespace-only and digits-only names are invalid. Similar names are suggestions, not a block. Area minimum must not exceed maximum when both are supplied. Iranian mobile is the default/preferred format; valid international mobile numbers are also intended to be accepted. Landlines are outside this field's scope. Formatting normalization must not turn an invalid number into a valid one.

After saving, the owner approved two choices: «ذخیره و بازگشت» and «ذخیره و تکمیل پروفایل». Both must lead to the same canonical person record.

**Presentation conflict — RESOLVED by explicit owner decision (2026-12-16):**

- The owner confirmed that the **newer general Create (+) decision is authoritative**.
- Quick customer opens in the selected-action **approximately 70%-height responsive bottom sheet**; it is not an exception to the general Create pattern.
- The form content remains a direct single-page intake (not a multi-step flow). The action-selection panel disappears while the form is open.
- This supersedes all earlier standalone-form presentation statements. The detailed UX log and UI spec contain the superseding addenda.

**Phone-number duplicate/shared-number reconciliation:**

An earlier UX entry says an existing phone match should prevent creation of another person. A later owner clarification allows a phone number to be intentionally shared by multiple distinct people. The latest intended behavior is: show a clear match/warning and context; do not silently merge or overwrite; allow a separate canonical person with the shared number only through an explicit owner choice. This supersedes any simplistic “phone match always blocks” interpretation. Confirm the final interaction before implementation if ambiguity remains.

### Person directory and sorting

- One continuous compact list, not separate “new” and “active” sections.
- The four role filters are Customers, Owners, Guards/Caretakers, and Other people; there is no All people filter.
- Customers is the default selected view when the People screen opens; search remains above the list and applies within the selected view.
- Other people is a general catch-all view; no predefined subcategories or nested role taxonomy are approved.
- A person with multiple roles may appear in each relevant view, but every entry opens the same canonical person record.
- Sort by most recent meaningful activity/update, descending.
- Passive profile viewing must not reorder the list.
- Exact event taxonomy for meaningful activity remains open.

---

## 6. Project evolution — what changed along the way

This section preserves the important direction of travel without reproducing chat transcripts.

1. **Initial product and backend exploration:** the project began with a FastAPI-oriented MVP and a broad real-estate management concept. The original source archive and database were treated as important reference material.
2. **Architecture and product consolidation:** the intended product became a mobile-first Flutter app for Android and iOS, with a FastAPI server architecture, controlled encrypted offline work, and a later secure customer-facing experience.
3. **Prototype/foundation work:** the repository evolved into a Flutter UI foundation. Property, person, offer, search, filters, customer workflow, gallery, ownership and validity concepts were prototyped incrementally.
4. **Safety and matching corrections:** unapproved score-based ranking and fixed rent/deposit conversion were removed; incomplete values were separated from confirmed matching; silent default selections were removed; permanent deletion was disabled in the prototype; a warning about unencrypted mock storage was added; regression coverage was expanded.
5. **Build/CI hardening:** dependency lockfile and read-only CI controls were added. APK generation was restricted to a manual workflow requiring explicit approval and an approved source branch.
6. **UX decision capture:** the owner made detailed decisions for the seven property categories, Files workspace, property detail gestures, registration flow, shared people directory, owner relationships, person profile, quick customer creation, and Create (+) behavior.
7. **Visual direction refinement:** the Home and bottom navigation direction moved toward a restrained, moderately frosted iPhone Liquid Glass-inspired light theme. Dark theme remains pending owner input.

The scanned 168-page PDF archive `1_2_3_4_5_6_7_8_merged.pdf` was supplied by the owner as historical conversation context to reconstruct how the project evolved. It is a scanned/image-based record; only partial machine-readable extraction was feasible during this handoff, so this document does **not** claim that all 168 pages were independently transcribed or exhaustively reviewed. Treat the archive as historical context, not as a higher-priority specification than later explicit owner decisions and current repository evidence. If a disputed historical detail becomes important, inspect the relevant original pages rather than relying on an OCR guess. It is not necessary to reproduce the full conversation archive in this repository.

---

## 7. Current repository and implementation status

**This section reflects the repository documents fetched on 2026-12-16. It is a documented snapshot, not a fresh local build/device audit.**

### What the Flutter repository currently documents as implemented

- Flutter Android/iOS application shell with Persian RTL and Material 3 themes.
- Launch screen and HOSSEINI assistant identity/orb.
- Five-position navigation: Home, Files, Create, Customers, Follow-ups.
- Home screen with Jalali date handling and non-fabricated empty states.
- Create panel with five visible candidate actions.
- Property and customer creation flows connected to an in-memory demo store.
- Files workspace with search, sale/rent filters, seven category tiles, advanced filters, sort controls, and card/list presentation.
- Separate in-memory Property and Offer models; a property can have multiple independent offers.
- Property detail with offers, photos/gallery selection, cover selection, owner/share section, validity/review/visit controls, and an in-memory activity timeline.
- Customer workflow with multiple needs, stage/priority concepts, and process-memory timeline.
- Regression tests and Flutter CI workflows.

These are repository-documented capabilities. Do not assume every interaction has been manually verified on physical devices.

### What is explicitly not production-ready or not connected

- Property/person/offer/customer data remains mock or in-memory and resets when the process ends.
- Current local data is not encrypted or durably persisted.
- Selected property photos are referenced by local paths; durable protected media storage is absent.
- FastAPI backend and documented API contract are absent from this repository.
- Production owner authentication, TOTP/recovery, session/device management, and server-side authorization are absent.
- Encrypted offline database and encrypted media handling are absent.
- Controlled sync, idempotency, conflict resolution, and immutable server-side audit are absent.
- Customer secure expiring/revocable link service and backend-enforced sharing permissions are absent.
- Production AI provider/agent connection is absent.
- Full matching eligibility rules and approved domain ownership/lifecycle models are not fully implemented.
- Follow-up, visit, and quick-note actions are present in the Create UI but are not yet operational according to the README/UI architecture.
- Real-device Android/iOS layout, accessibility, photo-picker, reduced-motion, and full native platform validation remain outstanding.
- A distributable APK/IPA build from the latest final branch head is not established by the current documents.

**Never enter real customer, owner, or property data into the current prototype.**

### CI and build facts

The repository's `SOURCE_READINESS.md` records successful CI runs #133, #135, and #136, each covering lockfile/dependency checks, Android/iOS scaffolding and launcher-icon generation, static analysis, and 34 regression tests. These are historical recorded CI results, not proof of physical-device correctness or production readiness.

APK creation is documented as manual-only and gated by an explicit `build_approved=true` dispatch and approved source branch. Do not trigger it without explicit owner approval, even if the workflow is technically available.

### Reference database and legacy backend

The project has an earlier FastAPI source/database lineage. The owner previously designated `hosseini_ai.db` as the reference data source. That designation selected the reference source only; it did **not** authorize migration, modification, deletion, or automatic import.

The current Flutter UI/CI phase documentation says the approved reference database, FastAPI source, and migrations were not changed during that phase. Their present state has not been freshly audited as part of this handoff. Treat them as protected and unverified until a separate read-only audit is explicitly requested.

---

## 8. Documentation map and source precedence

Read these files in this order:

1. **This file — `docs/PROJECT_MASTER_HANDOFF.md`**  
   Product identity, project state, source map, safety boundaries, unresolved conflicts, and next steps.
2. **`docs/UX_DECISIONS_LOG_2026-12-15.md`**  
   Detailed owner-approved UX behavior and interaction decisions. It explicitly distinguishes approved decisions from open questions and says it does not authorize implementation.
3. **`docs/APPROVED_UI_DESIGN_SPEC.md`**  
   Visual system and approved UI direction, including Home, navigation, person profile, and Create (+) design decisions.
4. **`docs/UI_ARCHITECTURE.md`**  
   What the current Flutter UI prototype says it implements, its limitations, and incremental UI roadmap.
5. **`docs/SECURITY_ARCHITECTURE_AND_THREAT_MODEL.md`**  
   Independent security architecture, trust boundaries, threat register, required controls, release gates and owner decisions. Draft only; not implementation authorization.  
6. **`docs/SOURCE_READINESS.md`**  
   Historical source/CI readiness checklist, recorded test runs, build gates, and explicit product blockers.
7. **`README.md`**  
   Repository overview, implementation entry points, verification notes, and safety rules.

### How to resolve disagreements

- Explicit, later owner decisions supersede older proposals and drafts.
- The latest detailed UX log is the primary source for approved interaction behavior; the UI spec is the visual direction source.
- This Master Handoff summarizes and links; if it becomes inconsistent with a newer explicit owner decision, update it rather than treating this summary as immutable.
- Current source code and test results determine what is implemented; design documents do not prove implementation.
- A historical report does not prove current state.
- If two owner-approved decisions conflict, mark **CONFLICT** and ask the owner. Never silently reconcile a conflict by guessing.
- Do not change the domain model, database, or code merely to make documents appear consistent.

---

## 9. Open decisions and unresolved questions

These are known open items, not permission to decide them autonomously.

### Must resolve before the affected implementation

1. **Quick-customer presentation:** RESOLVED — use the general approximately 70%-height Create (+) bottom sheet; preserve a single-page form content structure. See the latest UX/UI addenda.
2. **Final shared-phone flow:** warning/context and explicit creation of a distinct person when a phone is intentionally shared; ensure the earlier “duplicate blocks creation” rule is not applied blindly.
3. **Minimum required fields and draft confirmation:** property drafts and draft-created people must not publish incomplete canonical people accidentally.
4. **Property domain schemas:** exact category-specific fields and option dictionaries, especially separate مستغلات and ویلایی schemas.
5. **Typed domain representations:** building-age bands, floor/basement values, area/price, location taxonomy, and transaction/offer statuses.
6. **Follow-ups, visits, and notes:** detailed workflows, event taxonomy, reminders, calendar behavior, and lifecycle. The two terminal outcomes (completed vs rejected/cancelled) are approved as distinct; the full status model and transitions remain open.
7. **Matching eligibility:** exact all-required/unknown/incomplete semantics and permitted match explanations; no unapproved score ranking or invented conversions.
8. **Authentication/security architecture:** production owner login, TOTP/recovery, trusted devices, sessions, authorization, key management, and recovery.
9. **Offline persistence and sync:** encrypted local storage, server contracts, conflict records, idempotency, retries, and owner-controlled conflict resolution.
10. **Customer sharing:** secure expiring/revocable links, explicit field/property grants, audit, and central AI restrictions.
11. **Dark theme:** OPEN — the owner will provide the dark-mode palette later. Do not invent colors or finalize dark-theme tokens before that input.
12. **Native platform and messenger fallback feasibility:** Android/iOS behavior for outgoing call history, photo/media handling, permissions, and gestures; exact WhatsApp/Telegram identifier model, unverified-launch behavior, and fallback when a messenger cannot be opened remain open.

### Design refinements that can follow

- Exact Home copy, card dimensions, density, and interaction details.
- Exact icon artwork/order and final Create action inventory.
- Final bottom dock sizing, blur/refraction, spacing, active-state motion, and platform-specific tuning.
- Exact person profile empty states and secondary field layout.
- Final search/filter result presentation and category card aspect ratio.
- Gallery editing, persistent media, video, and sharing behavior.

---

## 10. Safety, authority, and prohibited actions

The following rules apply to Codex, Claude, Dots, ChatGPT, and any human contributor.

### Allowed within the current approved documentation task

- Read repository files and documentation.
- Inspect Git history, branches, PR metadata, CI results, and tests read-only.
- Propose changes and explain risks.
- Update project documentation on `work/foundation-hardening` when the owner has requested documentation work.

### Requires explicit owner approval before execution

- Any source-code implementation beyond the currently requested documentation change.
- Any database change, migration, import, deletion, transformation, or modification of the approved reference database.
- Any FastAPI/backend/API change.
- Any change to authentication, security settings, secrets, signing, or permissions.
- Any build/APK/IPA generation or release action.
- Any merge, push to `main`, deployment, publication, or release.
- Any destructive, irreversible, or broad filesystem operation.
- Any action that sends real customer/property data to an external service or AI provider.

### Never do these

- Do not treat this handoff as permission to implement all approved UX decisions.
- Do not enter real customer, owner, or property data into the current in-memory prototype.
- Do not silently merge person records by name or phone.
- Do not silently overwrite data or resolve sync conflicts.
- Do not infer missing values, ownership shares, customer intent, or call outcomes.
- Do not fabricate tests, CI results, screenshots, device checks, or build artifacts.
- Do not merge PR #1 or modify `main` without explicit approval.
- Do not modify or delete the reference database, backups, FastAPI source, or migrations without a separate explicit authorization.

The current working mode is **documentation and UX/UI decision consolidation first**. Do not start feature implementation just because the roadmap is detailed.

---

## 11. Exact next steps

### Immediate next step

The current Person Profile UX/UI design pass is complete and documented in all three reference documents. The customer-information scope remains frozen. The next authorized project activity is a separate read-only repository audit of the current branch and an implementation gap report against the now-stabilized approved UX/UI specifications. Do not fix gaps or start implementation as part of that audit.

### After UX/UI decisions are stable

1. Perform a separate, read-only repository audit of the current branch: file tree, actual source behavior, test inventory, CI status, workflow permissions, and PR diff.
2. Compare implementation against approved UX/UI requirements and produce a gap report. Do not fix gaps automatically.
3. Review the existing FastAPI source and approved reference database separately, read-only, with backup verification before proposing any changes.
4. Define the production domain model and API contracts only after the UX/domain decisions are stable.
5. Design security, encrypted offline storage, sync/conflict handling, and audit before real-data persistence.
6. Implement in small reviewed increments on the working branch, with tests and explicit owner approval at each risky boundary.
7. Validate Android and iOS on real devices; a passing CI run alone is insufficient.
8. Only after explicit owner approval, prepare a build artifact or consider PR merge.

---

## 12. Onboarding checklist for a new AI agent or contributor

Before doing any work:

- [ ] Read this Master Handoff completely.
- [ ] Read the UX Decisions Log and Approved UI Design Spec.
- [ ] Read UI Architecture, Source Readiness, and README.
- [ ] Check the current branch, latest commit, PR #1 state, and current CI results read-only.
- [ ] Separate owner-approved decisions from proposals and open items.
- [ ] Identify conflicts before planning implementation.
- [ ] Confirm what task the owner has actually authorized in the current conversation.

Before proposing code:

- [ ] Identify the exact requirement and its source document.
- [ ] State what is already implemented versus what is missing.
- [ ] Identify affected screens, domain models, tests, persistence, and platform behavior.
- [ ] Explain data/security implications and rollback strategy.
- [ ] Ask for approval where the authority boundary requires it.

Before reporting completion:

- [ ] List exact files changed and why.
- [ ] Report exact tests/CI runs executed and their outcomes.
- [ ] Distinguish automated checks from device/manual verification.
- [ ] State what was not tested.
- [ ] Confirm no unauthorized database/backend/main/merge/deployment action occurred.

**Do not ask the owner to repeat decisions already recorded here or in the linked source documents.** If the documentation is ambiguous or contradictory, cite the conflicting sections and ask only the decision needed to proceed.

---

## 13. Repository links

- Repository: https://github.com/rezahosseini13731-cpu/hosseini-app
- Working branch: https://github.com/rezahosseini13731-cpu/hosseini-app/tree/work/foundation-hardening
- PR #1: https://github.com/rezahosseini13731-cpu/hosseini-app/pull/1
- UX Decisions Log: https://github.com/rezahosseini13731-cpu/hosseini-app/blob/work/foundation-hardening/docs/UX_DECISIONS_LOG_2026-12-15.md
- Approved UI Design Spec: https://github.com/rezahosseini13731-cpu/hosseini-app/blob/work/foundation-hardening/docs/APPROVED_UI_DESIGN_SPEC.md
- UI Architecture: https://github.com/rezahosseini13731-cpu/hosseini-app/blob/work/foundation-hardening/docs/UI_ARCHITECTURE.md
- Source Readiness: https://github.com/rezahosseini13731-cpu/hosseini-app/blob/work/foundation-hardening/docs/SOURCE_READINESS.md
- README: https://github.com/rezahosseini13731-cpu/hosseini-app/blob/work/foundation-hardening/README.md

---

## 14. Maintenance rule

Update this file when a meaningful project-level fact changes: product boundary, approved architecture, current implementation status, branch/PR state, safety boundary, source precedence, major decision conflict, or next milestone.

Do not update it for every minor UI detail. Put detailed interaction decisions in the UX log, visual decisions in the UI spec, implementation facts in UI Architecture/engineering status documents, and link them here.

Every status update must include a date and evidence. If something has not been checked, label it **UNVERIFIED** rather than implying it is current.


---

## 15. Mandatory session handoff and work-record protocol

**This section is mandatory for every person and AI agent who takes responsibility for any project task. It is an operating rule, not optional documentation advice.**

The Master Handoff is the living project record. Every meaningful work session must leave it accurate and usable by the next person or agent. This applies to Codex, Claude, Dots, ChatGPT, and human contributors.

### Mandatory before-work procedure

Before starting any task, the incoming contributor MUST:

1. Read this entire Master Handoff.
2. Read the relevant detailed source documents linked in Section 8.
3. Check the current branch and working tree/remote state as appropriate to the authorized task.
4. Review the latest relevant commits and any open PR/CI status that could affect the task.
5. Read the latest session record(s) and unresolved items in this document.
6. Confirm the exact task and authority granted by the owner in the current instruction.
7. Identify relevant approved decisions, open questions, conflicts, and prohibited actions.
8. If the documentation conflicts or the authorized scope is unclear, stop and ask the owner before making changes.

**No contributor may begin implementation on the assumption that a previous agent's summary, memory, or chat transcript is sufficient.** The current repository and this handoff must be checked.

### Mandatory after-work procedure

At the end of EVERY meaningful work session, before handing work back, the contributor MUST:

1. Update this Master Handoff on the authorized working branch.
2. Add a dated session record to the log below, even if the outcome is “no changes made”, “blocked”, “failed”, or “investigation only”.
3. Update the current project status, exact next step, and any changed open decisions if the session changed them.
4. Record every meaningful decision made by the owner, including its scope and whether it supersedes an older decision.
5. Record what was actually changed, with exact repository paths and commit/PR references where applicable.
6. Record checks actually run and their exact outcomes; distinguish automated checks, manual review, and device verification.
7. Record what was not done, what remains incomplete, risks, blockers, and any approval still needed.
8. Verify the updated document by fetching it from the repository after the write.
9. Report the handoff link and a concise completion summary to the owner.

A session is not considered properly handed off until its record is committed and verified, unless the contributor cannot update the repository. If blocked by permissions, tooling, network, or an owner approval boundary, the contributor MUST report the blocker and provide the exact proposed handoff note; it must not claim that the record was updated.

### What counts as a meaningful work session

This rule applies to any session that:
- makes or changes a product, UX, UI, architecture, security, data, or implementation decision;
- inspects code, tests, CI, database, API, or repository state in a way that changes the known project status;
- creates, edits, deletes, or reviews project files;
- attempts work and encounters a failure or blocker that affects the next step;
- changes priorities, scope, risks, ownership, or the next milestone.

Purely conversational clarification that changes no project knowledge need not create a session entry. If uncertain, record it.

### Required session record template

Append one entry for each meaningful session. Do not overwrite or erase earlier records. Keep entries concise but evidence-based.

```markdown
### YYYY-MM-DD — Short session title

- **Contributor/agent:**
- **Owner-authorized scope:**
- **Starting state checked:** branch, commit, PR/CI or relevant files.
- **Work performed:**
- **Decisions confirmed/changed:** include source and superseded decision, if any.
- **Files/artifacts changed:** exact paths and commit links.
- **Verification performed:** exact tests/checks and outcomes; or “not run” with reason.
- **Not done / limitations:**
- **Risks, blockers, approvals needed:**
- **Resulting project status:**
- **Exact next step:**
- **Handoff verification:** link to the fetched updated Master Handoff.
```

### Documentation integrity rules

- Never backdate a session record.
- Never claim a change, test, build, review, approval, or verification that did not occur.
- Never describe a proposed or planned feature as implemented.
- Never mark an item approved unless the owner explicitly approved it.
- Preserve earlier session records; correct mistakes with a dated correction note rather than silently rewriting history.
- Keep detailed screen-level decisions in the UX log and visual specifications in the UI spec; summarize their effect and link them here.
- If a session changes code but the contributor lacks permission to update documentation, stop before handoff and explicitly report that the required record remains outstanding.
- The owner may explicitly waive or defer a record for a particular session; absent such a waiver, this protocol is mandatory.

### Session log

The append-only session records follow.

### 2026-12-16 — Establish mandatory session handoff protocol

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's instruction that every meaningful project work session must be documented in the third/master document and that every future contributor must be required to follow the handoff procedure.
- **Starting state checked:** `work/foundation-hardening`; existing Master Handoff fetched from GitHub before editing.
- **Work performed:** Added this mandatory before-work/after-work procedure, evidence rules, session-record template, and append-only session log.
- **Decisions confirmed/changed:** Owner established the Master Handoff as a living, mandatory session record and required every incoming contributor to read it before work and update it after work. This applies to all future contributors/agents.
- **Files/artifacts changed:** `docs/PROJECT_MASTER_HANDOFF.md` only.
- **Verification performed:** Updated file was fetched again from GitHub and checked for the new protocol and session entry.
- **Not done / limitations:** No source code, database, backend, migration, build, or PR merge action was performed.
- **Risks, blockers, approvals needed:** None for this documentation-only change.
- **Resulting project status:** Mandatory session-record protocol is documented in the project entry point.
- **Exact next step:** Every future contributor must follow Section 15 before and after meaningful work; continue the current UX/UI decision work without starting implementation unless separately authorized.
- **Handoff verification:** This entry is valid only after the committed version is fetched and verified from GitHub.


### 2026-12-16 — Resolve quick-customer form presentation and confirm dark-theme deferral

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit UX/UI decisions and reconcile the project documentation; no implementation requested.
- **Starting state checked:** Fetched the complete Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting Master Handoff blob: `1aac715edf9cb3dbb99679c106415ae985721b1b`.
- **Work performed:** Updated the three project documents to remove the active quick-customer presentation conflict and clarify the dark-theme status.
- **Decisions confirmed/changed:** (1) The newer general Create (+) rule is authoritative: selecting Customer opens the approximately 70%-height responsive bottom sheet; the icon panel closes and does not stack. The form content remains a direct single-page intake, not a multi-step flow. This supersedes earlier standalone-form presentation wording. (2) Dark-mode palette remains OPEN and will be supplied by the owner later; contributors must not invent or finalize dark colors. (3) The owner agreed that remaining UX/UI open questions should be resolved and specifications completed before coding begins.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md` (this session record).
- **Verification performed:** All three updated files were fetched again from GitHub after writes; content and blob SHAs checked. No code tests were run because this was documentation-only work.
- **Not done / limitations:** No application code, database, backend, migration, build, merge, or deployment action. Dark-theme colors remain intentionally unspecified. Other UX/UI questions remain open and are not resolved by this session.
- **Risks, blockers, approvals needed:** None for this documentation update. Future contributors must follow the updated UX/UI source documents and not resurrect the superseded standalone-form presentation.
- **Resulting project status:** Quick-customer form presentation conflict is resolved in documentation. Dark theme is explicitly deferred pending owner palette. The next phase is systematic UX/UI gap and conflict resolution, not coding.
- **Exact next step:** Review the remaining open UX/UI items against the latest documents, present only decisions that genuinely require owner input, and record each approved resolution before implementation planning.
- **Handoff verification:** Pending post-write fetch verification of this Master Handoff entry.


### 2026-12-16 — Simplify shared people directory filters

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit decision on the shared People directory's role filters; documentation only.
- **Starting state checked:** Fetched the complete Master Handoff, UX Decisions Log, Approved UI Design Spec, UI Architecture, Source Readiness, and README from `work/foundation-hardening`. Re-fetched PR #1 metadata and CI for head `cc0ca547f439fefe8727d40ef2cb54700c87180b`.
- **Work performed:** Reconciled the shared people-directory filter specification in the UX log and UI design spec, and updated the Master Handoff summary and this session log.
- **Decisions confirmed/changed:** The owner removed the **همه / All people** filter. The People screen opens with **مشتری‌ها** selected. The only filters are **مشتری‌ها، مالکین، نگهبان‌ها، سایر اشخاص**. **سایر اشخاص** remains a general catch-all; no predefined subcategories are to be invented. Search stays above the list. Canonical person identity and multi-role behavior remain unchanged.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** All three edited documents were fetched again from GitHub after the sequential updates. The UX log and UI spec contain the four approved filters and default selection; the Master Handoff contains the updated directory summary and this session record. PR #1 remains Open, Draft, and not merged. Before the documentation commits, head SHA was `cc0ca547f439fefe8727d40ef2cb54700c87180b` and Flutter CI run #243 had succeeded; after the documentation commits, the push-triggered Flutter CI run #246 was Pending at the time of this check. Combined commit statuses for the pre-update head returned an empty list. No code tests were run by this documentation-only session.
- **Not done / limitations:** No application code, database, backend, API, migration, build, merge, or deployment action. The exact meaningful-activity event taxonomy and visual styling remain open.
- **Risks, blockers, approvals needed:** None for this documentation-only update. Do not interpret this UX approval as implementation authorization.
- **Resulting project status:** The people-directory filter decision is documented as owner-approved; the earlier All people filter proposal is superseded.
- **Exact next step:** Continue to the next unresolved UX/UI topic in sequence; do not begin implementation until separately authorized.
- **Handoff verification:** The three updated documents were fetched from GitHub and inspected; this Master Handoff session entry was then corrected to record the actual post-update verification and CI state. A final fetch of this corrected Master Handoff is the remaining verification step.


### 2026-12-16 — Approve independently expandable role sections in the person profile

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit approval that role-specific information in one canonical person profile is presented in separate expandable/collapsible sections; documentation only.
- **Starting state checked:** Read the complete Master Handoff, UX Decisions Log, Approved UI Design Spec, UI Architecture, Source Readiness, and README from `work/foundation-hardening`. Rechecked PR #1: Open, Draft, not merged; base `main`; head `b077d1aca19d64e53b705529e32a945a0bf94b8f`. Inspected the latest head commit and current PR CI run #249, which completed successfully. No change to `main` was made.
- **Work performed:** Clarified the person-profile section behavior in the Master Handoff and added the owner-approved decision to the detailed UX log and UI design spec.
- **Decisions confirmed/changed:** One person keeps one canonical profile. Within the role-specific information area, each applicable role has its own independently expandable/collapsible section (for example, customer information and owner information for a multi-role person). Do not create duplicate profiles or display role sections for roles the person does not have. Preserve the existing overall profile order.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** Each of the three changed documents was fetched again from GitHub after its update and checked for the approved role-section decision. PR #1 was confirmed Open, Draft, and unmerged before the documentation updates. CI run #249 for the starting PR head completed successfully; no tests were run specifically for this documentation-only decision. Final post-update branch/PR/CI state is recorded below after refresh.
- **Not done / limitations:** No application code, database, backend, API, migration, build, merge, release, or deployment action. Exact role-specific fields, empty states, default expansion state, and detailed content for roles beyond customer/owner remain open.
- **Risks, blockers, approvals needed:** No blocker for this documentation-only update. This design approval is not implementation authorization.
- **Resulting project status:** The expandable per-role-section behavior is owner-approved and documented in all three authoritative project documents.
- **Exact next step:** Continue to the next unresolved UX/UI topic in sequence; do not begin implementation until separately authorized.
- **Handoff verification:** All three updated documents were fetched again from GitHub and their role-section decision was verified. PR #1 was refreshed after the three documentation commits and remained Open, Draft, and unmerged, targeting `main`; the resulting head was `091ccd28da05053c7577defcfcaca44d580a14ff`. Flutter CI push run #253 (ID `49747905757`) was queued for that head at the time of the check. No code tests were run for this documentation-only task.


### 2026-12-16 — Set role-specific person-profile sections to collapsed by default

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit approval that role-specific accordion sections in the canonical person profile are collapsed on initial entry; documentation only.
- **Starting state checked:** Read the current Master Handoff, UX Decisions Log, Approved UI Design Spec, UI Architecture, Source Readiness, and README from `work/foundation-hardening`. Rechecked PR #1: Open, Draft, not merged, targeting `main`; starting head `71402d468848c69cb8fc2dba2a7c7fa2f2a01e5f`. The latest observed Flutter CI push run #255 was in progress at the time of inspection.
- **Work performed:** Recorded the default collapsed state in the UX log and UI spec; updated the Master Handoff's person-profile open-items text and appended this dated session record.
- **Decision confirmed:** On first opening a person profile, every applicable role-specific section (such as customer information and owner information) starts collapsed. The user can expand/collapse each independently. This rule does not set the initial state of appointments/actions, communication/follow-ups, notes, or activity-history sections.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** Each updated document was fetched again from GitHub after its update and checked for the default-collapsed decision. PR #1 and CI state were refreshed after the documentation commits; the final values are recorded below.
- **Not done / limitations:** Documentation only. No app code, tests, database, backend, API, migration, build, merge, release, or deployment action. The default state of other profile sections remains undecided.
- **Risks, blockers, approvals needed:** No blocker for this documentation-only update. This design decision is not implementation authorization.
- **Resulting project status:** Default-collapsed role-specific sections are owner-approved and recorded in all three authoritative documents.
- **Exact next step:** Continue to the next unresolved UX/UI topic in sequence; do not begin implementation until separately authorized.
- **Handoff verification:** All three updated documents were fetched again from GitHub and their default-collapsed role-section decision was verified. PR #1 was refreshed after the documentation commits and remained Open, Draft, and unmerged, targeting `main`; the checked head was `b11a7ea65ebfe3705917e67c2492d2c8da2152c5`. Flutter CI push run #260 (ID `49748346591`) was in progress for that head at the time of this check. No code tests were run specifically for this documentation-only decision.


### 2026-12-16 — Approve WhatsApp and Telegram contact verification rules

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit approval of the WhatsApp/Telegram contact-verification principle in the UX log, UI spec, and Master Handoff; documentation only.
- **Starting state checked:** Fetched the complete current Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Rechecked PR #1: Open, Draft, not merged, base `main`, head `5f3b6a3d99e6703115b5231cea7a8451234a4bee`. Flutter CI for that starting head: push run #262 (ID `49748399163`) and pull_request run #263 (ID `49748401968`) both completed successfully.
- **Work performed:** Added the approved messenger-verification principle and remaining open UI/data/fallback questions to the detailed UX and UI documents; summarized the rule and remaining open items in this Master Handoff.
- **Decisions confirmed/changed:** A phone number alone does not prove WhatsApp/Telegram account ownership. The app may open the relevant messenger for owner inspection, but opening/lookup/handoff is not verification. The owner may manually confirm the exact contact only after personally satisfying themselves it belongs to the person. Automatic verification is allowed only through a reliable, technically supported, permitted method. UI must distinguish not verified, owner-confirmed, and unknown/unverifiable; unknown must never appear verified. Verification is tied to the exact messenger contact detail; a changed number does not inherit prior verification and requires a separate check. Messenger metadata remains separate from ordinary phone-number history.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** The three updated documents were fetched again from GitHub after their sequential updates and checked for the new decision and session record. PR #1 and CI were refreshed after the documentation commits; the final branch head, PR state, and workflow results are recorded in the handoff verification below. No code tests were run because this was documentation-only work.
- **Not done / limitations:** No application code, messenger API integration, database, backend, API, migration, build, merge, release, or deployment action. Exact messenger identifier format, confirmation/audit UI, unverified-launch behavior, and app-unavailable fallback remain open.
- **Risks, blockers, approvals needed:** Do not imply that an app handoff or account lookup verifies ownership. Do not implement messenger integration or data-model changes based only on this design approval.
- **Resulting project status:** The core WhatsApp/Telegram verification principle is owner-approved and recorded in all three authoritative project documents. This is not implementation authorization.
- **Exact next step:** Continue to the next unresolved UX/UI topic in sequence: detailed Follow-ups categories and workflow/screen design.
- **Handoff verification:** All three updated documents were fetched again from GitHub and the messenger-verification decision/session record were confirmed present. PR #1 remained Open, Draft, and unmerged, targeting `main`. At the post-documentation refresh, the push-triggered Flutter CI run for the updated documentation head was Pending; no pull_request-triggered run was returned for that head. No code tests were run for this documentation-only decision.


### 2026-12-16 — Approve incoming opportunities and customer viewing requests in Follow-ups

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's approval of a distinct incoming-items section in Follow-ups for system match suggestions and customer-submitted viewing requests; documentation only.
- **Starting state checked:** Fetched the Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting blob SHAs: Master `956832afe1640e40972b63941162384d76901e51`; UX `755b85d3ca0fe010e56a6744749005dcc77d5889`; UI `3ef4656262b643add1feaa81d4fb33de5a81b2b5`. PR #1 was confirmed Open, Draft, and not merged, targeting `main`.
- **Work performed:** Added the incoming-items structure and workflows to the UX log and UI design spec; updated the Master Handoff summary and appended this session record.
- **Decisions confirmed:** (1) A distinct **ورودی‌های جدید** section sits at the top of Follow-ups, separate from today/overdue/upcoming open tasks and completed/history. (2) A system-detected property/customer match creates a reviewable opportunity; the owner decides whether to share, defer, or dismiss, and matching alone never sends a property link automatically. (3) An explicit viewing request submitted by a customer through a shared link creates both an actionable incoming item and an important owner notification. Its initial state is **در انتظار هماهنگی**, not a confirmed visit; preserve only data actually submitted. (4) A notification does not replace, close, or complete the underlying item. (5) After review, incoming items may be explicitly converted into an ordinary follow-up/task, scheduled visit, sharing action, deferred, or dismissed. Customer stage, follow-up urgency, property status, match outcome, and visit-confirmation state remain independent.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** The UX log and UI spec were updated sequentially and fetched again from GitHub; both contain the approved incoming-items workflow. The Master Handoff was then updated and fetched again; the decision and session record are present. PR #1 was refreshed after the documentation updates and remains Open, Draft, and unmerged, targeting `main`. Flutter CI push run #49750897686 and pull_request run #49750903459 for the resulting head `bb83dfff4d30f9704027c2b473ebcb71102ec421` were both `in_progress` at the time of verification. No code tests were run for this documentation-only decision.
- **Not done / limitations:** Documentation only. No app code, matching algorithm, customer messaging, notification service, API, database, migration, tests, build, merge, or deployment was changed or run. Exact status transitions, notification deduplication/preferences, match-explanation content, and repeated-request handling remain open.
- **Risks, blockers, approvals needed:** Do not imply a match is customer interest; do not send a property link without owner action; do not treat a customer request as a confirmed visit until coordination is complete. This UX approval is not implementation authorization.
- **Resulting project status:** Incoming match opportunities and customer-submitted viewing requests are approved as Follow-ups workflows and documented in all three authoritative project documents, subject to post-write verification.
- **Exact next step:** Continue specifying Follow-ups categories, status transitions, calendar behavior, reminders, and notification rules; do not begin implementation until separately authorized.
- **Handoff verification:** All three updated documents were fetched from GitHub after their writes and the approved decision was confirmed. PR #1 and both CI workflow runs were refreshed; PR remains Open/Draft/unmerged and both runs were still in progress at the time recorded above.


### 2026-12-16 — Confirm device push notification for shared-link viewing requests

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit clarification and approval that customer-submitted viewing requests must produce a device-level push notification on the owner's phone; documentation only.
- **Starting state checked:** Fetched the complete Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`; starting blob SHAs: Master `559ce4d4950f21679c21f1f54702b42294735908`, UX `94aa5ff2a2b7fb257f491e405dadb877b346b2aa`, UI `9fcbbef22ec257d8f228b7c10deb1771a442f77c`. Refreshed PR #1: Open, Draft, unmerged, head `ab2bfdd716afe36c52b2f797479a6de0a5bb04b3`.
- **Work performed:** Clarified the incoming viewing-request notification requirement in the UX log and UI spec and added the concise requirement to the Master Handoff, with this dated session record.
- **Decision confirmed:** When a customer explicitly submits **درخواست بازدید** through a shared property link, send a real device-level push notification to the owner's authorized phone on Android/iOS, including while the app is backgrounded/not open, subject to OS permission and connectivity. Tapping the push opens the exact request under Follow-ups → **ورودی‌های جدید**. The server-persisted request remains the source of truth and stays **در انتظار هماهنگی** until the owner coordinates; notification delivery/dismissal does not complete it.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** UX log and UI spec were updated sequentially and fetched again; the push-notification requirement is present in both. The Master Handoff was then updated and fetched again; the summary and dated session record are present. PR #1 was refreshed and remains Open, Draft, and unmerged, targeting `main`. CI status was not re-queried after this final documentation commit; no code tests were run for this documentation-only decision.
- **Not done / limitations:** Documentation only. No push provider selected; no code, API, backend, database, credentials, notification permission flow, build, merge, or deployment changed or run.
- **Open decisions:** Provider choice; permission onboarding/settings; lock-screen content/privacy; retries and deduplication; multiple authorized devices; delivery handling for offline devices or denied OS permission.
- **Risks/guardrails:** Do not promise delivery when the OS permission is denied or the device has no connectivity. A push is not the durable request record and must never be treated as confirmation of a visit.
- **Exact next step:** Continue the Follow-ups UX specification, beginning with task/request lifecycle states and transitions; do not begin implementation without separate authorization.
- **Handoff verification:** All three updated documents were fetched from GitHub after their writes and the device-push requirement was confirmed. PR #1 was refreshed and remained Open/Draft/unmerged. CI status after the final documentation commit was not established in this session.


### 2026-12-16 — Approve distinct terminal outcomes for follow-ups

- **Owner-authorized scope:** Record the owner's explicit approval that completed and rejected/cancelled follow-ups must remain separate terminal outcomes; documentation only.
- **Starting state checked:** Read the current Master Handoff, UX Decisions Log, Approved UI Design Spec, UI Architecture, Source Readiness, and README from `work/foundation-hardening`. Fetched PR #1: Open, Draft, not merged, targeting `main`; head SHA `8f5f132b55d60993544a5217ddf31e4ab3f759a3`. Both push CI run #281 (`49751348278`) and pull_request CI run #282 (`49751351656`) completed successfully for that head.
- **Work performed:** Added the approved terminal-outcome distinction to the detailed UX log and UI design spec; updated the Master Handoff summary/open-items and appended this session record.
- **Decisions confirmed/changed:** **انجام‌شده** means the intended action was carried out. **ردشده / لغوشده** means the item will not proceed and is closed without completion. They must remain distinct in history/reporting. This approval does not approve the assistant's proposed complete status list, exact status labels beyond these outcomes, transitions, reopening rules, or incoming-item/visit lifecycle behavior; those remain OPEN.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** All three updated files were fetched again from GitHub after sequential writes and their content/blob SHAs checked. PR #1 remains Open, Draft, unmerged; no merge or changes to `main`. CI was checked on the starting PR head as recorded above. No code tests were run specifically for this documentation-only decision.
- **Not done / limitations:** No application code, database, backend, API, migration, build, merge, release, or deployment action. The full lifecycle/status model, priorities, reminders, calendar, scheduling, and detailed transitions remain to be designed.
- **Risks, blockers, approvals needed:** None for this documentation update. This design approval is not implementation authorization.
- **Resulting project status:** The two terminal outcomes are owner-approved and recorded in all three authoritative project documents; the rest of the lifecycle remains open.
- **Exact next step:** Continue the lifecycle design by resolving the remaining status model and transitions before moving to priorities, reminders, calendar, and scheduling.


### 2026-12-16 — Specify follow-up review boundary, repeatable response cycle, and mandatory deferral reminder

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's explicit approvals on the Follow-ups lifecycle; documentation only.
- **Starting state checked:** Fetched the Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting blob SHAs: Master `6fdeb33d1b879bc21f1f49e099adb910011d74c7`, UX `b01aa13ba047098e2b3999c41379d549c122e4f1`, UI `165b8944a272efac833d19a3c17bd8397d57c598`. Refreshed PR #1: Open, Draft, unmerged, targeting `main`, head `4c92a5d916ea1cd509e0b2db4a05f0236c29f78e`. Push CI run #285 (`49751780435`) and pull_request CI run #286 (`49751790726`) both completed successfully for that head.
- **Work performed:** Added the approved lifecycle rules to the detailed UX log and UI spec; updated the Master Handoff summary and appended this dated session record.
- **Decisions confirmed:** (1) **در انتظار بررسی** is exclusive to new incoming items, not ordinary follow-ups. (2) Ordinary follow-ups may cycle repeatedly between **در حال پیگیری** and **منتظر پاسخ**; each transition is preserved as a separate history/activity event. (3) Deferral to **به تعویق افتاده** requires both reminder date and time. (4) At the reminder time the item becomes due/eligible for the due queue and an appropriate reminder may be surfaced, but its status does not automatically change to **در حال پیگیری**.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** Each document was updated sequentially and fetched again from GitHub after its write. The approved rules and this session record were checked in the fetched content. PR #1 and CI for the resulting head were refreshed after the documentation commits; exact resulting SHAs and CI state are recorded in the handoff verification below.
- **Not done / limitations:** Documentation only. No app code, scheduling engine, calendar, notification provider, push/local notification integration, API, database, migration, tests, build, merge, or deployment was changed or run. Exact notification channels/delivery/deduplication, snooze behavior, time-zone edge cases, calendar presentation, and the exhaustive status/transition model remain open.
- **Risks, blockers, approvals needed:** A deferred item must not become an un-timed parking lot; require date and time. Do not imply reminder delivery guarantees before notification design/implementation. This UX approval is not implementation authorization.
- **Resulting project status:** Incoming-review boundary, repeatable ordinary response cycle, and mandatory date/time for deferral are owner-approved and recorded in all three authoritative documents, subject to post-write verification.
- **Exact next step:** Continue specifying remaining Follow-ups lifecycle details (including priorities, reminder behavior, calendar presentation, and unresolved transitions) before implementation planning.
- **Handoff verification:** All three updated documents were fetched again from GitHub after their writes and the approved rules/session record were confirmed. Final blob SHAs: UX `c64159d7dece6982359bc7bd92c927ab54dd3c28`; UI `1b4395d0fab80df2ed779833e6ed6c0631c3f4d1`; Master `68dfcd37b915cab90ed3a16efbf522a06b1c43e4`. PR #1 was refreshed: Open, Draft, unmerged, base `main`, head `work/foundation-hardening`, resulting head SHA `71c9b2a55f82e15363db4e9e600d14afad75a756`. Push CI run #290 (`49753011420`) was `in_progress`; no pull_request run was returned for that head at the time of this check. No code tests were run in this documentation-only session.


### 2026-12-16 — Approve simple dated task reminders in Follow-ups

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's clarification that the Follow-ups calendar should support simple future-dated task reminders, analogous in simplicity to Google Tasks; documentation only.
- **Starting state checked:** Read the current Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting blob SHAs: Master `e63089008961ab95f22d4930c0f1a246df507c2e`; UX `dd63eeb0947a9fcac472f35eb9f70aef23875ad2`; UI `89d593fdc0babaefa44f3ad7679cf20fb1bbce3a`. Refreshed PR #1: Open, Draft, unmerged, base `main`, head `work/foundation-hardening`, head SHA `a99d83674766635efbe45dde087e2914752eb09a`. Push CI run #292 (`49753065226`) and pull_request CI run #293 (`49753077586`) both completed successfully for that starting head.
- **Work performed:** Added the approved simple-reminder behavior to the UX Decisions Log and Approved UI Design Spec; updated the Master Handoff summary and appended this session record.
- **Decisions confirmed:** A lightweight reminder is created with a task title and selected future date. It may stand alone and does not require a customer, owner, property, or other CRM association. When due, it must notify the owner and appear in Home → **برنامه روزانه**. The Google Tasks comparison is about simplicity only, not a requirement to copy its UI/features. A reminder to make a call is a task, not a confirmed meeting or visit.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** UX and UI documents were updated sequentially. This Master Handoff update follows those writes. All three files must be fetched again after the final write and their contents/blob SHAs verified; resulting PR head and CI must then be refreshed.
- **Not done / limitations:** Documentation only. No application code, calendar implementation, scheduling service, local/push notification integration, API, database, migration, tests, build, merge, or deployment was changed or run.
- **Open decisions:** Exact time-of-day support; notification channel/delivery and deduplication; recurring reminders; overdue behavior; completion/rescheduling controls; detailed calendar presentation. Do not infer these from the Google Tasks analogy.
- **Risks/guardrails:** Do not conflate a task reminder with a confirmed appointment or visit. Do not require a CRM relationship for standalone reminders. Do not claim notification delivery guarantees before implementation and platform permissions/connectivity are addressed. This design approval is not implementation authorization.
- **Resulting project status:** Simple standalone future-dated reminders, due notifications, and Home daily-plan surfacing are owner-approved at the UX/workflow level only.
- **Exact next step:** Continue with the remaining Follow-ups reminder/priority rules; do not begin implementation without separate owner authorization.
- **Handoff verification:** UX, UI, and Master files were fetched from GitHub after the three document writes; their approved reminder sections were present. Verified blob SHAs at that checkpoint: UX `dd63eeb0947a9fcac472f35eb9f70aef23875ad2`; UI `89d593fdc0babaefa44f3ad7679cf20fb1bbce3a`; Master `0b0a4585858f4fdc0f7b368850cc4904d4b37cf7`. PR #1 was refreshed as Open/Draft/unmerged, base `main`, head `work/foundation-hardening`, at `6c082f21fa2a0a47c4e8be625d93db0cc91cd247`. Push CI run #297 (`49754105720`) and pull_request CI run #298 (`49754111672`) were both pending for that checkpoint. This final handoff-verification note is itself a documentation-only follow-up commit; CI for the resulting new head is not claimed here. No code tests were run.


### 2026-12-16 — Specify separate timing and completion behavior for reminders

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's clarification of exact-time standalone task reminders versus start-of-day ordinary customer follow-ups; documentation only.
- **Starting state checked:** Read the current Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting blob SHAs: Master `8dc6cf787c2d5b9b2f319dd3d0e3a4538639211b`; UX `c2ef0d7ba8229ef2f2b9323b397437e2d4e6397e`; UI `7a0da8c0ba4dd1a0d1e5257cf2ef8dee2fedfc76`.
- **Work performed:** Added the approved distinction to the UX Decisions Log and UI Design Spec; updated the Master Handoff summary and appended this dated session record.
- **Decisions confirmed:** (1) Standalone scheduled tasks accept an exact date and time and notify at that scheduled time; CRM association is optional. (2) Ordinary customer follow-ups and similar office actions surface a reminder at the start of their due day and remain visible in the open list until the owner explicitly marks them **انجام‌شده**. (3) Explicit completion moves the item to **کارهای انجام‌شده**; notification display/delivery alone never completes it. (4) **ردشده / لغوشده** remains distinct from completed.
- **Still open:** Recurrence options; notification channels/delivery/deduplication/quiet hours/permissions; overdue grouping; detailed calendar/list presentation.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Not done / limitations:** Documentation only. No app code, calendar/scheduler, notification integration, API, database, migration, tests, build, merge, or deployment was changed or run.
- **Risks/guardrails:** Do not conflate standalone timed tasks with confirmed appointments/visits. Do not remove ordinary follow-ups merely because a reminder was shown. Completion requires an explicit owner action. Preserve rejected/cancelled as distinct from completed.
- **Resulting project status:** The two reminder timing models and explicit completion/move-to-completed behavior are owner-approved at UX/workflow level only.
- **Exact next step:** Resolve recurrence and remaining notification behavior before implementation planning; no implementation is authorized by this design approval.
- **Handoff verification:** UX, UI, and Master files were fetched from GitHub after the three document writes; the separate exact-date/time and start-of-day/explicit-completion rules were confirmed in the fetched contents. Verified blob SHAs at that checkpoint: UX `c2ef0d7ba8229ef2f2b9323b397437e2d4e6397e`; UI `7a0da8c0ba4dd1a0d1e5257cf2ef8dee2fedfc76`; Master `7b50d725152e643f895877693ca80f5197d6fb07`. PR #1 and CI for the resulting head are refreshed after this final handoff-verification commit; no code tests were run.



### 2026-12-16 — Finalize initial reminder timing, one-time scope, and overdue behavior

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Record the owner's final initial-scope decisions for standalone scheduled tasks and ordinary customer follow-ups; documentation only.
- **Starting state checked:** Fetched the current Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting blob SHAs: Master `e1af2dabd25b2cf7a6500d1edecd88677a9c7910`; UX `c2ef0d7ba8229ef2f2b9323b397437e2d4e6397e`; UI `7a0da8c0ba4dd1a0d1e5257cf2ef8dee2fedfc76`. The Master Handoff's mandatory Section 15 protocol was read before editing.
- **Decisions confirmed:** (1) Standalone Google-Tasks-like reminders support a title, exact calendar date, and exact time; notify at that selected date/time; no customer/owner/property link is required; this is not a confirmed meeting or visit. (2) Ordinary customer follow-ups and similar office actions notify at the start of their due day and appear in Home → **برنامه روزانه**. (3) They remain in the open Follow-ups list until the owner explicitly marks **انجام‌شده**, at which point they move to **کارهای انجام‌شده**. (4) If not completed by the due date, they remain open and are treated as overdue; reminder delivery/display does not complete them. (5) **ردشده / لغوشده** remains distinct from **انجام‌شده**. (6) For the initial scope, reminders are one-time; recurring reminders and repeated daily alerts are excluded and may be reconsidered after real-world use reveals a need. (7) Exact notification channels/delivery, deduplication, quiet hours, OS permissions, and visual calendar/list presentation remain open implementation/design details.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Not done / limitations:** Documentation only. No application code, scheduler, calendar, notification integration, API, database, migration, tests, build, merge, or deployment was changed or run. This approval is not implementation authorization.
- **Risks/guardrails:** Do not imply a notification was delivered when the relevant channel/OS permissions/connectivity do not support it. Do not remove overdue work from the open list or infer completion from notification delivery. Do not add recurrence or repeated daily alerts to the initial scope without a later owner decision.
- **Resulting project status:** The initial reminder timing, explicit completion/move-to-completed behavior, one-time scope, and overdue persistence behavior are owner-approved and documented in all three authoritative project documents.
- **Exact next step:** Continue remaining Follow-ups UX decisions. Revisit notification channels and visual presentation when needed; defer changes based on actual use/bugs to a separately documented future decision. No implementation is authorized by this approval.
- **Handoff verification:** UX and UI documents were fetched again from GitHub after their writes and verified to contain the one-time reminder scope, due-time behavior, overdue persistence, and completion rules. Verified blobs: UX `a79cd50a9ee4f449f2519c3b26743e108454b4c7`; UI `1ecb3e915a5db5ef2abd5a4a9fdfcd889ccf5eec`. The Master Handoff was fetched after its initial write (blob `322b55a996334755917cac2ef98af57ea24bb94b`) and is being updated with this verification note. Documentation commit containing the three initial writes: `1e8c846852722db440583c297173e9af711b0b42`. Flutter CI push run #310 (`49755159480`) and pull_request run #311 (`49755173154`) for that commit were both `in_progress` at the time of check. PR #1 was not modified; its last recorded state in the fetched handoff was Open/Draft/unmerged, and no PR metadata-read action was available in this session to refresh that state. No code tests were run.


### 2026-12-16 — Review external real-estate CRM and UX references

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Research and compare public real-estate CRM products, designer case studies, and GitHub projects for simple/useful workflow patterns; document the research only.
- **Starting state checked:** Fetched the Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`. Starting blob SHAs: Master `d026a51b362130e7676b6a3bc9e5bec1fd7070ca`, UX `a79cd50a9ee4f449f2519c3b26743e108454b4c7`, UI `1ecb3e915a5db5ef2abd5a4a9fdfcd889ccf5eec`. The Master Handoff and its mandatory Section 15 protocol were reviewed. Latest repository commit search returned `7983ffbbec249b673e115099fd6a7975ef0daf73`. No push or pull_request workflow runs were returned for that SHA. A PR metadata-read tool was not available in this session, so PR #1 state was not freshly verified.
- **Work performed:** Reviewed public material for EstBook, Full Broker, Realty CRM, Melk-o-Memar CRM, InsulaCRM, Follow Up Boss, and Dribbble real-estate CRM examples. Added a research-only benchmark section to the UX log and UI spec and a concise summary plus this session record to the Master Handoff.
- **Findings (not owner decisions):** EstBook is the strongest mobile-first portfolio reference for connected property/client/task flows; Full Broker is useful for clear operational information hierarchy and responsive presentation; Realty CRM demonstrates simple task buckets and preserved activity history; Melk-o-Memar offers Persian RTL/domain examples but has no established community adoption; InsulaCRM offers isolated calendar/timeline/search patterns but its wholesale orientation and broad status/automation model are too complex to copy wholesale; Follow Up Boss is a commercial lead-response/calling benchmark; Dribbble is visual-only inspiration.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** The three source documents were fetched before editing. Each document is updated sequentially using its current blob SHA, then all three must be fetched again and checked for the research sections. No application tests or CI claims are made for this documentation-only research update.
- **Not done / limitations:** No code was cloned, executed, or audited; no product was directly usability-tested; no security or production-readiness claims were validated. No application code, data, backend, API, database, migration, tests, build, merge, or deployment was changed or run.
- **Risks, blockers, approvals needed:** Do not mistake designer portfolio claims or README feature lists for independent product validation. Do not treat any research suggestion as owner-approved UX or implementation authorization. Keep all existing owner-approved Follow-ups rules intact.
- **Resulting project status:** External benchmark research is documented as non-binding reference material. No new product behavior or visual design was approved.
- **Exact next step:** Use the shortlist to inform a small number of Follow-ups design decisions only after owner discussion; keep the first version simpler than feature-heavy CRM examples.
- **Handoff verification:** All three updated documents were fetched again from GitHub after the sequential writes and their research sections/content were verified.


- **CI/PR checkpoint:** For verification commit `d32f8e1a7c256e26ab3bb6cd419eba78c4d81743`, GitHub returned Flutter CI push run #319 (`49756184624`) as **pending**; no pull_request run was returned for that SHA. PR #1 metadata could not be refreshed because the available GitHub connector actions in this session did not include a PR read operation. No merge was attempted.
- **Post-write verification:** Fetched all three documents again from GitHub after the sequential writes. Verified UX blob `45f6047e88f54f0572ca4665a67f4615193fec6a` contains the benchmark shortlist and caveats; UI blob `83da95daf51d7cdd1b0ebc8d5aeead55d6f10c68` contains the visual-reference section; Master blob `164313b78717804010971c46dd00ccc85254b2bd` contains the research summary and this session record. Latest commit/CI must be checked after this verification-note commit; PR metadata could not be refreshed because no PR read action was available.


## Connected workflow design review — person, property, and Follow-ups (proposal only, 2026-12-16)

The three core screens were reviewed as one journey rather than isolated modules. The recommended responsibility split is: **Person profile = relationship hub; Property file = asset/offer hub; Follow-ups = action hub.** Canonical records remain singular; linked references should navigate to the canonical record. Person-level communication history remains with the person; property/offer negotiations and property-specific events remain in their property/offer context. One actionable task/request must have one authoritative record; Home daily-plan surfaces and notifications are views/alerts, not duplicate work items and never completion signals.

Proposed end-to-end flow: open/create the canonical customer → review recorded requirements → inspect a reviewable property/customer match in Follow-ups, including evidence and unknowns → open the canonical property file and inspect its independent offer/status → create/update one follow-up to share the file or coordinate a visit → preserve the resulting interaction in the correct person/property contexts while the task remains open until explicitly resolved. The existing owner-approved rules remain authoritative: no automatic match sharing; a submitted viewing request starts **در انتظار هماهنگی**; a request is not a confirmed visit; customer identity, property status, offer terms, match outcome, follow-up state, and visit confirmation remain separate.

Potential UI cues for later owner review (NOT approved): compact last-interaction/next-action summary in person profile; a compact related-customers/requests entry point in property detail; and Follow-ups items that show action, due/overdue cue, status, and linked person/property/offer context. Avoid duplicating full task lists, copying whole profiles into property records, complex Kanban/status pipelines, or multiple independent copies of one event.

Still OPEN: meaningful-activity event taxonomy; whether and where to show last-interaction/next-action summaries; property presentation of multiple customers/offers/visits; Follow-ups row/card anatomy and calendar; priority model; repeated viewing requests; event references across timelines and audit presentation; complete relationship matrix. This review is a proposal only. No new owner approval or implementation authorization is implied.

### External reference register — sources reviewed and patterns considered

The sources below are the public materials used in the CRM benchmark and connected-screen review. "Pattern considered" means a design idea worth evaluating, not a claim that the source's implementation is proven or that HOSSEINI has adopted it.

1. **EstBook — mobile real-estate CRM case study:** https://contra.com/p/Y3UYmXcP-est-book-real-estate-crm-mobile-app-for-i-os-and-android  
   Pattern considered: mobile-first relationship between properties, clients, and tasks; list/calendar navigation and task context. The designer's 150+ screen/state and launch claims are portfolio claims, not independently validated usability evidence. The App Store and Google Play listings also describe property/client/task planning: https://apps.apple.com/us/app/estbook/id6794718893 and https://play.google.com/store/apps/details?id=com.estbook.app.
2. **Full Broker — product-design case study:** https://www.numaux.com/en/projects/full-broker  
   Pattern considered: clear information architecture across properties, clients, calendar, and follow-up; readable statuses, next steps, and responsive adaptations. It is a case study, not independent proof of production usage.
3. **Realty CRM — GitHub project:** https://github.com/nurpeisovnurbolofficial/realty-crm  
   Pattern considered: simple overdue/today/upcoming/done task buckets and a relationship between tasks, notes, and activity history. Repository feature descriptions and tests were not independently audited here; popularity/production quality are not established.
4. **Melk-o-Memar CRM — Persian/RTL GitHub project:** https://github.com/Erfaani/real-estate-crm  
   Pattern considered: Persian RTL terminology, property files with associated customers, contact reports, and quick/advanced search. Its small public repository footprint does not establish security, usability, or production quality.
5. **InsulaCRM — GitHub project:** https://github.com/InsulaCRM/InsulaCRM  
   Pattern considered only in isolation: activity timeline, calendar, global search, and quick contact actions. Its wholesaling focus, broad automation, and 14 lead statuses are explicitly not a model for HOSSEINI v1.
6. **Follow Up Boss — commercial CRM:** https://www.followupboss.com/  
   Pattern considered: lead-response and call-centric follow-up discipline. This is a commercial functional benchmark, not a source for copying UI or code.
7. **Dribbble — real-estate CRM visual search:** https://dribbble.com/tags/real-estate-crm  
   Pattern considered: visual exploration only. Screenshots do not prove workflow quality, accessibility, or real product behavior.
8. **Accolade broker CRM — designer case study:** https://www.ananyadesign.me/case-studies/broker-crm-workflow/  
   Pattern considered: design around the broker's decision and relationship context, not around an impressive AI score. The designer reports that an early predictive matching concept was rejected by 10 brokers because it bypassed broker judgment and preferences changed; matching was deferred in favor of giving brokers better context. This is a designer-reported case study, not independent research validation. It is a useful caution against over-automating HOSSEINI matching.
9. **Google Tasks — simplicity analogy only:** https://tasks.google.com/  
   Pattern considered: low-friction standalone task/reminder creation. This is not a real-estate CRM benchmark and does not imply copying its UI or full feature set; the owner's already-approved reminder rules remain the source of truth.

### Evidence and limitations
This was desk research of public portfolio pages, product listings, repository descriptions, and product pages. No code was cloned, executed, or audited; no product was directly usability-tested; no security audit or production validation was performed. Author claims are attributed as such. Existing approved HOSSEINI decisions override all external references. No new design is approved by this register.


### 2026-12-16 — Review the connected person/property/Follow-ups journey and consolidate source register

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Continue the previously suggested design review of the person profile, property file, and Follow-ups as one connected workflow; ensure the third/Master Handoff document explicitly records the external sources and the patterns considered. Documentation and desk research only.
- **Starting state checked:** Fetched the Master Handoff, UX Decisions Log, and Approved UI Design Spec from `work/foundation-hardening`; reviewed the Master Handoff's mandatory Section 15 protocol and the existing owner-approved person-profile, property, and Follow-ups requirements. Starting blob SHAs: Master `ac93a76977327f614193b099e7b17cff78fbc46a`, UX `45f6047e88f54f0572ca4665a67f4615193fec6a`, UI `83da95daf51d7cdd1b0ebc8d5aeead55d6f10c68`.
- **Work performed:** Added a non-binding connected-workflow review to the UX log and UI spec. Added a concise cross-screen synthesis and a source register with URLs and the specific patterns considered to this Master Handoff. Added Accolade as a supplementary cautionary case study for human-reviewed matching and recorded Google Tasks strictly as a simplicity analogy already present in the approved reminder context.
- **Design synthesis (proposal, not owner approval):** Person profile is the relationship hub; property detail is the property/offer hub; Follow-ups is the action hub. Canonical linked records remain singular; person-level communication history and property/offer-specific history retain their appropriate contexts; each actionable task/request has one authoritative record. The example journey connects customer requirements, reviewable match, canonical property/offer inspection, and explicit follow-up/visit coordination without automatic sharing or duplicate task records.
- **Decisions confirmed/changed:** No new owner-approved UX/UI decision. Existing approvals remain unchanged. Exact summary cues, timeline event taxonomy, linked-record card anatomy, priority/calendar presentation, and repeated viewing-request behavior remain OPEN.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Not done / limitations:** No code cloned/executed/audited; no direct usability testing; no security/production validation. No application code, data, API, backend, database, migration, tests, build, merge, or deployment was changed or run. No approval to implement.
- **Risks/guardrails:** Do not mistake external examples for validated product requirements. Do not import complex Kanban/status/automation breadth. Preserve the existing no-auto-send matching rule, incoming viewing-request state, canonical person model, and distinction between person and property/offer history.
- **Resulting project status:** Connected-screen review is documented as a proposal; the Master Handoff now records the full source register and the pattern considered for each reference.
- **Exact next step:** Present the cross-screen recommendations for owner review; only after explicit approval should any specific open design item be promoted to APPROVED or implementation planning.
- **Handoff verification:** Pending sequential post-write fetch/verification of all three updated documents and a workflow-run check for the resulting head. PR metadata read is not available among the discovered GitHub connector actions; no merge attempted.


- **Final handoff verification (2026-12-16):** Re-fetched all three documents after the sequential writes. UX blob `9d7aa8ed6df4c7da2162b9533bd282b4a0d9a762` contains the connected workflow proposal; UI blob `d5825d9362b6859e0f8106f1bd15377324398d3e` contains the connected-screen interaction proposal; Master blob at this checkpoint `09fa5ea85d3acbfdf390a9dd2351d686431ebd47` contains the connected workflow synthesis, full external source register, Accolade cautionary reference, and this session record. GitHub Actions returned no push-triggered or pull_request-triggered workflow runs for resulting commit `725920372af582e3484c444253efa0fa2c18a12b`; therefore CI status is **not established**, not passed. A PR metadata-read action is not available among the discovered connector actions, so PR #1 state was not freshly verified; its last recorded state remains Open/Draft/unmerged. No merge was attempted. No code tests were run.


## Detailed three-screen scenario proposal — 2026-12-16 (not owner-approved)

A follow-on design proposal was prepared after the owner agreed to examine the connected person/property/Follow-ups journey through one customer and two properties. It expands the prior connected-screen review in the UX log and UI spec; it does not promote any proposal to APPROVED.

- **Scenario fixture (fictional only):** customer مریم رضایی needs to buy an administrative office in Vanak/Jordan, 110–130 m², up to 75 billion Toman, at least two rooms, parking required. Property A: 120 m² in Vanak, two rooms, parking, active sale offer 72 billion; all recorded mandatory criteria match. Property B: 125 m² in Jordan, two rooms, parking, active sale offer 76 billion; it fails the known budget ceiling and must not be shown as an eligible match.
- **Person profile proposal:** preserve the approved identity header, section order, role-specific accordions collapsed by default, communication history, notes, and activity. Show requirements in the customer role section with provenance/validity and unknowns. A next-action cue may appear only in the existing near-term-actions section when backed by the one authoritative linked task; last interaction belongs in communication history.
- **Property file proposal:** preserve the approved property hero and detail structure; separate physical property from independent offers. Add a compact related-customers/requests entry point with distinct factual states: match awaiting review, actually shared, explicitly interested, viewing requested/awaiting coordination, confirmed visit. Use canonical person and exact offer links; do not duplicate mini-profiles.
- **Follow-ups proposal:** keep incoming items at the top, distinct from ordinary open work and completed/rejected history. Match suggestion for Property A shows evidence and unknowns and requires owner review before sharing. Property B is excluded for its budget mismatch, without fuzzy scoring. Any subsequent next action is one authoritative follow-up linked to customer/property/offer. A customer viewing request is a separate incoming item initially «در انتظار هماهنگی»; push is only an alert and never completion.
- **Cross-screen rules:** canonical links; restore list search/filter/scroll state where practical; person communication history versus property/offer negotiation history remain properly scoped; linked views may reference one event but must not create duplicate events/tasks. Customer need, property fact, offer terms, match result, follow-up urgency, and visit-confirmation state remain independent.
- **References/patterns:** this proposal applies the previously recorded selective lessons from EstBook (mobile-first linked workflows), Full Broker (clear hierarchy), Realty CRM (task/history separation), Melk-o-Memar (Persian RTL and property/customer context), Follow Up Boss (action-oriented follow-up), and Accolade (evidence-led, broker-controlled matching). The full URLs, caveats, and limitations remain in the External real-estate CRM source register above; no external screen or code was copied.
- **Status:** proposal only. Exact card anatomy, placement, labels, event taxonomy, multiple-record density, repeated viewing-request behavior, and final visual measurements remain OPEN. No new owner-approved design decision. No code, data, API, backend, database, migration, tests, build, merge, or deployment work was performed or authorized.

### 2026-12-16 — Prepare detailed three-screen scenario proposal

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** After the owner agreed to the proposed next step, prepare a detailed design proposal for the person profile, property file, and Follow-ups using one customer and two properties. Documentation/design exploration only; no implementation authorization.
- **Starting state checked:** Fetched the Master Handoff, UX Decisions Log, and Approved UI Design Spec from the working branch; reviewed existing approved profile section order and accordion behavior, property/offer separation, Follow-ups incoming/open/completed distinctions, reminder timing, and the previous connected-screen proposal. Starting blob SHAs: UX 9d7aa8ed6df4c7da2162b9533bd282b4a0d9a762, UI d5825d9362b6859e0f8106f1bd15377324398d3e, Master 97edd1b00fd27c9c431ba1f2ffab4121a831c421.
- **Repository state checked:** PR #1 is Open, Draft, and unmerged; head branch work/foundation-hardening, head commit e171255ed23d229b04fe197a938221871ca11ce4, base main. For that commit, one push-triggered and one pull_request-triggered GitHub Actions run both completed successfully; combined commit status endpoint returned no status contexts. No merge attempted.
- **Work performed:** Added the detailed scenario proposal to the UX log and UI spec, and this summary/session record to the Master Handoff. Scenario data is explicitly fictional and is used only to test screen continuity and strict matching behavior.
- **Design result (proposal only):** one canonical customer; two independent property records and offers; one fully eligible property with visible evidence; one property excluded by a known budget failure; owner-controlled sharing; one authoritative follow-up; a separate viewing-request path; canonical navigation and non-duplicated event references.
- **Decisions approved/changed:** None. The owner's agreement authorized preparation of this proposal only. No proposal is marked APPROVED.
- **Files changed:** docs/UX_DECISIONS_LOG_2026-12-15.md, docs/APPROVED_UI_DESIGN_SPEC.md, docs/PROJECT_MASTER_HANDOFF.md.
- **Not done:** No application code, data, backend, API, database, migration, test, build, merge, release, or deployment changed or run. No real customer/property data was used.
- **Open questions:** exact screen placement and card anatomy; event taxonomy; multiple customers/offers/visits density; repeated viewing requests; final labels and visual measurements. Owner review is required before any item is promoted to APPROVED.
- **Risks/guardrails:** Do not treat the sample properties as real inventory. Do not relax the all-mandatory-criteria matching rule or invent scores. Do not equate link sent/opened with interest. Do not equate viewing request with confirmed visit. Do not duplicate tasks or timeline events. Do not implement without separate authorization.
- **Next step:** Present the three-screen scenario to the owner for critique; revise only the requested parts, then ask for explicit approval of specific decisions before implementation planning.
- **Handoff verification:** Pending sequential post-write fetch/verification of all three documents. No PR merge attempted.


### 2026-12-16 — Owner approval of connected person/property/Follow-ups architecture

- **Contributor/agent:** ChatGPT.
- **Owner decision:** The owner reviewed the detailed fictional one-customer/two-property scenario and replied «اوکیه» to the three-screen responsibility model and end-to-end journey. This is recorded as explicit approval of the conceptual architecture and cross-screen behavior, not of every visual detail.
- **Approved scope:** Person profile as the canonical relationship hub; property file as the canonical physical-property/independent-offer hub; Follow-ups as the authoritative action and incoming-work hub. Canonical linked-record navigation; no duplicate tasks or activity events; person communications versus property/offer negotiations remain properly scoped; customer requirements, property facts, offer terms, match eligibility, task urgency, and visit-confirmation state remain distinct. All mandatory matching criteria remain strict; known mandatory failure excludes a property from eligible matches. Suggestions require owner review before sharing; sent file does not imply customer interest; viewing request starts «در انتظار هماهنگی», not confirmed.
- **Illustrative scenario:** The fictional customer/property values remain test fixtures only. The sample 72b property satisfies the 75b ceiling; the 76b property does not. This does not create real records or inventory.
- **Approval exclusions / still OPEN:** exact card/row placement and anatomy, dimensions/typography, detailed relationship labels, event/timeline taxonomy, multiple-record density, repeated viewing-request edge cases, and final visual polish. These need separate owner decisions. Existing approved screen order, accordion defaults, property hero, navigation, and reminder timing remain unchanged.
- **Files updated:** UX Decisions Log and Approved UI Design Spec now explicitly distinguish the owner-approved architecture from open visual details. This Master Handoff records the owner decision and approval boundary.
- **Implementation authorization:** None. No application code, data, backend, API, database, migration, tests, build, merge, release, or deployment was changed or authorized.
- **Repository state before this documentation update:** PR #1 Open/Draft/unmerged, branch work/foundation-hardening. The preceding scenario commit's push and pull_request Actions runs completed successfully. No merge attempted.
- **Next step:** Continue with detailed visual/component design for the still-open parts only after presenting each specific proposal for owner review. Do not start implementation without separate explicit authorization.
- **Handoff verification:** Pending post-write fetch/verification of all three documents and latest CI/PR state.


### 2026-12-16 — Prepare detailed visual/interaction proposal for the connected three-screen workflow

- **Contributor:** ChatGPT.
- **Owner-authorized scope:** Design exploration and documentation only for the already owner-approved person-profile / property-file / Follow-ups responsibility model. No coding or implementation.
- **Starting state freshly checked:** Branch `work/foundation-hardening` points to `b6666eac09cc8ebeb8585faf16301b0043269d7c`; PR #1 is Open, Draft and unmerged. Push workflow run `49759310728` and pull_request workflow run `49759321022` for that commit both completed with conclusion `success`; combined commit statuses endpoint returned no status entries. The Master Handoff's earlier snapshot text mentioned `7983ffbbec249b673e115099fd6a7975ef0daf73`, which does not match the currently fetched branch head; this session records the live branch SHA as authoritative for this check.
- **Documents fetched before work:** UX Decisions Log blob `e350c484e59139775f44438a32c1cb906e3a031f`; UI Design Spec blob `d02ca71f9bc46bc8ed29ce79f140ee69f7c41da9`; Master Handoff blob `4240c8f9da0a229caa832d789952b6873bc3f670`.
- **Research basis:** Reused the existing source register (EstBook, Full Broker, Realty CRM, Melk-o-Memar, InsulaCRM, Follow Up Boss, Dribbble, Accolade and Google Tasks) and revisited public listings/case-study descriptions. Useful patterns: EstBook's mobile property/client/task continuity; Full Broker's readable information hierarchy and statuses; Realty CRM's overdue/today/upcoming/done grouping and activity context. These are desk-research patterns, not independently validated usability evidence. Existing HOSSEINI approvals override external examples.
- **Work performed:** Prepared a coordinated visual and interaction proposal for all three screens, aligned to the approved light icy-blue/white palette and moderately frosted Liquid Glass direction. The person profile is treated as relationship hub; property detail as asset/offer hub; Follow-ups as action/incoming-work hub. Defined proposed screen anatomy, information hierarchy, canonical navigation, empty/unknown handling, and key state/interaction constraints. Appended proposal-only sections to UX and UI docs and this session record to the Master Handoff.
- **Approval status:** The three-screen responsibility model remains APPROVED. Every new layout, card anatomy, spacing, typography, semantic color, component state and microinteraction in this proposal remains OPEN / awaiting owner review. No owner approval is inferred from this documentation update.
- **Not done:** No code or asset was changed; no Figma file, image mockup, prototype, test, build, database, backend, API, migration, merge, release or deployment was created or run. No real customer/property data was used; all screen examples are illustrative.
- **Risks/guardrails:** Do not import external products' color systems, desktop tables, default Kanban, broad status taxonomies or opaque matching scores. Preserve strict mandatory matching, explicit owner approval before sharing, separate visit coordination, distinct task outcomes and canonical records.
- **Next step:** Present the three proposed screen specifications to the owner for review. Revise any disputed details and mark only explicitly accepted items as APPROVED. Implementation remains prohibited until separately authorized.
- **Handoff verification:** Pending sequential post-write fetch of all three documents and fresh PR/CI check.


### 2026-12-16 — Owner approval of three-screen direction with property-visual preservation constraint

- **Owner decision:** The owner accepted the overall proposed visual/interaction direction for Person Profile, Property Detail and Follow-ups. Explicit caveat: preserve the previously agreed visually rich Property Detail presentation and its beauty; do not simplify or replace it.
- **Binding property visual decisions to preserve:** Large rounded high-quality photo hero; title/location/price-or-offer/status overlay on restrained dark gradient; bright separated information cards below; expandable sections rather than tabs; existing gallery and property-to-property swipe behavior; full-screen gallery gestures; luxury/minimal real-estate presentation with strong photography, generous spacing, clean Persian typography, restrained dark surfaces and controlled glass/blur. Aurex Living is inspiration only, not a template. Property asset and sale/rent offers remain distinct.
- **Scope of approval:** This confirms the overall design direction and reaffirms previously approved property visual decisions. It does not approve exact new dimensions, final typography or semantic color tokens, all microinteractions, or implementation.
- **Implementation boundary:** No code, assets, data, backend, API, database, migration, tests, build, merge, release or deployment authorized. The three-screen proposal remains documentation/design only pending detailed review of remaining open items.
- **Next step:** Continue detailed review of Person Profile and Follow-ups while treating Property Detail's existing visual model as a protected baseline. Any proposed change to its hero, gallery, or visual character must be presented separately for explicit owner approval.
- **Source documents fetched before this entry:** UX `adfe57e8abf5bfe4a65ce9a0fb48bcb15e1c6407`; UI `3760d3b8394d02a77c7a95d3216e79ad02862620`; Master `3eda7d38d921d9ceb1acd62d7f8957492a6f71f2`.
- **Handoff verification:** Pending sequential post-write fetch.


### 2026-12-16 — Refine Person Profile and Follow-ups design using benchmark patterns

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Continue design exploration for Person Profile and Follow-ups using the previously reviewed real-estate CRM references. Preserve the approved Property Detail visual model and refine only its relationship links. No coding or implementation.
- **Starting state checked:** Fetched the three source documents from `work/foundation-hardening`. UX blob SHA `71b0d4fe60307613bf76d4d25c2a074aa13303e3`; UI blob SHA `63fbed29eb46029880f6052d7597af01afbde4c5`; Master blob SHA `e6c4062a626849694b9631dd5aa046f3f6800824`. Live PR #1 is Open, Draft and unmerged; head commit `771cde0c3435ec12e6d05b10f7f2e135986f47db`. Pull-request workflow run `49760906861` completed successfully. Combined commit-status endpoint returned no status entries. No merge attempted.
- **Research application:** Reused the existing benchmark register: EstBook/Full Broker for mobile continuity and information hierarchy; Realty CRM for overdue/today/upcoming/completed clarity; Follow Up Boss for action-oriented next-step visibility without importing its pipeline; Melk-o-Memar for Persian/RTL context. These are pattern references, not independently validated product-quality claims.
- **Work performed:** Added a more detailed proposal for Person Profile and Follow-ups to the UX Decisions Log and UI Design Spec. Refined header/contact actions, role accordions, person-level communication timeline versus audit history, incoming-item cards, match evidence review, viewing-request coordination, open-work grouping, completion/rejection distinction, lightweight calendar and reminder creation. Property Detail was explicitly limited to canonical relationship links; its hero/gallery/visual model was not redesigned.
- **Decisions confirmed/changed:** No new owner decision. Previously approved section order, role accordions collapsed by default, incoming-item separation, exact reminder timing, distinct completed versus rejected/cancelled outcomes, and viewing-request initial state remain unchanged. All new visual/layout details are PROPOSAL / OPEN, not Approved.
- **Files/artifacts changed:** `docs/UX_DECISIONS_LOG_2026-12-15.md`; `docs/APPROVED_UI_DESIGN_SPEC.md`; `docs/PROJECT_MASTER_HANDOFF.md`.
- **Verification performed:** Initial live fetch of all three documents and PR/CI state. Post-write fetch and SHA/content verification completed; see verified blob SHAs in the final handoff response. No application tests/build were run because no application code was changed.
- **Not done / limitations:** No code, assets, Figma file, prototype, test, build, database, backend, API, migration, merge, release or deployment. No real customer/property data used. Exact visual tokens and edge-case decisions remain open.
- **Risks, blockers, approvals needed:** Owner review required for the proposed layout/card anatomy, calendar presentation, timeline taxonomy, repeated viewing-request behavior, semantic colors, dimensions and microinteractions. Implementation remains unauthorized.
- **Resulting project status:** Documentation-only design proposal updated; PR remains Draft/unmerged. The existing property-detail visual baseline remains protected.
- **Exact next step:** Present the refined Person Profile and Follow-ups proposal to the owner; incorporate feedback and mark only explicitly accepted details Approved. Do not code until separately authorized.
- **Handoff verification:** Pending sequential post-write fetch and verification of all three updated documents.


### 2026-12-16 — Owner approval: Person Profile structure and owner visibility rule

- **Contributor/agent:** ChatGPT.
- **Owner decision:** The owner explicitly approved the detailed Person Profile structure and behavior, with one mandatory clarification: customer status does not imply owner status. The «اطلاعات مالک» section must appear only when the person has at least one actual ownership relationship to a property registered in the system. If no such registered relationship exists, omit the section entirely; do not render an empty/placeholder accordion. Ownership must not be inferred from customer status, property inquiries, contact/representative relationships, or unverified claims.
- **Other approved Person Profile elements:** One canonical identity header with only genuine role chips; conditional communication shortcuts; upcoming actions only when real authoritative linked items exist; independent role accordions collapsed by default; person-level communication timeline; distinct internal notes; separate profile activity/audit history; canonical links and no duplicate tasks/events.
- **Approval boundary:** Person Profile structure/behavior is now Approved subject to the owner-section condition. Exact visual tokens, dimensions, typography, and remaining component states are still open. The detailed Follow-ups visual/interaction proposal remains open pending separate owner review. No code or implementation authorization was granted.
- **Starting state checked:** All three documents fetched from work/foundation-hardening; UX blob SHA 622bff9a9a2b9e0552500e101249cbb58e1d0147; UI blob SHA 62748bfde40a2c5545ca59c80d43ad989b459d28; Master blob SHA b161f422f5e7da982b54eefaf44f4e245454f175. PR #1 was Open, Draft, and unmerged, with head commit 1bab35ca37e8220bb8c48c9dde19c20df16c02a1. Pull-request workflow run 49761741986 completed successfully; combined commit-status endpoint returned no status entries. No merge attempted.
- **Work performed:** Documentation-only recording of the explicit Person Profile approval and the owner-role visibility constraint in the UX log, UI specification, and Master Handoff.
- **Not done:** No application code, assets, Figma file, prototype, tests, build, database, backend, API, migration, merge, release, or deployment changed or performed. Follow-ups proposal not approved in this turn.
- **Next step:** Continue reviewing the Follow-ups proposal separately. Keep Person Profile approved within the stated boundary; do not begin implementation until separately authorized.
- **Handoff verification:** Pending sequential post-write fetch and SHA/content verification of all three documents.


### 2026-12-16 — Post-write handoff verification addendum

- Sequential post-write fetch completed for all three required documents. Verified UX blob SHA `e6f35eab7ee183cd8b5b569f8b60e6ad3aeeb567`, UI blob SHA `a2cb9c11241a97ef9ca10f3fba366f7e90079922`, and Master blob SHA `3697992cfcac5db8b52f392eb6e10ac6f0541ba4` before this addendum. The approval wording and owner-section visibility constraint were confirmed in the fetched contents.
- At the time of this check, PR #1 remained Open, Draft, and unmerged; its head was `19f11ed6caf211cc653000d9dee5a04cfc48c12c`. Workflow run `49762809766` for that head was queued, not completed. The combined commit-status endpoint returned no status entries. Do not describe CI as passed or failed based on this queued run.
- This addendum itself is a documentation-only update. A final sequential fetch of the Master Handoff and current PR/CI state is still required after this commit.


### 2026-12-16 — Owner approval: Follow-ups incoming-work separation

- **Contributor/agent:** ChatGPT.
- **Owner decision:** The owner explicitly approved keeping «ورودی‌های جدید» as a distinct section at the top of Follow-ups, separate from ordinary day-to-day open work. Requests and items awaiting review or owner decision must not be mixed into overdue/today/upcoming work before explicit review and triage.
- **Approved conceptual order:** Incoming items first; ordinary open work grouped into overdue/today/upcoming; completed and rejected/cancelled outcomes remain distinct; calendar remains inside Follow-ups and uses the same authoritative items without creating duplicate tasks.
- **Approval boundary:** This confirms the information hierarchy and separation rule only. Exact card anatomy, header/action placement, dimensions, typography, semantic colors, calendar details, empty/loading/error states and remaining interaction edge cases remain OPEN. No coding or implementation authorization is granted.
- **Starting state checked:** Fetched all three required documents from `work/foundation-hardening`: UX blob SHA `e6f35eab7ee183cd8b5b569f8b60e6ad3aeeb567`; UI blob SHA `a2cb9c11241a97ef9ca10f3fba366f7e90079922`; Master blob SHA `7e28bb4850ac17338e6bb2b8349fb11010ee12a8`. PR #1 was Open, Draft and unmerged; the API reported current head `dc8ad7a2fd20e02c57481c94237c84a81ecab5c1`. A workflow run for prior commit `1bab35ca37e8220bb8c48c9dde19c20df16c02a1` was successful, but it is not evidence for the current PR head. Combined status response for the prior commit contained no status entries.
- **Work performed:** Documentation-only recording of this explicit owner decision in the UX log, UI specification and Master Handoff.
- **Not done:** No application code, assets, Figma file, prototype, tests, build, database, backend, API, migration, merge, release or deployment.
- **Next step:** Continue reviewing remaining Follow-ups details; mark only explicitly accepted details Approved. Do not implement until separately authorized.
- **Handoff verification:** Pending sequential post-write fetch and current PR/CI verification.


### 2026-12-16 — Owner approval: Follow-ups incoming-card progressive disclosure

- **Contributor/agent:** ChatGPT.
- **Owner decision:** The owner explicitly approved compact summary-only incoming cards in their default collapsed state. Opening a card reveals full relevant details, evidence, unknown/missing information and available owner decision actions. The collapsed card must remain scannable, not a dense miniature form.
- **Expanded information categories:** As applicable, show the canonical person profile; exact property/offer record; original customer request/message; customer-proposed visit time if supplied; received timestamp; missing/unknown information; and relevant coordination/review history. Item-specific actions must preserve approved domain rules, including that opening/reviewing a viewing request does not confirm the visit.
- **Approval boundary:** This approves the progressive-disclosure pattern and information categories only. Exact dimensions, typography, colors, iconography, animation, field ordering and remaining edge cases stay OPEN. No coding or implementation authorization is granted.
- **Starting state checked:** UX blob SHA `0e4809884808e7f8efed651f9983044958619e61`; UI blob SHA `4edf95bdf603f971eaac8cf2745aeb26a34cc504`; Master blob SHA `5802e7524216b3bec45bbd3959b2f635878b125d`, fetched from `work/foundation-hardening`. PR #1 Open, Draft and unmerged; head `027f72e0066399fa3fcd4e86a0cdb390b5a5cbce`. Workflow run `49763325797` was in progress at inspection; combined status endpoint returned no status entries. No merge attempted.
- **Work performed:** Documentation-only recording of the explicit owner decision in the UX log, UI specification and Master Handoff.
- **Not done:** No application code, assets, Figma file, prototype, tests, build, database, backend, API, migration, merge, release or deployment.
- **Next step:** Continue reviewing remaining Follow-ups details. Treat only explicitly accepted details as Approved; do not implement until separately authorized.
- **Handoff verification:** Pending sequential post-write fetch and current PR/CI verification.


### 2026-12-16 — Owner approval: actions only inside expanded incoming cards

- **Owner decision:** Collapsed «ورودی‌های جدید» cards show only compact summary and status; no decision buttons or direct action controls are shown. All review, decision and action controls are available only after opening the card and inspecting its details/evidence.
- **Rationale:** Reduce accidental or premature actions on unreviewed incoming work.
- **Boundary:** Item-specific authorization, evidence requirements and domain state transitions are unchanged. Exact labels, layout/order, confirmation dialogs and edge cases remain OPEN. No coding or implementation authorization is granted.
- **Starting state checked:** UX blob SHA `61034092f7598a9f492d2559651a52937406702a`; UI blob SHA `b04e55f36bf3874a3061936c1c23e2a74c90d4bd`; Master blob SHA `5386fab2095c55259b81074dc174526050f8c452`. PR #1 Open/Draft/unmerged at `5be8314c7fb8c1e3af4788500b491f4cd59468af`. Workflow run `49763650857` was in progress; combined status returned no entries.
- **Work performed:** Documentation-only recording in the UX log, UI specification and Master Handoff.
- **Not done:** No application code, assets, prototype, tests, build, database, backend, API, migration, merge, release or deployment.
- **Next step:** Continue remaining Follow-ups interaction details; implement only after separate explicit authorization.
- **Handoff verification:** Pending post-write fetch and current PR/CI verification.


### 2026-12-16 — Owner approval: expanded incoming-item detail hierarchy

- **Owner decision:** The owner explicitly approved this order inside expanded «ورودی‌های جدید» cards: (1) Original request — what the customer actually sent/asked; (2) Information and evidence — known facts, unknown/missing information and what needs verification; (3) Owner actions — decisions/actions currently available for the item.
- **Reasoning:** The owner should understand the request and inspect its evidence/gaps before acting; actions must not precede their supporting context.
- **Approval boundary:** Content hierarchy/order only. Exact typography, dimensions, visual treatment, action labels, confirmation behavior and item-specific fields remain OPEN. No coding or implementation authorization is granted.
- **Starting state checked:** UX blob SHA `fa191397b50dc7175b12a1da2b57ea79f8d918e4`; UI blob SHA `b74d2165b331b6e1e459a7ec8bc0aa2945e1c0bb`; Master blob SHA `143880a11dcbe9893c00b080af5e4e32d74acf4f`. PR #1 Open/Draft/unmerged at `97b16ae4ad11bee64137f4619da354613aed3f6a`. Workflow run `49763857510` was in progress; combined status returned no entries.
- **Work performed:** Documentation-only recording in the UX log, UI specification and Master Handoff.
- **Not done:** No application code, assets, prototype, tests, build, database, backend, API, migration, merge, release or deployment.
- **Next step:** Continue remaining Follow-ups details; only explicitly accepted details become Approved; no implementation until separately authorized.
- **Handoff verification:** Pending post-write fetch and current PR/CI verification.


### 2026-12-16 — Owner approval: collapsed incoming-card summary fields

- **Owner decision:** The owner explicitly approved five fields for a collapsed «ورودی‌های جدید» card: (1) incoming item type; (2) review/status state; (3) person name and role, only when known/available and never inferred; (4) one-line request summary; (5) received date/time.
- **Interaction continuity:** The collapsed card remains compact and has no decision buttons/direct action controls. Expanded details/evidence and all owner actions appear only after opening the card, in the approved order: original request; information/evidence and unknowns; owner actions.
- **Approval boundary:** Five-field content set and compact-summary intent only. Exact typography, dimensions, icons, semantic colors, date formatting, truncation and empty/unknown-data handling remain OPEN. Missing values must not be invented. No coding or implementation authorization is granted.
- **Starting state checked:** UX blob SHA `e467da0ab5f25f7a4f8fc709e9a130d8a636f76b`; UI blob SHA `3a335d73034886351e57858856637e0ad766335a`; Master blob SHA `3f888f022f3df4df889a6071d97bbf66627fa1ea`. PR #1 Open/Draft/unmerged at `fb4a708c63107e484c0495d44b0cedb9626759ee`. Workflow run `49764042812` was in progress; combined status returned no entries.
- **Work performed:** Documentation-only recording in the UX log, UI specification and Master Handoff.
- **Not done:** No application code, assets, prototype, tests, build, database, backend, API, migration, merge, release or deployment.
- **Next step:** Continue remaining Follow-ups design details. Implementation remains unauthorized unless separately approved.
- **Handoff verification:** Pending post-write fetch and current PR/CI verification.

### 2026-12-16 — Owner approval: HOSSEINI AI head-avatar visual direction

- **Owner approval:** The owner approved the visual direction for the HOSSEINI AI agent identity: retain the existing smiling 3D head logo as one consistent character; head only, without neck or shoulders; preserve its recognizable face, brown hair and smile.
- **Approved treatment:** Add restrained Liquid Glass qualities through subtle edge highlights, controlled reflections and refined depth. Keep the face opaque/readable and avoid turning the whole head into a glass object.
- **Approved behavior concept:** The same character has five states—idle/ready, listening, thinking, speaking and success—with restrained natural reactions through eyes, blinking, eyebrows and mouth. No alternate avatar identities.
- **Reference boundary:** OpenAI Dots, Meta agent reactions and Grok are broad inspiration references only; no direct copying.
- **Still open:** Exact expressions/poses, animation timing and curves, transitions, intensity, asset production, placement and component sizing remain unapproved design details.
- **Authorization boundary:** This is a design-direction approval only. It does not authorize generating or editing image assets, Figma work, code, tests, builds, database/backend/API changes, migration, merge, release or deployment.
- **Starting state checked:** The three required documents were fetched from `work/foundation-hardening` with blob SHAs UX `355bfd6e051e53b22ce815ae389dcc7cde6f0b30`, UI `1041e9533fc97a800e4150ccfcfe9b5a6df2f31b`, and Master `aa723125d3fd3b00037fd8b16e132cb2735572df`. PR #1 was Open/Draft/unmerged. Workflow run `49764392724` for commit `43fa0c08c61d34eb06f82c91e680d0025a36feb0` completed successfully; combined commit status returned no entries. No merge was attempted.
- **Work performed:** Documentation-only update to the UX decision log, approved UI design specification, and Master Handoff.
- **Not done:** No image assets, Figma file, application code, tests, build, data, backend, API, migration, merge, release or deployment were changed or performed.
- **Next step:** Continue visual design detail review only as requested. Keep implementation blocked until separately authorized.
- **Handoff verification:** Sequential post-write fetch and SHA/content verification of all three documents is required before declaring this documentation handoff complete.


### 2026-12-16 — Owner approval: daily Follow-ups groups and task details

- **Contributor/agent:** ChatGPT.
- **Owner decision:** The owner approved three independent accordion groups for ordinary open work, ordered «عقب‌افتاده»، «امروز»، «آینده». Each group title shows its item count. The overdue group receives stronger emphasis only when it contains items; an empty group must not appear as an active warning.
- **Expanded task details:** Opening a task reveals title/description, canonical linked person/property/offer where applicable, due date/time and due-date change history, notes, and follow-up activity history. Explicit actions may include completion, rescheduling, and cancellation/rejection as appropriate. Opening a task or receiving/dismissing a notification never completes it; completion requires explicit owner action. Completed and rejected/cancelled remain distinct.
- **Continuity:** The separately approved «ورودی‌های جدید» section remains above and separate from these ordinary task groups. Incoming items awaiting review are not ordinary daily work until explicitly triaged.
- **Approval boundary:** Structure, count placement, conditional overdue emphasis, and task-detail/action principles approved. Exact row/card anatomy, typography, spacing, colors, icons, motion, confirmation dialogs, and edge cases remain OPEN. This is design approval only; no implementation authorization.
- **Starting state checked:** UX blob SHA `6ccf2004f61fdafe6cbed07c718aa71cc7d9222b`, UI blob SHA `cb1651a5a27569e70d4e621863c57f07bd521de6`, Master blob SHA `24c8f64a84144600c42e4dcd86f0e1d5af56d518`, all fetched from `work/foundation-hardening`. PR #1 was Open, Draft, unmerged at head `111d9dc7f2cd425634f51f133e5867de8e49478f`. Workflow run `49796331084` for that head was completed successfully; combined status returned no status entries. No merge was attempted.
- **Work performed:** Documentation-only recording in the UX decision log, approved UI design specification, and Master Handoff.
- **Not done:** No application code, data, assets, Figma file, tests, build, database, backend, API, migration, merge, release, or deployment.
- **Next step:** Continue remaining Follow-ups design details. Keep implementation blocked until separately authorized.
- **Handoff verification:** Sequential post-write fetch and SHA/content verification of all three documents, followed by PR/CI status recheck.


### 2026-12-16 — Owner approval: inline expansion for Follow-ups tasks

- **Contributor/agent:** ChatGPT.
- **Owner decision:** The owner explicitly approved inline expansion as the default response to tapping a task row in Follow-ups. The task details open within the existing list; tapping the same row again collapses them. Do not navigate to a dedicated detail screen for routine task inspection.
- **Approved interaction principles:** Preserve the current list/group context and position while inspecting the task. Keep task actions inside the expanded state. If an item contains unusually extensive information or activity history, provide a secondary route from the expanded item to a dedicated full-detail page. Keep expanded content readable rather than turning the list into a dense form; preserve predictable vertical scrolling and use restrained motion.
- **Still OPEN:** Exact row/card anatomy, expansion height, animation, scroll positioning, action placement, and the contents/layout of the secondary full-detail page. The owner has since approved that only one task may remain expanded at a time.
- **Approval boundary:** UX/UI interaction approval only. No application code, assets, Figma work, tests, build, data, database, backend, API, migration, merge, release or deployment is authorized.
- **Starting state checked:** Branch `work/foundation-hardening`; prior head `d90fc56154277f2bcec2b83a0e7e24a91ce37260`. Before the Master Handoff update, the UX log blob SHA was `4f812534a5435b5bd4081be11ea4c5db9d9ac422`, UI specification blob SHA `25bc6b834e6c2def42b291c86e390c25d402493f`, and Master Handoff blob SHA `f8d00705bb45a6b82520271a47bb706bcdc0e01a`. PR #1 was last confirmed Open/Draft/unmerged at the preceding project checkpoint; its current PR metadata was not independently available through the connected GitHub actions during this update. For commit `f6879837b04d8f59b69bea662da33be842507c4c`, no pull_request workflow runs were returned and the combined status response contained no status entries; therefore CI is **not verified** (neither pass nor fail).
- **Work performed:** Documentation-only update to the UX decision log, approved UI design specification, and this Master Handoff.
- **Not done:** No application code, assets, Figma file, tests, build, data, database, backend, API, migration, merge, release or deployment.
- **Next step:** Continue remaining Follow-ups design details. Do not implement until the owner separately authorizes implementation.
- **Handoff verification:** Pending sequential post-write fetch and SHA/content verification of all three documents, followed by another workflow/PR-state check where supported.


#### Post-write verification — 2026-12-16

- Sequentially re-fetched all three documents from `work/foundation-hardening` after the documentation writes. Verified the UX log contains the approved inline expand/collapse rule (blob SHA `4f812534a5435b5bd4081be11ea4c5db9d9ac422`); the UI specification contains the matching interaction rule (blob SHA `25bc6b834e6c2def42b291c86e390c25d402493f`); and this Master Handoff contains the approval entry (pre-verification-update blob SHA `dbfa2910571c04c1bbdb7e6c2b893bb703f8ae4b`).
- Re-checked PR #1 through GitHub: state `open`, `draft=true`, not merged (the PR description explicitly confirms it remains unmerged). No PR state transition or merge was performed.
- Checked the resulting documentation commit `20e5e82ad30c7db452aaf16e1f757fa23d5211f4`: no pull_request workflow runs were returned and combined status had no status entries. CI therefore remains **unverified**, not passed or failed.
- Handoff documentation verification is complete for the above recorded content. No application implementation, tests, build, data/backend/API/database/migration changes, merge, release or deployment were performed.


### Person Profile — header composition (owner-approved 2026-12-16)

The owner approved a compact identity header with photo/default avatar, full name and genuine role chips in one row; primary phone below when available; secondary operations in a restrained three-dot overflow menu; and independent call/SMS/WhatsApp/Telegram icon shortcuts in a separate row, shown only when supported by valid contact details. Messenger ownership/verification must never be inferred from a phone number and remains governed by the existing explicit verification rules. Exact dimensions, typography, spacing, icon treatment, menu contents and visual states remain OPEN. This is design approval only, not implementation authorization.


### Person Profile — simultaneous role-accordion expansion (owner-approved 2026-12-16)

Applicable role accordions are independent and may remain expanded simultaneously; expanding one must not collapse another. All applicable role accordions still start collapsed on the profile's initial opening. Only genuine roles are rendered, and the ownership section appears only for an actual ownership relationship to a property registered in the system. Expanded content remains in the normal vertical page flow and readable. Exact row anatomy, spacing, animation, scroll positioning, expanded-state persistence after navigation/re-entry and detailed role content remain OPEN. UX approval only; no implementation authorization.

#### Decision record — 2026-12-16 — Person Profile role accordions

- **Owner decision:** Approved simultaneous expansion of independent role accordions.
- **Scope:** UX behavior only; no code/assets/Figma/tests/build/data/backend/API/database/migration/merge/release/deployment authorized.
- **Work performed:** Updated the UX decision log, approved UI design specification and Master Handoff only.
- **Verification:** Post-write fetch and content/SHA verification recorded below.
- **Open items:** Exact accordion anatomy, dimensions, typography, spacing, motion, scroll behavior and expanded-state persistence.
- **Next step:** Continue visual/interaction design of expanded role-section content; do not implement without separate owner authorization.


### Person Profile — customer-role information groups (owner-approved 2026-12-16)

The customer role section is conceptually grouped into five subject areas: (1) purchase or rental need, (2) desired property characteristics, (3) budget and financial conditions, (4) preferred areas and priorities, and (5) customer notes and constraints. The intent is to avoid one long undifferentiated form. Missing or unverified facts must remain explicitly unknown/unverified, never inferred. Exact fields, labels, internal ordering, visual anatomy, editing/validation behavior and data architecture remain OPEN. This is conceptual UX approval only and does not authorize implementation.

#### Decision record — 2026-12-16 — Customer-role information grouping

- **Owner decision:** Approved the five conceptual information groups listed above.
- **Scope:** Content organization only; no code/assets/Figma/tests/build/data/backend/API/database/migration/merge/release/deployment authorized.
- **Work performed:** Documentation-only update to the UX log, UI specification and Master Handoff.
- **Verification:** All three documents re-fetched after write; hashes and approval text checked.
- **Open items:** Exact fields, labels, ordering, visual anatomy, edit/validation behavior and handling of multiple/changed needs.
- **Next step:** Define the exact content and interaction behavior within each group; no implementation without separate owner authorization.


### Person Profile — customer need group (owner-approved 2026-12-16)

The first customer-role group, «نیاز خرید یا اجاره», has four approved core areas: (1) transaction type — purchase, rent/lease, or both; (2) need status — active or inactive/archived; (3) transaction purpose — residential use, investment, office use, commercial use, or other; and (4) timing — immediate, within one month, one to three months, more than three months, or unknown. Transaction type must remain distinct from property type/use (for example, purchase vs office). Unknown timing must remain explicit, never inferred. Exact controls, multi-value behavior, labels, validation, edit/history behavior, visual anatomy and edge cases remain OPEN. UX/content approval only; no implementation authorization.

#### Decision record — 2026-12-16 — Customer need group core fields

- **Owner decision:** Approved the four core information areas and their conceptual options.
- **Scope:** UX/content only; no code/assets/Figma/tests/build/data/backend/API/database/migration/merge/release/deployment authorized.
- **Work performed:** Documentation-only update to the UX decision log, UI specification and Master Handoff.
- **Verification:** Post-write re-fetch of all three documents and content/hash check.
- **Open items:** Exact controls, multi-value behavior, labels, validation, edit/history behavior, visual anatomy and edge cases.
- **Next step:** Define the next group or refine open details of this group; implementation requires separate authorization.


### Person Profile — property-type-specific customer requirement fields (owner-approved 2026-12-16)

Within «مشخصات ملک موردنظر», show only fields relevant to the selected property type. Irrelevant fields must not appear as blank or disabled controls; do not impose one universal field set across property types. Non-applicable characteristics cannot become requirements for that type. Example: room count is not mandatory by default for an office property and should be included only when relevant to the actual customer need. This approves conditional visibility/applicability only; exact per-type field sets, mandatory/preferred/optional rules, validation, range/multi-value behavior, matching weights and detailed UI remain OPEN. UX approval only; no implementation authorization.

#### Decision record — 2026-12-16 — Property-type-specific customer requirement fields

- **Owner decision:** Approved displaying only the customer requirement fields relevant to the selected property type.
- **Scope:** UX field visibility/applicability only; no code/assets/Figma/tests/build/data/backend/API/database/migration/merge/release/deployment authorized.
- **Work performed:** Documentation-only update to the UX log, UI specification and Master Handoff.
- **Verification:** All three documents re-fetched after write and checked for the approved rule.
- **Open items:** Exact fields per property type, mandatory/preferred/optional classification, validation, ranges/multiple values, matching weights and detailed UI.
- **Next step:** Define the field set for each property type and distinguish mandatory criteria from preferences; implementation requires separate authorization.


### Person Profile — optional staff entry for property requirements (owner-approved 2026-12-16)

The proposed customer property-requirement fields are entered by HOSSEINI staff based on customer-provided information. They are not mandatory form fields; missing/uncollected values are allowed and must not block saving or completion of the customer profile. The owner considers the current apartment-field proposal sufficient for now; do not elaborate that list further unless requested. This must not be confused with matching semantics: a criterion explicitly collected and designated mandatory remains mandatory under strict matching, while missing information remains unknown and is never interpreted as «doesn't matter», «not required» or a match. This clarification does not authorize implementation.

#### Decision record — 2026-12-16 — Optional staff-entered property requirement fields

- **Owner decision:** Confirmed the property requirement fields are staff-entered and not mandatory to complete; current apartment-field detail is sufficient for now.
- **Scope:** UX/data-entry clarification only; no code/assets/Figma/tests/build/data/backend/API/database/migration/merge/release/deployment authorized.
- **Work performed:** Documentation-only update to the UX log, UI specification and Master Handoff.
- **Verification:** Post-write fetch and content verification of all three documents.
- **Open items:** Broader property-type field catalogs and detailed controls remain undefined; do not expand until requested.
- **Next step:** Pause further elaboration of this group and continue only when the owner asks to resume or move to another topic.


### Person Profile — customer information scope frozen (owner-approved 2026-12-16)

The owner considers customer information sufficiently defined for the current scope and explicitly approved not returning to or expanding it during ongoing design. Treat this section as FROZEN; do not proactively reopen its groups, fields or details. Revisit only on explicit owner request, or if a concrete blocking inconsistency is discovered, and explain it before any change. This does not claim exhaustive specification of every possible field/edge case and does not authorize implementation. Preserve all existing decisions: fields are staff-entered and optional; missing information remains unknown; fields are property-type-specific; strict matching rules remain unchanged.

#### Decision record — 2026-12-16 — Customer information scope freeze

- **Owner decision:** Approved closing the customer-information design at its current scope and not revisiting it proactively.
- **Scope:** Design-scope freeze only; no implementation authorization.
- **Work performed:** Documentation-only update to the UX log, UI specification and Master Handoff.
- **Verification:** All three documents re-fetched after write and checked for the freeze decision.
- **Next step:** Move to the next unresolved design area; reopen customer information only under the conditions stated above.


### Follow-ups — single expanded task at a time (owner-approved 2026-12-16)

Within the Follow-ups list, at most one task row may be expanded at a time. Tapping a collapsed row expands its details inline. Tapping that same row again collapses it. Tapping a different row collapses the previously expanded task and expands the newly selected one. Preserve the current list context, group and scroll position; this interaction does not navigate to another page. Task actions remain available only inside the expanded state.

This resolves the previously open question about whether multiple task rows may remain expanded simultaneously. Exact row/card anatomy, expansion height, animation, scroll positioning, action placement and the secondary full-detail page remain OPEN.

#### Decision record — 2026-12-16 — Follow-ups single-expanded-task behavior

- **Owner decision:** Explicitly approved only one expanded task at a time, with tap-to-toggle behavior and automatic collapse of the previously expanded task when another is opened.
- **Scope:** UX interaction only. No application code, assets, Figma work, tests, build, data, database, backend, API, migration, merge, release or deployment authorized.
- **Pre-change checks:** Confirmed working branch work/foundation-hardening at 3b790b5e503ba37d04d5f871c7c7f1e61e15d8c6; PR #1 is Open/Draft/unmerged. CI run #49800738804 for that commit completed successfully.
- **Work performed:** Documentation-only update to the UX decision log, approved UI specification and Master Handoff; no application source changed.
- **Post-change verification:** Completed after the documentation commits. All three files were fetched again from the working branch; their expected decision text and new blob SHAs were checked. The verified blob SHAs are recorded in the 2026-12-16 handoff verification note below.
- **Open items:** Exact row/card anatomy, expansion height, animation, scroll positioning, action placement and secondary full-detail page.
- **Next step:** Continue design of the remaining open Follow-ups presentation details; implementation still requires separate explicit owner authorization.


#### Post-write verification note — 2026-12-16

The three updated documents were fetched again from work/foundation-hardening after the writes. Verified blob SHAs:
- PROJECT_MASTER_HANDOFF.md: ac0ba511a769d3cd9dfa403d11d5344410978199
- UX_DECISIONS_LOG_2026-12-15.md: 82df1dce6d82db98dd3813d9c75d067f561c9ac0
- APPROVED_UI_DESIGN_SPEC.md: 8795dcd147eabe94ca9bec3c605110a8ab72e405

The owner-approved single-expanded-task behavior is present in all three documents. PR #1 remains Open/Draft/unmerged. The last successful CI run checked was run #49800738804 for parent source commit 3b790b5e503ba37d04d5f871c7c7f1e61e15d8c6; no CI run was returned for the subsequent documentation-only head commit at the time of this check.


## 2026-12-16 — Follow-ups: collapsed task row shows linked person and property

**Owner decision: APPROVED.** In the collapsed state of an ordinary Follow-ups task row, show:
- The task title as the primary text.
- The task status and due date/time.
- The linked person, when a canonical person link exists.
- The linked property, when a canonical property link exists.

Show the person and property together in a separate, visually quiet line beneath the title, using restrained icons. Do not infer or fabricate either relationship; omit a missing link rather than showing a placeholder or guessed identity. Keep task actions hidden while collapsed; actions remain available only in the expanded state, consistent with the previously approved interaction. This decision adds content to the collapsed row only; it does not change task grouping, expansion behavior, canonical-link rules, or status semantics.

**Scope and authorization:** UX/design only. No application code, assets, Figma work, tests, build, data, database, backend, API, migration, merge, release or deployment authorized.

**Pre-change checks:** Working branch `work/foundation-hardening` at `5e299b78fc1767df8143397c3fdb6801bfa56b61`; PR #1 is Open/Draft/unmerged. Flutter CI push run #49801328915 for this exact commit completed successfully. The three source documents were fetched from the working branch before editing.

**Open items remain:** Exact row/card anatomy beyond the approved information hierarchy, dimensions, typography, spacing, colors, icon treatment, animation, scroll positioning, action placement, confirmation dialogs, edge cases, and secondary full-detail page content/layout.


#### Post-write verification note — 2026-12-16 — collapsed Follow-ups row

After recording the owner's collapsed-row decision, all three reference documents were fetched again from `work/foundation-hardening`. The approved decision text was confirmed in each file. Verified blob SHAs:
- PROJECT_MASTER_HANDOFF.md: `331cd0b52714af5c1c8bb40b00af0ae2de862b8d`
- UX_DECISIONS_LOG_2026-12-15.md: `b1949eea9a51a6e40ea6c60ecd9347b39f041ab3`
- APPROVED_UI_DESIGN_SPEC.md: `217862327b8bdd7b709229ef7ec08543c2ceb1dc`

At verification, branch head was `d1498173b0e09ae81b6fccf9990068b1d098e6e2`. PR #1 was Open/Draft/unmerged. No push-triggered CI run was returned for that latest documentation head at that time. The immediately preceding source commit `5e299b78fc1767df8143397c3fdb6801bfa56b61` did have successful Flutter CI push run #49801328915. This status supersedes the older note that no CI run had yet appeared for `5e299b7...`; it does not claim CI success for the new documentation commits.

No application code, assets, tests, build, data, backend, API, database, migration, merge, release or deployment was performed or authorized.


## 2026-12-16 — Follow-ups collapsed-row hierarchy and bounded design delegation

**Owner decision: APPROVED.** In the collapsed ordinary-task row, place status and due date/time together on one line above the task title. Put the status at the RTL leading/start side of that line and the due date/time at the opposite end. The title remains the primary text below. The previously approved separate quiet line for canonical person/property links remains below the title; task actions remain hidden until expansion.

**Bounded design delegation:** The owner authorized the assistant to resolve remaining minor visual/presentation details in the Follow-ups row design using design judgment, without asking for separate approval for every small detail. This delegation is limited to low-impact visual choices (for example spacing, alignment, subtle icon treatment, and restrained visual hierarchy) within the already approved behavior and product rules. It does not authorize changes to workflows, data meaning, matching, canonical relationships, permissions, security, destructive actions, or any material interaction/behavior; those still require owner approval. Decisions made under this delegation must be recorded in the project documents. No implementation is authorized.

**Pre-change verification:** branch `work/foundation-hardening` at `a108c4868eb896989d6315fe170eca7abaa42d49`; PR #1 Open/Draft/unmerged; Flutter CI push run #49802903405 completed successfully for that exact pre-change commit. All three reference documents were fetched before editing.

**Remaining open:** material behavior/interaction decisions and the previously listed full-detail page content/layout remain subject to owner review. No code, tests, build, data, backend, API, database, migration, merge, release or deployment performed.


#### Post-write verification note — 2026-12-16 — collapsed row hierarchy and bounded design delegation

All three reference documents were fetched again after the updates. The new owner-approved status/date placement and bounded minor-visual-design delegation were confirmed in all three files. Verified blob SHAs at this check:
- PROJECT_MASTER_HANDOFF.md: `6e83e2d24f2ef4bed0f33e39b65b09991c505f33`
- UX_DECISIONS_LOG_2026-12-15.md: `44b4fdd814709839d3b101178a3f30e4c8143060`
- APPROVED_UI_DESIGN_SPEC.md: `a8eee6aa71f6c46e919859cf5f86ee58d5e78ac1`

Branch head at verification: `9acea858fb0f134f953b4cfeda8afee1f55fccc4`. PR #1 remains Open/Draft/unmerged. The immediately preceding source commit `a108c4868eb896989d6315fe170eca7abaa42d49` had successful Flutter CI push run #49802903405. No CI result for the new documentation head is claimed here.

No application implementation, tests, build, data, backend, API, database, migration, merge, release or deployment was performed or authorized.


### Follow-ups — expanded ordinary-task detail presentation (design specification, 2026-12-16)

Under the owner's limited delegation for minor Follow-ups visual/presentation decisions, the expanded ordinary-task row is specified as an inline, readable detail panel within the existing list. It must preserve the surrounding group and scroll context and must not become a dense form.

**Expanded content order:**
1. Task title and recorded description (omit an absent description).
2. Existing canonical links to person, property and/or offer, clearly labelled and shown only when the corresponding authoritative relationship exists. Each opens its canonical record; never infer a relationship.
3. Current due information and a compact due-date-change history only when changes are recorded. Show previous/new values and change time only when available.
4. Recorded task notes in a separate section; show author/time metadata only when recorded.
5. Compact factual activity timeline, newest first. Keep event time distinct from due time. Opening the row or viewing/dismissing a notification is never completion.

Omit empty sections and missing data; do not show blank cards or guessed placeholders. This specification does not introduce note creation/editing.

**Actions:** Place actions after the information/history sections. «انجام‌شده» is primary, «تغییر موعد» secondary, and «لغو / رد» visually restrained and distinct from completion. Actions are visible only in expanded state and require explicit owner action. Confirmation behavior, scheduling-sheet mechanics and cancellation/rejection details remain OPEN.

**Secondary full detail:** For unusually extensive information/history, expose «مشاهده همه سوابق» as a secondary route to the dedicated full-detail page. Inline expansion remains the default. Keep content in normal vertical flow; no fixed/sticky action bar.

**Visual treatment:** readable spacing, quiet section labels, subtle separators and restrained icons, consistent with the approved light icy-blue/white Liquid Glass direction. Do not invent the still-unapproved dark palette. Preserve the approved single-expanded-task behavior and list context.

**Still OPEN:** exact typography/dimensions/spacing, animation/scroll positioning, threshold for full-detail routing, confirmation behavior, rescheduling interaction, cancellation/rejection details and full-detail page composition.

**Authorization boundary:** This is a UX presentation specification only, recorded under the owner's bounded delegation. No code, assets, Figma work, tests, build, data, backend, API, database, migration, merge, release or deployment is authorized. Material workflow/behavior changes still require explicit owner approval.

#### Decision record — 2026-12-16 — expanded Follow-ups task presentation

- **Owner response:** «اوکی انجام بدیم» accepted continuing the proposed expanded-task design work. The detailed low-impact visual choices below were resolved under the previously granted bounded delegation; this is not implementation approval.
- **Pre-change checks:** fetched the Master Handoff, UX decision log and approved UI specification from `work/foundation-hardening`; confirmed PR #1 Open/Draft/unmerged. The latest known source commit is `b20c53c41538692c0d80cb38b937577520ba6b66`; Flutter CI push run #49803607939 is now completed successfully for that commit.
- **Work performed:** documentation-only specification of expanded task content order, canonical-link display, due-date history, notes, activity timeline, action hierarchy and secondary full-detail route.
- **Not performed:** no application code, assets, Figma work, tests, build, data/backend/API/database/migration, merge, release or deployment.
- **Remaining open:** exact typography/dimensions/spacing, animation/scroll positioning, full-detail routing threshold, confirmation behavior, rescheduling interaction, cancellation/rejection details and full-detail page composition.
- **Next step:** continue with the secondary full-detail page design only after the inline expansion specification is reviewed; do not implement without separate explicit authorization.


## 2026-12-16 — Follow-ups dedicated full-detail page: initial design proposal (OPEN)

**Purpose and routing:** The dedicated full-detail page is a secondary route for unusually extensive task information/history. Inline expansion inside the Follow-ups list remains the default. The page must not replace or alter the approved inline expansion behavior.

**Proposed page hierarchy:**
1. A compact page header with a back control and the page title «جزئیات پیگیری».
2. Task identity block: current status, current due date/time, title and recorded description.
3. Canonical relationships: person, property and/or offer, clearly labelled and displayed only where the actual authoritative relationship exists. Each opens its canonical record. Missing relationships are omitted, never inferred.
4. Schedule section: current due date/time and recorded due-date changes, with previous/new values and change timestamps only when available.
5. Notes section: recorded task notes, with author/time only when stored. Do not add note creation/editing in this page specification.
6. Full activity history, newest first, using factual recorded events only. Clearly distinguish event timestamps from the task due date/time. Opening/viewing/dismissing is not completion.

**Navigation:** Returning from the full-detail page should restore the originating Follow-ups group and list position. The route is secondary and should be reachable from the expanded inline item; it must not become the default row-tap destination.

**Presentation:** Use a calm, vertically scrollable page with clear section hierarchy, readable spacing, subtle separators and restrained icons. Continue the approved light icy-blue/white and moderate Liquid Glass direction. Do not invent the unapproved dark palette. Omit empty sections and unavailable data rather than rendering blank cards or fabricated placeholders.

**OPEN — action availability:** It is not yet decided whether the dedicated page is inspection/history-only (with task actions remaining in the inline expanded item) or repeats the already-approved task actions at the bottom. Do not implement either interpretation until the owner decides. Any choice must preserve explicit owner action, keep «انجام‌شده» distinct from «لغو / رد», and must not introduce new task transitions.

**Other OPEN details:** exact page spacing/typography, whether the page header includes an overflow menu, the visual density/segmentation of long histories, and the threshold for offering the secondary route. Minor presentation details may be resolved under the owner's existing bounded delegation; material interaction/workflow changes still require explicit approval.

**Authorization boundary:** Design proposal only; not owner-approved as a final page specification. No implementation, assets, Figma work, tests, builds, data/backend/API/database/migration, merge, release or deployment is authorized.

### Decision/work record — 2026-12-16

- **Owner instruction:** Continue designing the dedicated full-detail Follow-ups page while preserving prior decisions; no coding or data changes.
- **Pre-change checks:** Re-fetched the Master Handoff, UX decision log and approved UI specification from work/foundation-hardening. Confirmed PR #1 remains Open/Draft/unmerged. Latest commit recorded in the Master Handoff at check: 7983ffbbec249b673e115099fd6a7975ef0daf73. No push-triggered or pull-request-triggered workflow run was returned for that exact commit.
- **Work performed:** Prepared and recorded an initial full-detail page hierarchy and navigation/presentation proposal. The question of whether task actions also appear on the dedicated page remains OPEN for owner decision.
- **Not performed:** No application code, data, database, backend, API, migration, assets, Figma work, tests, build, merge, release or deployment.
- **Next step:** Resolve whether the dedicated page is read-only or also exposes the existing task actions; then refine and finalize the page specification. Do not implement without separate explicit authorization.


### Follow-ups — dedicated full task detail page (design specification, 2026-12-16)

**Design scope:** The dedicated page is a secondary, read-oriented destination reached from «مشاهده همه سوابق» in the already-approved inline expanded task. Inline expansion remains the default. The page provides comfortable space for the complete recorded task context and history; it does not replace the Follow-ups list or introduce a new task workflow.

**Page composition (top to bottom):**
1. A compact app bar with a clear back control and the page title «جزئیات پیگیری». Avoid extra top-level action buttons or an overflow menu at this stage.
2. A task summary area containing the recorded status, current due date/time, task title and description when present. Keep status and due information visually distinct from the task title; do not confuse due time with event timestamps.
3. A «ارتباط‌های مرتبط» section for canonical person, property and/or offer references. Render only real, stored canonical relationships, clearly label each reference, and open the authoritative record when selected. Omit absent links; never infer relationships from task text or nearby context.
4. A «موعد و تغییرات» section showing the current due value and the complete recorded due-date-change history. For each change, show previous/new values and change time/actor only where those values are recorded.
5. A «یادداشت‌ها» section showing all recorded task notes, with author/time metadata only when available. This is display-only and does not add note creation or editing.
6. A «سوابق فعالیت» section showing the full available factual task activity history, newest first. Keep each event timestamp separate from the task due date/time; show actor/details only when recorded. Opening a task or viewing/dismissing a notification is not a completion event.

**Layout and visual treatment:** Use one normal vertical scroll flow, with a compact summary surface followed by clearly separated sections. Prefer quiet section headings, readable spacing, subtle dividers, restrained icons and minimal repetition rather than a stack of oversized cards. Follow the approved light icy-blue/white palette and moderate Liquid Glass treatment. Do not invent the unapproved dark palette. Keep RTL alignment and readable Persian text/numerals. Omit empty sections and unavailable values; do not show blank cards, guessed placeholders or synthetic history.

**Navigation and action boundary:** This page is secondary and read-oriented. Provide a clear back route to the originating Follow-ups list and preserve the originating task/list context where the app navigation supports it. Do not add a new fixed/sticky action bar or duplicate task-action set here; the already-approved task actions remain in the inline expanded task area. No new edit, note-entry, filtering, bulk-action, attachment or status-transition behavior is introduced by this page design.

**Still OPEN:** exact typography, dimensions, section spacing, responsive details, treatment for very large histories, and any additional controls or behaviors not specified above. Any material workflow or action change requires explicit owner approval.

**Authorization boundary:** UX/page-design specification only. No application code, assets, Figma work, tests, build, data, backend, API, database, migration, merge, release or deployment is authorized.

#### Decision record — 2026-12-16 — dedicated full task detail page

- **Owner instruction:** Continue designing the dedicated full-detail page while preserving all prior decisions; no coding or data changes.
- **Pre-change checks:** Fetched the Master Handoff, UX decision log and approved UI specification from `work/foundation-hardening`. Confirmed PR #1 remains Open/Draft/unmerged. Latest branch commit observed before documentation update: `7983ffbbec249b673e115099fd6a7975ef0daf73`. No push- or pull_request-triggered CI run was returned for that commit at the time of this check.
- **Work performed:** Documentation-only definition of the full-detail page hierarchy, canonical relationship presentation, due-change history, notes, full activity timeline, visual direction, navigation and action boundaries.
- **Not performed:** No application code, assets, Figma work, tests, build, data/backend/API/database/migration, merge, release or deployment.
- **Next step:** Continue with any remaining Follow-ups details only when useful; do not implement without separate explicit authorization.


### Follow-ups — dedicated full-detail task page (design specification, 2026-12-16)

**Purpose and entry:** A secondary, read-oriented destination for unusually extensive task information/history, reached from the existing expanded inline task through «مشاهده همه سوابق». It is not the default task-opening path and is not a second task record. Back navigation returns to the originating Follow-ups list, preserving the same task's expanded state, group and scroll context.

**Page composition (RTL):**
1. Compact top bar with a clear back control and page title «جزئیات کامل پیگیری».
2. Task identity header: task title, recorded description if present, current status and current due date/time. Status and due date remain distinct facts; do not conflate due time with event time.
3. Canonical relationship section: person, property and/or offer references only where the authoritative relationship exists. Each opens the canonical record. Missing relationships are omitted, never inferred.
4. Due-date history: current due value plus recorded prior changes in chronological sequence, showing previous/new values and change time only where stored. Omit the section when no history exists.
5. Notes: recorded notes, with author/time metadata only when available. This page specification adds no note creation or editing.
6. Complete task activity timeline: factual recorded events, newest first, with event timestamp and actor only when recorded. Keep event time visually distinct from due date/time. Do not synthesize events from page views, notification views/dismissals, or assumptions.

**Visual hierarchy:** Use a calm, readable single-column page with generous section spacing, quiet labels, subtle separators and restrained icons. Use the approved light icy-blue/white and moderate Liquid Glass direction; do not invent the unapproved dark palette. Long history remains in normal vertical scrolling; no sticky/fixed action bar. Omit empty sections, blank cards and placeholder values.

**Navigation/action boundary:** The page is a secondary detail/history view. Preserve existing task action semantics and do not add new state-changing controls, note editing, rescheduling, cancellation or completion behavior here without separate owner approval. Existing actions remain as previously specified in the expanded inline task. No duplicate task/event/note is created by navigation.

**Still OPEN:** Whether the full-detail page should expose task actions, exact overflow-menu contents, history filtering/pagination, attachment/media handling, and any editing workflow. These are not implied by this presentation specification.

**Authorization boundary:** UX/design specification only. No application code, assets, Figma work, tests, build, data, backend, API, database, migration, merge, release or deployment authorized.

#### Decision record — 2026-12-16 — full-detail task page design

- **Owner instruction:** Continue design of the dedicated full-detail Follow-ups page while preserving all previously approved decisions and making no code or data changes.
- **Pre-change checks:** Confirmed working branch `work/foundation-hardening`; latest repository commit returned by GitHub was `7983ffbbec249b673e115099fd6a7975ef0daf73`. PR #1 remains Open/Draft/unmerged. The Master Handoff, UX decision log and approved UI specification were fetched from the working branch before this documentation update.
- **Work performed:** Documentation-only specification of secondary full-detail page purpose, RTL composition, canonical references, due-date history, notes, activity timeline, navigation preservation and action boundary.
- **Not performed:** No code, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment.
- **Open items:** Full-page action availability, overflow-menu contents, history filtering/pagination, attachment/media handling and editing workflow remain unresolved and require explicit owner approval if they change behavior.
- **CI:** No workflow run was returned for latest commit `7983ffb...` during this check; no new CI success is claimed.
- **Next step:** Review the full-detail page design and continue only with non-behavioral visual refinement; do not implement without separate explicit authorization.


#### Post-write verification note — 2026-12-16 — full-detail task page

After the three-document update, all three reference files were fetched again from `work/foundation-hardening`; the new full-detail page specification was confirmed present. Verified blob SHAs:
- PROJECT_MASTER_HANDOFF.md: `7bc06a0f3a1e98c26bd02e03da9b9f65e5d809c0`
- UX_DECISIONS_LOG_2026-12-15.md: `5da8f99f598a1cce0b5819321c95d7ecea2a1901`
- APPROVED_UI_DESIGN_SPEC.md: `2c9e0cb1402ddd44d2d9e6f62a0abbc1ce600952`

The documentation commit for the UI specification is `fd17623aba4981724f91cdf0819b472fd90e6257`. At the time of this verification, Flutter CI push run #49816758999 and pull_request run #49816767929 were both queued; neither is claimed successful. PR #1 remains Open/Draft/unmerged. No implementation or data changes were made.


### Final visual specification — dedicated full-detail Follow-ups page (2026-12-16)

**Design status:** Visual/page-composition specification completed under the owner's instruction to finish this page using design judgment. This closes the visual-design task for the dedicated full-detail page. It does not authorize implementation or change any workflow/data semantics.

**Final mobile-first page anatomy (RTL):**
1. **Top app bar:** compact back affordance on the RTL-leading side, centered/clear title «جزئیات کامل پیگیری», and no overflow menu in this version. Back returns to the originating Follow-ups list with the same task expanded and its group/scroll position preserved.
2. **Task summary surface:** one restrained, lightly elevated surface containing a small status label/chip, a prominent task title, optional recorded description, and a distinct due-date/time row. Keep status and due date visually separate; never imply that a task is completed merely because it was opened or its due time passed. Do not place task action buttons here.
3. **Related records:** a compact section with separate tappable rows for person, property and offer, each using its own subtle icon, explicit relationship label and canonical title. Render only existing authoritative links; omit absent relationships. Rows navigate to their canonical record.
4. **Due-date history:** a quiet chronological change log, oldest to newest, with previous → new due value and recorded change timestamp. Emphasize the current due value as current, but do not merge change timestamps with due timestamps. Omit the entire section when no recorded due-date changes exist.
5. **Notes:** separate readable note surfaces, newest first. Each note has body text and a subdued metadata line for author/time only if those values are stored. Preserve original text; no editing, adding, pinning or deleting controls in this page design.
6. **Activity history:** the final and most comprehensive section, newest first, grouped under quiet date dividers. Each event uses a small timeline marker, concise event title, optional factual detail, and actor/time metadata only when recorded. Distinguish event time from the task due date. Do not synthesize page-view, notification-view or inferred events.

**Visual system:**
- Mobile-first, single-column RTL. Use full available width with consistent horizontal page gutters; keep text line length comfortable and avoid dense tables.
- Use a restrained hierarchy: task title strongest; section titles medium; metadata and relationship labels quiet. Use the approved readable Persian typography and consistent Persian numerals/date formatting where the app's established locale conventions require them.
- Follow the approved light icy-blue/white palette and moderate Liquid Glass treatment. Glass/blur is a subtle surface treatment, not a background behind every row. Do not invent dark-mode tokens; dark theme remains a separate unresolved design task.
- Use rounded surfaces consistently, but reserve elevation for the task summary and note/event grouping where it improves separation. Prefer hairline dividers and whitespace over nested cards.
- Use semantic, restrained status colors only for actual status values. Due-date history and activity markers remain neutral; do not turn ordinary history into warning colors.
- Use stable iconography and visible touch targets for back and canonical links. Avoid decorative animation; any expansion/navigation motion must remain subtle and must not change task state.
- On wider screens, retain the same reading order and single-column content with a comfortable maximum width; do not stretch paragraphs edge-to-edge.

**Display rules and states:**
- Missing description, actor, timestamp, relationship or history is omitted rather than replaced with guesses, fabricated defaults or empty cards.
- Empty due-date history is omitted. Empty notes/activity sections are omitted; if all optional sections are absent, the task summary and any valid relationship rows remain sufficient.
- Long notes and activity use normal vertical scrolling. No sticky action footer, filter controls, pagination controls or new toolbar actions are introduced.
- Loading may use quiet skeleton placeholders matching the final section geometry; loading placeholders are not records. A page-level load failure must not display partial fabricated history or silently alter the task; the page should communicate that details could not be loaded and preserve a safe route back. Recovery/retry interaction is not specified here.
- Ensure text remains readable at larger system font sizes, labels are not communicated by color alone, and tappable canonical rows have clear affordance.

**Scope closure:** This completes the visual design for the dedicated full-detail page. Still excluded and not decided: task state-changing actions on this page, note editing/creation/deletion, rescheduling, cancellation/rejection/completion, overflow menu, attachments/media, filtering/search/pagination, and any change to event taxonomy or canonical relationships. Those require separate explicit owner approval if pursued.

**Authorization boundary:** UX/UI design specification only. No app code, Figma assets, tests, build, data, backend, API, database, migrations, merge, release or deployment authorized.

#### Decision record — 2026-12-16 — full-detail page visual design completed

- **Owner instruction:** Complete the full-detail Follow-ups page using design judgment while preserving previous decisions and making no code/data changes.
- **Design choices finalized:** top bar without overflow menu; task summary surface; canonical relationship rows; chronological due-date history; separate newest-first notes; newest-first date-grouped activity timeline; restrained mobile-first RTL visual hierarchy; omission of empty/unknown values; loading/error presentation; accessibility and wider-screen behavior.
- **Behavior preserved:** secondary route only; same authoritative task record; return to originating list with expanded task/group/scroll context preserved; no duplicate tasks/notes/events; no new state-changing controls.
- **Not performed:** No code, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment.
- **Next step:** The visual design of this page is complete. Any implementation requires separate explicit authorization; behavior excluded above remains unresolved.


#### Post-write verification — final full-detail page design (2026-12-16)

All three reference documents were fetched again from `work/foundation-hardening`; the completed page design is present in the Master Handoff and approved UI spec, and the final design decisions/exclusions are present in the UX log. Verified blob SHAs:
- PROJECT_MASTER_HANDOFF.md: `664a763d1dd7ab7d82410dcb2d91ce1ef9c01a41`
- UX_DECISIONS_LOG_2026-12-15.md: `56b15e51ad5519f98a529a787a8030b4c90bace8`
- APPROVED_UI_DESIGN_SPEC.md: `4ec9fbf1384b88cf3ee9de06c51922eca636cbe1`

Design documentation commit: `e95367dc2aa4c7d3d23bd00c300a7cf8916c7714`. At verification time, Flutter CI push run #49821804288 and pull_request run #49821816169 were both in progress; no success is claimed. PR #1 remains Open/Draft/unmerged. No implementation or data changes were made.


### Person Profile — completed visual and role-content specification (2026-12-16)

**Status: DESIGN COMPLETE for the current approved product scope.** This specification completes the Person Profile composition and non-customer role sections. The customer-role information remains FROZEN exactly as previously approved; it is referenced but not expanded or redefined here.

#### 1. Page composition and reading order

Preserve the already-approved page order without adding tabs or duplicate destinations:
1. Identity/contact header.
2. Appointments and upcoming actions, only when real authoritative items exist.
3. Role-specific information, with one independent accordion for each genuine role.
4. Communication and follow-up history, including contact-number history.
5. Internal notes.
6. Profile activity/audit history.

Use one continuous, normal vertical scroll. No sticky action footer, no tabbed role pages, and no separate identity profile per role. Canonical links open the authoritative person/property/offer/task record. Returning from a linked record should preserve the profile context where supported by navigation.

#### 2. Identity header and contact controls

- Retain the approved single identity row: photo or neutral default avatar, full name, and only genuine recorded role chips.
- Primary phone appears immediately below the identity row when present. Do not show an invented placeholder number.
- Keep the approved separate icon row for call, SMS, WhatsApp and Telegram. Render each action only when its required valid contact detail exists. A phone number alone never establishes messenger ownership or verification.
- Keep secondary operations in a restrained three-dot menu. Its visual placement is specified, but do not add destructive or new account/identity actions by implication. Menu action inventory remains limited to separately authorized existing capabilities.
- Messenger verification is shown against the exact contact detail and person association. Distinguish not verified, owner-confirmed, and unknown/unverifiable; never use a generic verified badge for a person as a whole. A changed number does not inherit old messenger verification. Opening/handoff is not proof of sending, delivery, reading, or identity.

#### 3. Appointments and upcoming actions

- This section is a compact, time-oriented preview of actual upcoming appointments/actions linked to this person.
- Show only items with an authoritative task/appointment record. Each row may show title/type, due/appointment date and time, actual status, and canonical linked property/offer when present.
- Tapping opens the same authoritative item; it must not create another task or appointment. Do not duplicate the Follow-ups record as a second profile event.
- Sort by nearest upcoming time. Overdue items may be surfaced only if they are still open and have a real due time; do not infer overdue from missing dates. If there are no upcoming/overdue items, omit the section rather than showing an empty card or fabricated reminder.
- This is a preview, not a separate task-management surface. Status changes and scheduling remain governed by the Follow-ups workflow.

#### 4. Role-specific information

Each genuine role has its own independent accordion. All applicable role accordions start collapsed on first profile opening; multiple accordions may remain open simultaneously. Omit a role section entirely when the person does not hold that role. Do not infer roles from phone calls, inquiries, messages, property mentions or unverified statements.

**Customer role — FROZEN:** Keep the existing five approved groups and their current scope unchanged: purchase/rental need; desired property characteristics; budget/financial conditions; preferred areas/priorities; customer notes/constraints. Do not add fields, expand apartment requirements, or revisit this scope during this design pass. Preserve optional staff-entered data, explicit unknowns, property-type relevance and strict matching semantics.

**Owner role — ownership records:**
- Show only properties with an actual registered ownership relationship to this person.
- Present each property as a compact canonical property row with cover thumbnail when available, property title/location, and recorded ownership share when supplied.
- Support multiple owners per property and multiple owned properties per person. Shares are optional and must never be inferred or auto-corrected. A total below 100% is visibly incomplete; a total above 100% is invalid and must not be presented as a valid ownership distribution.
- Show the primary property-contact designation only when explicitly recorded; this designation does not erase or supersede other owners.
- Keep participation/development intent separate from ownership. Display it only when the owner has explicitly stated and the system has recorded that intent; property type (including old/land properties) does not imply participation intent.
- Tapping a property opens its canonical property file. Do not duplicate property details or negotiations in the person profile.
- If no actual registered ownership relationship exists, omit the owner accordion entirely, even if the person is a customer, representative, contact, inquiry source or claimant.

**Guard/caretaker role:**
- Show only recorded property assignments/associations, each linking to the canonical property file.
- For each association, display the recorded role label (guard/caretaker), current/previous assignment state only when stored, and relevant phone/contact details only when present.
- Do not infer employment, authority, ownership, residence or current assignment from a phone number or a mention in a property note.
- Preserve contact-number history under the shared contact-history rules; do not create a separate duplicate phone record for the guard role.
- If the role is genuine but no property assignment is recorded, show the role accordion with a concise «ملک مرتبط ثبت نشده» state; do not invent a property.

**Other-person role:**
- Keep «سایر اشخاص» as the approved general catch-all; do not add nested role taxonomy or force a person into a predefined category.
- Show only explicitly recorded relationship labels and canonical links to relevant properties/projects/people when such relationships exist.
- Any builder/developer, representative, colleague, service provider or other relationship is shown only when explicitly recorded; do not create a new role or infer it from context. Avoid copying property/project details into this accordion.
- If the person is in the catch-all role but has no additional structured relationship details, show a concise recorded relationship/description if present; otherwise keep the accordion minimal rather than fabricating fields.

#### 5. Communication and follow-ups

- Keep a person-level communication history distinct from property/offer negotiation history and from the task's own activity history.
- Show only communications/interactions that were actually recorded. Each entry may show channel/type, inbound/outbound direction when known, concise recorded summary, date/time and responsible staff member only when stored.
- A call shortcut, messenger handoff, attempted launch, notification or page view is not proof that a conversation/message occurred. Never label an item sent/delivered/read unless the system has reliable evidence for that exact state.
- Keep phone numbers in a dedicated «شماره‌های تماس» subsection: current numbers first, primary designation explicit, then previous numbers in a visually quieter collapsed history. Preserve number, status, and effective/change dates when stored. Replacing a number appends history; it must not silently erase the old number or transfer messenger verification.
- Communication history is newest first. Link to a related property/offer only when the authoritative relation is recorded; do not copy the full negotiation thread here.
- If no recorded communication exists, use a small quiet empty line, not a large empty card. Do not add a new send-message or call-logging workflow as part of this visual specification.

#### 6. Internal notes

- Keep internal notes separate from customer-facing messages and communication events.
- Show notes newest first, with readable body text and subdued author/time metadata only when stored.
- Notes remain factual and internal; never treat a note as verified property/customer data or as a canonical relationship by itself.
- Do not duplicate the same note in activity history. The activity log may record that a note was added/changed only if that audit event is actually stored.
- If there are no notes, use a compact non-blocking empty line. Creation/edit/deletion permissions and detailed note editor behavior are not expanded by this design pass.

#### 7. Profile activity and audit history

- This is a factual audit view of changes/actions on the canonical person record, not a duplicate communication timeline.
- Show recorded events newest first. Each item includes a concise event label, changed field/context where safely available, event time and actor only when stored.
- Keep communication events in the communication section; task lifecycle belongs to the authoritative Follow-ups item; property/offer negotiations belong to the property/offer history. Use canonical references where appropriate instead of duplicating full histories.
- Passive profile viewing must not reorder the People directory and must not create a meaningful activity event unless an explicit audit policy later says otherwise.
- Never fabricate actor, time, previous value, outcome or event. If no audit entries exist, show a compact empty state.

#### 8. Visual language, layout and interaction

- Mobile-first, Persian RTL, one-column reading flow with consistent horizontal gutters and comfortable line lengths.
- Use the approved light icy-blue/white palette and restrained Liquid Glass treatment. Avoid stacking translucent cards inside other translucent cards; use whitespace and subtle separators to establish hierarchy.
- Keep the identity header visually clear but compact. Role chips are quiet and factual; do not make every role a colorful badge. Use consistent icon weight and modest touch targets for shortcuts/canonical links.
- Role accordions use a clear title, genuine role label and subtle expand/collapse affordance. Multiple can stay open; no forced collapse of sibling sections. Animate only a short, subtle height/opacity transition and preserve normal vertical scroll.
- Use consistent typography: name and key property/person titles strongest; section titles medium; labels and timestamps subdued. Maintain readability with larger system text sizes; do not rely on color alone.
- No fixed bottom action bar. Keep all sections in the approved order. On wider screens, retain the same order and single-column reading rhythm within a comfortable max-width.

#### 9. Empty, loading and error states

- Omit inapplicable role accordions, absent shortcuts, unknown contact fields, and empty property relationships; never use placeholders that imply missing facts.
- For an applicable role with no expected relationship record (such as a guard with no linked property), show a short factual empty line only when it helps explain the role; do not create a blank card.
- Loading may use quiet skeletons matching the final geometry; skeletons must not resemble real records.
- A page-level load failure must not display partial fabricated data or allow edits against stale values. Show a clear non-destructive failure message and preserve a safe route back. Retry mechanics are not specified here.
- Preserve the user's scroll position when returning from a canonical linked record where navigation supports it.

#### 10. Scope closure and exclusions

This completes the current Person Profile UX/UI design specification, except the customer information section which remains frozen at its previously approved scope. It does not authorize implementation. No new role taxonomy, identity merge, automatic ownership inference, participation inference, messenger verification automation, communication sending, task workflow, note editing permissions, audit schema, database/API/backend change, or security behavior is introduced. Any material change to those domains requires separate explicit owner approval.

**Authorization boundary:** UX/UI design and documentation only. No code, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment authorized.


#### Post-write verification — Person Profile design completion (2026-12-16)

All three reference documents were fetched again from `work/foundation-hardening`; the Person Profile completion specification and frozen customer-scope boundary were confirmed present. Verified blob SHAs:
- PROJECT_MASTER_HANDOFF.md: `36146ad295a4ac152308169451dbb854b973e5cb`
- UX_DECISIONS_LOG_2026-12-15.md: `a59dc1c77dc7cf5bfb944ea11c2b5d426b2a2199`
- APPROVED_UI_DESIGN_SPEC.md: `0a4746cf98646f9e5e79ccb0f9a25592e7f842ae`

Design specification commit: `91fcc03875bde7b96bd2d39b0762b09ffaaf5949`. Flutter CI push run #49822866202 and pull_request run #49822872733 were both in progress at verification; no CI success is claimed. PR #1 remains Open/Draft/unmerged. No implementation or data changes were made.


### Read-only implementation gap audit — 2026-12-16

**Status: COMPLETE.** The current `work/foundation-hardening` source was inspected read-only against the stabilized approved UX/UI specifications. Detailed findings and evidence are recorded in [READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md](READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md).

**Audit baseline:** source head `a5614115b0ca2313a828e6aca266762168869ac1`; `main` head `7983ffbbec249b673e115099fd6a7975ef0daf73`. GitHub compare reports 396 commits ahead / 0 behind. PR #1 remains Open/Draft/unmerged. The PR body still says 189 commits ahead and is stale. Working branch protection is disabled and required status checks are not enforced.

**Principal findings:**
- Current app is an early Flutter prototype; no FastAPI backend, production authentication/authorization, encrypted local business-data/media store, server audit, controlled sync/conflict resolution or secure customer share links are present. Real-data prohibition remains in force.
- Person Profile is a basic placeholder; approved role accordions, canonical ownership/guard/other-role sections, contact/phone history, communications, internal notes and person audit are not implemented. The approved four-filter People directory is not implemented and its PeopleScreen is not wired into AppShell.
- Customer workflow is partial; the frozen customer need scope is not fully represented in the current data model/UI.
- Follow-ups is a static date/type/empty-state screen; authoritative tasks, incoming triage, daily work groups, inline expansion, full-detail task page and functional calendar are absent. Quick-create follow-up/visit/note actions are not operational.
- Property detail has a partial hero, media grid, offers, ownership-share validation and validity controls, but approved gallery gestures and expandable detail sections are missing; media and history are temporary.
- Dashboard data surfaces and HOSSEINI AI remain mostly presentation/mock states.

**Positive verification:** two Flutter CI jobs for audited source head `a561411...` completed successfully (push run #49822955350 and pull_request run #49822942910), including lockfile verification, generated Android/iOS scaffolding, static analysis and regression tests. This is not a device test or APK/IPA build. CI uses read-only contents permission, pinned actions and checkout without persisted credentials; APK workflow is manual-only with `build_approved=true`.

**Work performed:** read-only inspection of branch tree, source, tests, workflows, PR and approved design docs. Added the audit report and this append-only handoff record only. No application source, tests, workflow, backend, database, migration, production data or secret was modified. No local test run, APK/IPA build, device test, merge, release or deployment was performed.

**Recommended next activity:** review the audit priorities and approve a staged remediation plan. Do not start implementation or change repository settings, trigger a build, merge PR #1, or connect real data without the relevant explicit owner approval.


#### Post-write verification — read-only audit report (2026-12-16)

- Audit report fetched again from the working branch and verified: `docs/READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md`, blob SHA `be9bdb794a08130a82b796e14e3b7412cdd58fcb`.
- Master Handoff audit section and report link fetched and verified; pre-verification-note blob SHA `54346ea942758bf235036d978ebdb9f7db4af389`.
- Audit report commit: `8fc33820e29f86073dac0eb6ef575b9d336cf7c3`; handoff audit record commit: `8cdfc4d7ba2d082c4889cccc4b09e59f06fa86b5`.
- After these documentation-only commits, GitHub compare reports `work/foundation-hardening` 398 commits ahead / 0 behind `main`. PR #1 remains Open/Draft/unmerged.
- Flutter CI push run #49824458992 and pull_request run #49824473084 were pending/queued at this verification; no CI result is claimed for the documentation commits. The two successful CI runs cited in the audit belong to the audited source head `a561411...`.
- No application source, tests, workflow, backend, database, migration, production data or secrets were changed.


### Owner-authorized first-version remediation — People and Follow-ups (2026-12-16)

**Authorization:** The owner explicitly asked that the People directory / Person Profile and Follow-ups be completed to a practical first-version level, with implementation and regression fixes continuing until the work reached an acceptable baseline. The owner explicitly deferred the broader security work to a later stage. This authorization covers these two product areas only; it does not authorize security work, real-data onboarding, backend/data migrations, APK/IPA release, merge or deployment.

**Implementation source head:** `aee728321493c447a5200aaa41f6e688390b50f4`.

**People directory / Person Profile delivered in the prototype:**
- Unified directory in active AppShell with the four approved role filters (Customers default, Owners, Guards/Caretakers, Other People), search by name/phone/areas/explicit relationship label, and latest-activity ordering.
- Canonical Person Profile with identity/roles, optional primary phone and validated call/SMS handoff, open task preview, frozen customer role section, registered ownership links, explicit guard assignments and their dates/history, explicit Other People relationship label, communication history, phone-number history, append-only internal notes, and person activity history.
- Person phone is optional; supplied values are validated before call/SMS handoff. No person merge from shared phone numbers.
- Owner section is omitted without a registered ownership relation. Property-level participation intent is not falsely attributed to every owner.
- Guard assignment closure is confirmed and retained as historical assignment.
- No WhatsApp/Telegram shortcut is shown without a verified per-number messenger association. No verification, delivery or read state is inferred.
- Existing legacy person-note text is read-only during edits; new initial/profile notes append to note history.

**Follow-ups delivered in the prototype:**
- In-memory task and incoming-work records with canonical person/property/offer link validation. An offer requires its owning property and cannot be linked to another property.
- Incoming review is placed before ordinary task groups. Collapsed cards show the approved summary; expanded cards separate original request, evidence/known/unknown relationships, owner actions and factual review history.
- Deferred, dismissed and converted incoming items remain inspectable in resolved history. A viewing request is not a confirmed visit until the owner explicitly converts it to a scheduled visit task.
- Ordinary work is grouped overdue/today/upcoming; completed and rejected/cancelled remain distinct. Only one task detail is expanded at a time; opening another switches the expanded item.
- Task detail includes canonical links, due-date history newest-first, append-only notes, activity history and secondary full-detail page. Closed tasks are read-only; state-changing controls remain in the inline expanded row.
- Calendar agenda uses the same task records; Friday selection warns without blocking. Official Iranian holiday integration is still open.
- Incoming review decisions and task notes retain factual timestamps in the prototype.

**Verification:** CI push run [#49839753791](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49839753791) for the implementation source head completed successfully: lockfile verification, generated Android/iOS CI scaffolding, static analysis and **60 passing regression tests**. This was not an APK/IPA build or device test.

**Detailed implementation delta and remaining gaps:** [READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md](READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md), section 8, addendum “owner-authorized first-version implementation work”.

**Remaining prototype limitations:**
- All person/property/customer/task/incoming/notes/history data is still in memory and is lost when the process ends. No real records may be entered.
- No production backend/API, encrypted local data/media storage, authentication, server authorization, immutable server audit, controlled sync/conflict resolution, secure customer link, push reminders or customer-portal intake is implemented.
- No official holiday data; no dedicated Jalali date-picker component yet; offer links open the owning property record rather than a dedicated offer-detail route.
- Property detail gallery/accordion gaps, broader frozen customer-workflow implementation gaps, dashboard data integration and assistant execution remain outside this pass.
- No security work was performed, by explicit owner deferral. The real-data prohibition remains in force.

**Repository/PR state:** PR #1 remains Open / Draft / Unmerged. Latest PR metadata at verification: 491 commits, 43 changed files, +11,259 / -560; do not merge without explicit owner approval. No APK/IPA build, device test, release, merge or deployment was performed.

**Next planning gate:** before adding unrelated capabilities, agree on the next bounded implementation scope and order. The prior owner statement that extending the existing foundation can be timely is accepted only with this sequencing discipline. Security remains a separate future workstream; real business data remains prohibited until its blockers are resolved and verified.


#### Post-write verification — People / Follow-ups implementation record (2026-12-16)

- Implementation source head fetched and verified: `aee728321493c447a5200aaa41f6e688390b50f4`.
- Read-only gap audit with implementation addendum fetched and verified: `docs/READ_ONLY_IMPLEMENTATION_GAP_AUDIT_2026-12-16.md`, blob SHA `c913d30e987a83a40f11bbe8af7dc334aed54c22`.
- Master Handoff implementation section fetched and verified before this verification note: blob SHA `2d74e6fc8a97383db697dd492379cf3faca571ba`.
- UX Decisions Log and Approved UI Design Spec were fetched again; both remain unchanged and verified at blob SHAs `a59dc1c77dc7cf5bfb944ea11c2b5d426b2a2199` and `0a4746cf98646f9e5e79ccb0f9a25592e7f842ae`.
- Source CI push run [#49839753791](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49839753791) completed successfully with 60 passing regression tests, static analysis, dependency lockfile verification and generated Android/iOS CI scaffolding.
- Documentation commits: audit addendum `7018eb5d9093720f6d7ab0f971fb9ea2517fd533`; implementation handoff `43b87aa4ad509ee9784298843918872bd6a654e6`.
- CI for the documentation commits was not yet complete at this check: audit push run #49840562272 was in progress and handoff push run #49840670959 was pending. No success is claimed for those documentation runs.
- PR #1 remains Open / Draft / Unmerged. Latest PR metadata: 493 commits, 43 changed files, +11,348 / -560. No merge, build, release or deployment was performed.
- No security work, production data changes, backend/API/database/migration changes or secrets were touched. Real-data prohibition remains in force.


## 2026-12-16 — Owner-authorized Property Experience implementation increment

**Owner authorization:** The owner explicitly authorized completion of the property file and property-management experience, including the necessary implementation and tests. Security remains explicitly deferred to a separate phase at the owner's instruction.

**Implemented source head:** `1ffec4fa2c65e4c8542d09736c5de333149f6b6a` on `work/foundation-hardening`.

### Delivered
- Property directory: status filter, owner-aware and broader fact/offer search, cover thumbnails in list mode, newest/latest-updated/price/area sorting, and category counts respecting status.
- Property detail: preserved approved photographic hero; property status shown on hero; horizontal hero photo paging; full-screen gallery with paging, count, close, pinch zoom and downward dismissal.
- Media: collapsed-by-default gallery section; thumbnail opens selected image; add photos, set/remove cover.
- Detail sections: media, validity/review, ownership, offers, type-specific specifications, notes and property history use progressive disclosure and start collapsed.
- Offers: sale/rent remain separate from the physical property; each offer has append-only prototype history for creation and edits; property history also records offer changes.
- Recency: explicit in-memory property creation/update timestamps; factual property activity updates latest-updated time.
- Relationships: compact property-level customers/requests section reads only exact linked incoming items and tasks; canonical person and offer context shown when available; tasks open the exact full Follow-up record; converted incoming items are not duplicated beside their resulting task.
- Search includes recorded owner name/phone and supported type-specific facts. No identity or ownership is inferred.

### Verification
- Flutter CI run [#49846712158](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49846712158) completed successfully.
- Flutter 3.50.2 lockfile verification, Android/iOS CI scaffolding generation and static analysis passed.
- Regression suite: **62 tests passed**.
- Regression coverage added for explicit property timestamps and independent append-only offer history. UI regression now opens collapsed property sections before interacting with their controls.

### Known limits / not delivered
- All app records and histories remain in-memory-only; local media paths are not durable storage.
- No server upload, encryption, backend, API, database, migration, authentication, authorization, sync or security hardening was performed.
- Customer portal intake and live matching are not connected; incoming work is manually recorded in this prototype.
- No dedicated offer-detail route, video support, map, LiDAR, floor-plan editor, 3D/virtual tour or external area-data integration.
- No APK/IPA build, physical-device validation, release or deployment.

### Version 1.3 execution-plan note preserved
The prior Library document `HOSSEINI_EXECUTION_PLAN_v1.3` (retrieved as the third project note) has been preserved verbatim in `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md`. Its backend, migration, authentication, authorization, audit, idempotency, sync and security gates remain authoritative for that future phase. This property UI increment does not pass, waive or start any of those gates. The owner will explicitly signal when security work is to begin.

### Repository state
- PR #1 remains Open / Draft / Unmerged.
- No merge to `main`, production data entry, build, release or deployment.
- Real customer/property data remains prohibited until the separate security and persistence work is completed.
- Detailed implementation evidence: `docs/PROPERTY_EXPERIENCE_IMPLEMENTATION_2026-12-16.md`.


### Property Experience — regression follow-up and gesture-test correction (2026-12-16)

**Owner authorization:** Continues the owner's explicit authorization to complete the Property File / property-management experience. This increment is limited to the failed adjacent-property swipe regression test and its verification. No security phase, persistence/backend work, real-data onboarding, release, merge or deployment is authorized by this entry.

**Starting source / CI evidence:**
- Starting source head: `3130b91b6a1b3fea7d0e4dd5eb7bc984ce444d26`.
- CI run [#49862914395](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49862914395) completed with static analysis successful and regression tests failed: **62 passed, 1 failed**.
- The only failing case was `horizontal swipe outside the hero navigates within the current property list`. Its assertion could not find the second property's title after the gesture. This is a real failed test; the earlier property report's 62-pass claim is historical evidence from an earlier source head and must not be used as evidence for `3130b91...`.

**Diagnosis and scoped change:**
- Source inspection confirmed the adjacent-property swipe recognizer is attached to the property-detail body outside the nested photo hero/gallery.
- The failing test used the center of the whole keyed ListView as its gesture origin, which did not explicitly prove that the gesture began below/outside the hero.
- Updated the test to start both forward and reverse swipes at a fixed lower-body coordinate (`Offset(240, 520)), below the 218px hero, so the regression test targets the intended non-hero interaction area. No production widget code was changed in this test-only correction.
- Test correction commit: `a3467a6709ed45ab4483c93bd61e6da07379a0c5`.

**Verification at the time of this entry:**
- CI run [#49865188932](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49865188932) was in progress; no pass is claimed yet.
- The run had completed setup and Flutter installation; dependency lockfile verification was still in progress. Static analysis and regression tests had not yet run.
- Latest checked PR #1 remains Open / Draft / Unmerged. No merge to `main`.

**Boundaries and remaining blockers:**
- The version 1.3 execution-plan note remains preserved at `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md`; it was fetched and verified at blob SHA `236f9be86d8c93f0603009c02bed6cacbd69b341`. It remains a future-phase plan, not permission to start its security/backend gates.
- UX Decisions Log and Approved UI Design Spec were fetched from the working branch and verified at blob SHAs `84279291ca5909b786b9ec43818bc4ab3986d37e` and `cfe9e8951afdf9e36cd2ae6ed0db9b5f1ce838c3`.
- No authentication, authorization, encryption, backend, API, database, migration, sync, security review, real-data entry, APK/IPA build, device validation, release, merge or deployment was performed.
- All prototype data remains in-memory and real customer/property data remains prohibited until the separate security and persistence blockers are resolved and verified.

**Exact next step:** Wait for CI run #49865188932. If it passes, record the exact evidence and refresh the docs/PR state. If it fails, inspect the failing test logs and make only a narrowly scoped correction; do not mark this increment complete prematurely.


#### CI supersession update — 2026-12-16

- Follow-up run #49865188932 (for test-only commit `a3467a6...`) was cancelled when the two append-only documentation commits were pushed; its regression-test step was skipped. It is not a pass or a failure of the adjusted test.
- The latest branch-head CI at this check is [#49865347048](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49865347048), for documentation commit `d10dc880c8734ac7728db475645adfeb18fbf089`. It remains **in progress** at dependency lockfile verification; static analysis and regression tests have not run yet.
- Therefore the adjacent-property swipe test correction remains **UNVERIFIED**. Do not mark the property increment fully regression-verified until a non-cancelled run for the final branch head completes successfully.
- PR #1 remains Open / Draft / Unmerged. No merge, release or deployment.


---

## 12. Append-only session record — 2026-12-16 — Security architecture draft

**Request:** Owner asked to create an independent document titled **HOSSEINI REAL ESTATE — Security Architecture & Threat Model** as the baseline for future security decisions.

**Repository state checked before the change:**
- Working branch: `work/foundation-hardening`.
- PR #1, “Foundation hardening and CI preparation”: Open, Draft, not merged. No merge/release/deployment performed.
- Latest commit search result before this documentation change: `187b58d09bbbda4a75b9156be49aa824c0397745` (`fix(people): accept standard phone formatting characters`).
- Existing execution-plan note `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md` was fetched and preserved. It remains the third execution-plan note and retains its own staged gates; this security document does not supersede or waive them.
- Property implementation report and current Master Handoff were read. Repository state remains an early Flutter prototype; production authentication, authorization, encrypted local storage, backend/API, sync, durable audit, secure customer sharing and production AI are not established as implemented.

**Documentation change:**
- Created `docs/SECURITY_ARCHITECTURE_AND_THREAT_MODEL.md`, version 0.1, Draft for owner review.
- The document covers product scope, information classification, system context/trust boundaries, actors and assumptions, a 24-item threat register with STRIDE coverage, authentication/MFA/recovery, authorization, mobile/local data, API/backend, offline sync/conflicts, audit/logging, backup/recovery, customer links, HOSSEINI AI, secure development/supply chain, data lifecycle, release gates, incident response and open owner decisions.
- The document explicitly states NOT IMPLEMENTED / NOT SECURITY-VERIFIED and does not authorize code changes, infrastructure changes, migrations, deployment or real-data onboarding.
- It aligns with `docs/HOSSEINI_EXECUTION_PLAN_v1.3.md`; it does not reorder or bypass its environment isolation, schema, migration, auth/audit, idempotency/concurrency or migration-rehearsal gates.

**Commit:** `62c9750edad7bcee98fcfa2e84b9c09c02dda1a7` — `docs(security): add security architecture and threat model draft`.

**Validation:** Both the security document and Master Handoff were fetched again from the working branch after writing. The security document is present (42,000+ characters; fetched blob SHA `b5844620ff6892ff4ac5f637f56c86ee0d53dcf8`); the Master Handoff contains the new document-map entry and this append-only session record (fetched blob SHA `3edcb726bb0bef4cdf2a348c5b11e3c2c7d438a5`). The latest handoff commit is `244588ed28e36144285cbf06459ae43866bc1202`. Workflow-run lookup for that documentation commit returned no associated `push` or `pull_request` run; therefore no CI/test result is claimed for this documentation-only change.

**Owner decisions still required:** Review and approve/revise the draft; decide the open questions in Section 12 of the security document (hosting/data region, customer-link verification/scope, session and recovery policy, mobile key/backup model, RPO/RTO, AI-provider data boundary, retention, alerting and incident responsibilities).

**Safety boundary remains active:** No real customer/property data in the prototype. No security implementation, DB changes, migration, APK/IPA build, merge, release or deployment was performed or authorized by this documentation task.

**Next step:** Owner reviews the draft and resolves or explicitly defers its open decisions. Only then prepare a separately scoped implementation plan; no security implementation starts automatically.



## 13. Append-only session record — 2026-12-16 — Android debug APK build

**Request / authorization:** Owner explicitly requested creation of an Android APK from the current approved working branch and asked that any build error be diagnosed and fixed. No source-code correction was required because the workflow completed successfully. This record documents the build and artifact retrieval only.

**Repository / workflow checks:**
- The build workflow is `.github/workflows/build-apk.yml`; it requires explicit owner approval and restricts `source_ref` to `work/foundation-hardening`.
- GitHub Actions run [#49885197217](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49885197217) (run number 22; `workflow_dispatch`) completed with conclusion **success**.
- The run metadata reports `head_branch: main` because the workflow was manually dispatched from the default branch. This alone does not identify the checked-out application source. The job log was inspected and explicitly shows `SOURCE_REF: work/foundation-hardening`, checkout input `ref: work/foundation-hardening`, fetch of `origin/work/foundation-hardening`, and checkout of `refs/remotes/origin/work/foundation-hardening`. Therefore the APK was built from the approved working branch, not from `main`.
- Job ID: `153731156873`. All workflow steps completed successfully: approval/branch validation, source checkout, Flutter 3.50.2 setup, dependency resolution, static analysis, tests, Android project generation, debug APK build, and artifact upload.
- Build log confirms: `Built build/app/outputs/flutter-apk/app-debug.apk`.
- No build error occurred; no code fix was needed.

**Artifact:**
- Artifact name: `hosseini-debug-apk`; GitHub artifact ID: `17040428161`.
- Artifact size reported by GitHub: 77,431,054 bytes (ZIP); expiration: 2026-12-23 19:39:29 UTC.
- Downloaded archive was inspected; it contains exactly `app-debug.apk`.
- Extracted APK size: 156,604,616 bytes.
- SHA-256 of extracted APK: `f76f14ca7b4c987b2e5aa145532b03ce80d2f834d95b8428c4064df9d36af9b0`.
- The APK was made available to the owner in the conversation as a verified file link. The GitHub Actions artifact remains available until its stated expiration.

**Limits / safety:**
- This is an Android **debug** APK for prototype review, not a production/release build. It is not installable on iOS.
- Successful static analysis, tests and APK compilation do not establish production readiness, security verification, durable persistence, or safe handling of real customer/property data.
- Real customer/property data remains prohibited until the separate security and persistence gates are completed and verified.
- PR #1 was rechecked and remains Open / Draft / Unmerged. No merge, release, deployment, backend/security implementation, or real-data onboarding was performed.

**Next step:** Owner installs the debug APK on an Android device for visual/functional review and reports any reproducible issue. If a new build is requested, repeat the explicit approved-branch build and record its own run and artifact evidence.



## 14. Append-only session record — 2026-12-17 — Owner-approved light theme implementation

**Request / authorization:** Owner explicitly authorized implementing the already approved light theme throughout the Flutter interface. The approved visual source remains `docs/APPROVED_UI_DESIGN_SPEC.md`; the light palette and Liquid Glass direction were not requested again or re-invented.

**Repository state checked before implementation:**
- Working branch: `work/foundation-hardening`.
- PR #1, “Foundation hardening and CI preparation”: Open / Draft / Unmerged. No merge, release or deployment.
- Source head before this increment: `cd51bb4fdf5ca85a244ef3671ec9a6f0e5f92670`.
- Master Handoff read at blob SHA `4fd1897cfd21d9ddd2f47a502c1632916f960e43`.
- Approved UI Design Spec read at blob SHA `cfe9e8951afdf9e36cd2ae6ed0db9b5f1ce838c3`.
- UI Architecture read at blob SHA `0bdd0bb0704237c519c716b5170ca44e1b7e3ca8`.
- `AGENTS.md`, the security architecture draft and execution-plan v1.3 were reviewed. Security/backend/data gates were not started or waived.

**Implementation scope:**
- Centralized the owner-provided icy palette in `lib/core/theme/hosseini_theme.dart`: `#78C6FF`, `#9DD7FF`, `#BCE7FF`, `#D6F0FF`, `#EAF7FF`, `#F5FBFF`; neutral readable foregrounds are separate.
- Applied shared light styling to the scaffold canvas/surface, AppBar, cards, inputs, chips, dividers, buttons, navigation, floating action button, text and snack bars.
- Set `ThemeMode.light` explicitly and removed the app's active dark-theme configuration. No dark palette was designed or guessed.
- Rebuilt the bottom navigation as a floating frosted-glass dock with controlled translucency, backdrop blur, fine border/reflection and soft shadow. Aligned the quick-create sheet and assistant orb.
- Aligned launch background, dashboard accents, property-directory placeholder gradients, section accents and adaptive launcher-icon background.
- Preserved the approved Property Detail photo hero, gallery behavior and restrained dark photo gradient.
- Added `test/theme_test.dart` for the approved palette and the explicit light-only app mode.
- Updated `docs/UI_ARCHITECTURE.md` with the implementation and its verification limits.

**Design boundaries retained:**
- The approved light palette is implemented; no dark palette is active pending owner-provided colors.
- Semantic status colors, final typography scale, detailed spacing/dimensions and all responsive microstates remain open for owner review. Existing teal/gold references are mapped to neutral readable foregrounds, not treated as finalized semantic colors.
- The property photo hero remains intentionally dark over photography; this is the approved content treatment, not a dark application theme.
- The current app remains an early prototype. No real customer/property data may be entered.

**Validation and correction history:**
- First CI run [#49908645258](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49908645258) failed static analysis because the initial Dock wrapper had one missing closing parenthesis. Regression tests were skipped in that run. The syntax error was corrected in source commit `6710b901938271a20b2b17643fbbd759a72acd5d`; no checks were disabled.
- Follow-up CI run [#49909006054](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49909006054) completed successfully: Flutter 3.50.2, static analysis success, and **65 tests passed**.
- A final surface-token refinement separated the icy canvas from the frosted shared surface. CI run [#49909429396](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49909429396) completed successfully on the final code: Flutter 3.50.2, static analysis success, and **65 tests passed**.
- `flutter analyze --no-fatal-infos` reported 47 info-level notices (primarily SDK deprecation and pre-existing lint notices); no analyzer errors remained. The command completed successfully.
- Latest application-source head before this handoff update: `bf716bc757223efb5fc4146e5d4bd229907517b0`.
- No APK/IPA was built and no physical Android/iOS device visual test was performed. CI scaffolding and regression tests are not a substitute for device review.

**Files changed:**
- `lib/core/theme/hosseini_theme.dart`
- `lib/app/hosseini_app.dart`
- `lib/app/shell/app_shell.dart`
- `lib/core/widgets/hosseini_orb.dart`
- `lib/app/screens/launch_screen.dart`
- `lib/app/screens/screens.dart`
- `lib/app/screens/record_flows.dart`
- `lib/core/widgets/section_heading.dart`
- `pubspec.yaml`
- `test/theme_test.dart`
- `docs/UI_ARCHITECTURE.md`

**Limits / safety:** No database, backend, API, authentication, authorization, encryption, sync, migration, production setting, real data, release or deployment was changed. PR #1 remains Open / Draft / Unmerged. The existing security and persistence gates remain active.

**Next step:** Review the updated light theme visually on target Android/iOS devices. A fresh APK build requires a separate explicit owner approval; no build was started in this increment.



## 15. Append-only audit record — 2026-12-17 — Approved UX decisions vs current Flutter implementation

**Request:** Owner asked for a review of previously approved product/UI decisions that are not yet implemented, specifically the Property Detail photo/album experience. This was a read-only audit. No application source, tests, data, backend, database, or configuration were changed.

**Repository state:**
- Branch: `work/foundation-hardening`.
- PR #1: Open / Draft / Unmerged; no merge, release or deployment.
- PR head checked: `c9cf2ece48ce4e84377311b454489abe51b654a4`.
- Latest docs read before audit: Master Handoff blob `2100b04573da0390787bd1356ea9d4fca0b3560c`; UI Architecture blob `48fe2707762218356347df58a05b52fc51da3e1d`; UX Decisions Log blob `84279291ca5909b786b9ec43818bc4ab3986d37e`; Approved UI Design Spec blob `cfe9e8951afdf9e36cd2ae6ed0db9b5f1ce838c3`.
- Current source files inspected: `record_flows.dart` blob `b3d23fc00affaa0ea4d749e5b9f01283b24fedc3`; `person_profile_screen.dart` blob `f9cae62d25de819c2a7bb6b0310678a7b819ee8d`; `follow_up_flows.dart` blob `274932df932f2c6f8976437d720a65c68ad1f49d`; `customer_flows.dart` blob `ac35e834346ea522711162c5a9ce83529d5b1158`; `app_shell.dart` blob `0bac8f867f733bc2fdc155dc75e05965b57baef6`; `screens.dart` blob `f821ac397cfa5f5f6319da05223acc6d5123fe90`.
- Latest branch-head CI associated with the PR head was checked: run [#49909944325](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49909944325), conclusion success. This is not a visual-device test.

### A. Property Detail photo/album — PARTIALLY IMPLEMENTED; confirmed UX mismatch
The owner-approved UX in `UX_DECISIONS_LOG_2026-12-15.md` sections 2 (lines 95–133) and the 2026-12-16 preservation addendum requires: horizontal swipes **inside the hero** change the current property's photos; tapping the hero opens the full album; horizontal swipes outside the hero change adjacent properties; vertical movement scrolls normally. The full-screen viewer supports horizontal paging, downward dismissal and a visible close/back control.

Current source evidence:
- `record_flows.dart` lines 911–935: the hero has a horizontal `PageView`; its tap opens `_PropertyGalleryScreen`.
- Lines 1402–1433: the full-screen viewer already has horizontal paging, photo count, close control, zoom and downward dismissal.
- Lines 984–991 and 1462–1576: a second, separate `_PropertyMediaSection` remains below the hero, titled «گالری تصاویر ملک», with its own photo grid, add/remove/cover controls. A helper line below the hero separately says to tap the photo to open the full gallery.

**Finding:** the two main gestures are already present, but the user-facing experience is split across a hero and a separate lower gallery-management section. This is the mismatch the owner noticed. The approved intent is one coherent photo experience: a single prominent hero/photo area, horizontal paging within that area, and tap to open the full album. The separate lower «گالری تصاویر ملک» browsing surface should not remain as a second album entry point. Photo-management actions (add/remove/select cover) must not be lost; their final placement inside the album or a clearly subordinate management control needs a small design/implementation decision before changing code.

### B. Other approved gaps / partial implementations found

1. **Property registration wizard — NOT IMPLEMENTED as approved.** UX log sections 3 (lines 137–153) approve a guided six-stage structure (category/transaction, location, specifications, financial terms, owners/contacts/guard/viewing conditions, photos/description/review/save) and draft behavior. Current `PropertyFormScreen` is one long scrollable form, not a six-step wizard. Safe draft recovery after leaving/restarting is absent; all data is process-memory-only.

2. **Create (+) interaction — NOT IMPLEMENTED as approved.** UX log lines 459–495 approves a compact approximately one-third-height two-row/three-column icon panel, followed by a selected-action form sheet around 70% height; closing the form returns to the action panel. Current `app_shell.dart` renders a tall vertical text/list action sheet (up to 85% of viewport); property/customer actions dismiss it and push full-page routes, while follow-up/visit uses a dialog. Quick-note action explicitly reports not ready. The approved sheet-to-sheet flow and return behavior are not present.

3. **Quick customer creation — PARTIAL / entry-flow mismatch.** The current Create action opens generic `PersonFormScreen` via a full-page route. The approved quick-customer flow is a single-page customer intake within the selected form sheet, with the approved post-save choices «ذخیره و بازگشت» and «ذخیره و تکمیل پروفایل». Those choices and the approved Create-sheet presentation are not evidenced in the current flow.

4. **Files category archive — PARTIAL.** The approved Files UX (UX log lines 27–80) calls for each category to have distinct active-files and archive areas, with sold, rented and paused files preserved in their category archive. Current `PropertiesScreen` has a status filter including «بایگانی», but no distinct active/archive areas per category were found in the inspected implementation.

5. **Files property-card presentation — VISUAL MISMATCH.** Approved category-result cards use a large rounded photo with a separate icy information plaque overlapping its lower edge, with the remaining property details below. Current card view uses a relatively short photo block followed by ordinary details; the approved overlapping plaque treatment is not implemented in the inspected widget.

6. **Home operational sections — PARTIAL.** The approved Home core includes daily agenda, important follow-ups, recent/selected files, and customers needing attention. Current daily-plan area is connected to in-memory tasks, but «پیگیری‌های مهم», «فایل‌های اخیر» and «مشتریان نیازمند توجه» are static empty widgets rather than live filtered lists from the current records.

7. **Person Profile contact capabilities — PARTIAL.** The approved final profile design is substantially represented by the single identity header, role-specific accordions, real linked upcoming tasks, phone history, communication timeline, internal notes and profile activity. However, the current profile only exposes call and SMS shortcuts; WhatsApp/Telegram shortcuts and the explicitly owner-confirmed messenger-verification states/workflow are absent. The header uses a generic avatar; optional person-photo support is not evidenced. The owner section is correctly gated by actual registered ownership (`owned.isNotEmpty`), not merely the person role.

8. **Property guard/caretaker phone field — NOT FOUND in inspected property model/form.** The approved property-detail UX explicitly calls for the building guard/caretaker phone number in property information. Current code supports linking a guard/caretaker person to a property, but no dedicated guard/caretaker phone field on the property record/form was found. Reuse of a canonical linked person's contact should be considered before introducing duplicate phone storage.

9. **Follow-ups, incoming items and calendar — UI PROTOTYPE PARTIAL; real event/notification integration NOT IMPLEMENTED.** The current screen has in-memory tasks, incoming-item cards, collapsed/expanded review, date/time pickers, due groups and a date selector. Incoming items are currently added through a manual dialog. No live system-generated match intake, customer-link request intake, push-notification implementation or scheduled reminder-delivery integration was found. The approved device-level push for an explicitly submitted customer viewing request therefore remains unimplemented. Current task/incoming records remain process-memory-only.

10. **HOSSEINI AI — NOT CONNECTED.** The floating orb and Assistant screen exist, but the screen itself states that assistant connection, voice input and action execution are not active. The central AI, listening/processing/speaking states and owner-approval execution flow remain unimplemented.

### C. Product-wide blockers — intentionally deferred, not forgotten UI tasks
The prototype still has no production backend/API, owner authentication/TOTP/recovery, server authorization, encrypted local persistence/media storage, durable audit, controlled synchronization/conflict resolution, secure expiring/revocable customer links, or connected AI provider. These are explicitly blocked by the security architecture and execution-plan gates. No real customer/property data may be entered. This audit does not authorize or start those phases.

### D. Audit exclusions / interpretation
- Proposal-only items and design questions explicitly marked OPEN in the UX log were not counted as approved implementation gaps.
- Items already present as an in-memory prototype were labelled PARTIAL rather than “not implemented”.
- This audit does not change owner-approved scope or decide the unresolved placement of photo-management controls.
- No application code was changed. The next code increment requires a separately scoped owner authorization; this audit itself is not implementation permission.

**Suggested priority order for a later implementation plan:** (1) unify the property hero/album experience without losing media-management controls; (2) implement the approved Create (+) panel and form-sheet transitions; (3) implement the six-step property-registration wizard and safe draft UX; (4) close the Home/Files and Person Profile presentation gaps; (5) complete Follow-ups integration and notification delivery only after backend/security gates; (6) connect HOSSEINI AI only after its data/security/approval boundaries are implemented.


## 16. Approved UX implementation — progress record (2026-12-17)

This record supersedes the unresolved media-control placement note in section 15.

### Owner-confirmed media interaction decision
- Property Detail has one unified photo browsing experience: horizontal swipe changes the current property's photos; tapping the hero opens the full-screen album.
- The separate lower gallery section is not part of Property Detail.
- Add/remove/select-cover controls belong in **ویرایش پرونده ملک**, under «مدیریت رسانه‌های ملک».
- The album is for viewing/browsing, not a second media-management surface.

### Implemented in this phase
- Removed the duplicate lower media-management/gallery surface from Property Detail.
- Moved the existing photo add/remove/select-cover section into the existing-property edit form.
- Added separate active/archive filtering in Files. Sold, rented, paused and archived property statuses are routed to archive results.
- Added explicit restore controls. Restoring a property changes only the property status; it does not silently reopen or modify any sale/rent offer.
- Enlarged category property photos and added an overlapping information plaque.
- Updated UX Decisions Log and UI Architecture to reflect the owner-confirmed media responsibility split and the current prototype implementation.
- Added regression coverage for media-management placement and Files archive/restore behavior. Test adjustments are still being verified.

### Current verification and limitations
- Source changes are on `work/foundation-hardening`; PR #1 remains Open / Draft / Unmerged.
- Source CI run #49917736500 is the current verification attempt at the time of this record. Dependency-lock verification, platform scaffolding and static analysis completed; regression tests were still running. Do not treat this as a passing CI run until its final conclusion is checked.
- Earlier attempts exposed test-only issues; those were corrected in subsequent commits. No final all-tests-pass result is claimed here.
- No APK/IPA build or physical-device visual review was performed after these changes.
- Photo paths remain in-memory prototype references. Secure/durable media storage, upload and video management/playback are not implemented by this phase.
- The remaining approved UI gaps from section 15 — Create panel/quick customer flow, six-stage property registration, operational Home sections, person photo and messenger workflow, and property guard/viewing fields — are not yet implemented by this phase.
- Follow-up push notifications, server intake, durable draft recovery and other backend/security-gated capabilities remain deferred to their approved architecture gates.
- HOSSEINI AI connection, voice input and action execution remain explicitly out of scope for this implementation phase, per owner instruction.

No merge, release, deployment, APK build, real-data entry or security-gate bypass was performed.


## 17. CI regression stabilization — 2026-12-17

### Scope and changes
- This increment changed automated test code only; no application runtime/source behavior, database, backend, migration, security configuration, or product scope was changed.
- Updated the shared UI-test scrolling helper to reveal lazily built ListView controls using controlled scrolling rather than calling `ensureVisible` before the widget exists.
- Corrected the category-archive test to bring its category tile into the viewport before tapping.
- Corrected the property-draft test to assert the first wizard section by its stable label instead of expecting Persian-digit formatting that the current UI does not render.
- Updated quick-customer tests to advance frames while the save-progress indicator is intentionally active during owner decision dialogs, instead of waiting for `pumpAndSettle` while an animation is running.
- Changed the property-creation smoke test to assert the newly created record in the in-memory prototype store rather than assuming it must be rendered on the current Files overview screen.
- Updated the person-form tests to scroll to the lazily built save control before tapping it.

### CI evidence
- Run [#49925109196](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49925109196), commit `36ec515bc4cc01b1c323eba6d24f138daa66d159`: static analysis passed; 62 tests passed and 7 failed.
- Run [#50003664237](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50003664237), commit `3788d84477adefec7aac986165f3cd7098058dc1`: static analysis passed; 68 tests passed and 1 failed. The remaining failure was a UI-location assertion, not a property-save failure.
- Run [#50003997335](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50003997335), commit `3840a8d19a31720f268296094286e89cdd51fe4e`: **SUCCESS** with Flutter 3.50.2; dependency lockfile verification, Android/iOS CI scaffolding and launcher-icon generation, static analysis, and **all 69 regression tests passed**.
- Static analysis emitted informational deprecation notices; no blocking analysis errors were reported.

### Boundaries and remaining verification
- The successful CI run validates the repository's automated analysis and regression suite only. It is not a fresh APK/IPA build, physical-device visual review, security assessment, or production-readiness approval.
- The prototype still uses in-memory records and local media paths. No real customer/property data may be entered.
- PR #1 remains Open / Draft / Unmerged. No merge, release, deployment, APK/IPA build, or security-gate bypass was performed.
- HOSSEINI AI provider connection, voice input, and action execution remain explicitly excluded pending separate review and owner approval.


## 18. Owner-approved visual direction update — 2026-12-17

### Floating bottom navigation and assistant entry

The owner approved the following design direction after reviewing the supplied mobile UI reference and HOSSEINI concept:

- Retain the existing **five-position** navigation model: Home, Files, centered Create (+), Customers, and Follow-ups. Do not reduce it to four destinations.
- Keep the navigation as a floating, rounded capsule/dock, visually separate from the screen edge.
- Increase the dock's visual weight compared with the narrow concept mockup: provide greater height, comfortable internal padding, larger touch targets/icons, and clearer spacing. Exact dimensions remain responsive and must be validated on target phone sizes.
- Preserve a distinct selected-item surface with restrained frosted-glass depth; avoid excessive transparency or blur that harms legibility over property photos and content.
- Keep the HOSSEINI AI entry point independent of the navigation dock, positioned at the lower right. Preserve the original smiling 3D HOSSEINI head artwork; a restrained glow may support it but must not replace the face.
- Tapping the assistant entry point should transition smoothly into its assistant panel. This specifies the intended UI interaction only; real AI connectivity, voice input, and action execution remain out of scope and unimplemented.
- Provide coordinated light and dark appearances. The dock structure and interaction remain consistent while surface, border, icon, and selected-state colors adapt to each theme.
- Respect reduced-motion settings and maintain accessible contrast and touch-target sizing.

### Theme and brand-color status

- The app must offer explicit **Light**, **Dark**, and **System** appearance choices; a user's explicit Light/Dark choice must persist across launches, and switching should not require an app restart.
- The owner expressed a preference for the Steel Blue visual direction (reference swatch `#315C78` with restrained silver/neutral companions). This is a **preferred candidate, not a finalized brand palette**. Do not replace existing approved light-theme tokens or claim a final brand-color decision until the owner confirms the palette in realistic logo, light-screen, dark-screen, and brand-material applications.
- The dark semantic palette, final brand token mapping, exact dock dimensions, and detailed assistant-open/close motion curve remain open for design specification.

### Implementation status and boundary

This section records design decisions only. It does not claim that the current Flutter code has been changed. The current repository UI architecture document still describes the light theme as implemented and the dark theme as unimplemented; persistent Light/Dark/System selection and the revised dock sizing/assistant transition must be implemented and regression-tested in a later authorized code increment. No backend, database, migration, authentication, persistence architecture, merge, release, or deployment is authorized by this design update.


## Navigation dock code increment — 2026-12-17

Implemented in Flutter source on `work/foundation-hardening`:
- Increased the floating bottom dock's reserved height from 84 to 98 logical pixels and increased its internal vertical padding.
- Increased the dock corner radius and backdrop blur, with slightly stronger surface opacity to protect readability over content.
- Increased navigation icon size and label size; selected-item background now animates with a restrained 220 ms ease-out transition.
- Preserved the existing five destinations and the separate lower-right HOSSEINI AI orb. The center Create action remains unchanged.

**Validation boundary:** source was updated through GitHub. Flutter formatting, static analysis, widget tests, Android/iOS device layout, and reduced-motion behavior have not yet been run for this increment. Do not treat this as verified or build an APK until the normal CI/test gate is run. The app still has only its previously implemented light theme; Dark/System selection, persistence, and a final dark palette are not implemented by this code increment.


## 19. Standalone floating navigation capsule — 2026-12-17

### Implementation
- Extracted the bottom navigation into `lib/app/shell/hosseini_navigation_dock.dart` as a standalone Flutter component with explicit selected-index, destination-selection and create-action inputs.
- The four page destinations remain Home, Files, Customers and Follow-ups. The central Create (+) action is now the fifth physical position inside the capsule.
- Removed the previous `BottomAppBar` notch and the separate center-docked FloatingActionButton; the create action is now owned by the capsule component.
- Kept the HOSSEINI AI orb separate from the capsule in the app shell.
- Added responsive width constraints, a full pill silhouette, frosted surface, restrained shadow/border, selected-state animation, semantic labels/tooltips and reduced-motion handling.
- Added `test/navigation_dock_test.dart` for destination rendering, callback separation and reduced-motion rendering.

### Boundaries and verification
- Changes are on `work/foundation-hardening`; PR #1 remains Draft/Open/Unmerged.
- Flutter format, static analysis and automated test execution have not yet been run for this increment. Do not report the new widget tests as passing until CI completes.
- No APK/IPA build, device visual test, merge, release or deployment was performed.
- Backend, database, migrations, authentication, persistence, synchronization and AI integration were not changed.


## 20. Owner UI feedback and implementation plan — 2026-12-17

The owner's 22-screen review has been translated into the implementation checklist in
`docs/OWNER_FEEDBACK_IMPLEMENTATION_PLAN_2026-12-17.md`. This is the detailed source of truth for the new requested UI/content/behavior changes and source-audit findings.

The earlier approved visual direction remains active and is tracked separately in Sections 18–19 and `docs/UI_ARCHITECTURE.md`: floating pill dock, independent HOSSEINI AI entry, reduced-motion behavior, and Light/Dark/System appearance. The latest review additionally requests icon-only bottom navigation and the Customers label. The current source increment now implements icon-only dock destinations and the accessible label «مشتری‌ها».

The latest owner decisions supersede two earlier UI presentations: use one global archive instead of per-category archive controls; and hide the visible «ورودی‌های جدید» section from the ordinary Follow-ups screen while preserving its underlying records/history. These are UI/workflow presentation decisions, not permission to delete or migrate records.

Source audit has confirmed that the current property form still requires a manual title and uses one generic initial price field; neighborhood is free text; parking is inconsistent by category; Follow-ups currently displays the incoming section and a standard Flutter date picker; the property detail screen has no direct archive action; and the person profile's call/SMS Dart actions invoke a custom MethodChannel whose native implementation must be verified. Detailed findings and implementation sequence are in the owner feedback plan.

**Boundaries:** no backend, reference database, migrations, production persistence, authentication, synchronization, AI provider integration, merge, release, deployment or APK/IPA build. The current UI prototype must not be used with real customer/property data.


---

## 2026-12-17 — Version 3 owner review update

The owner-approved Version 3 scope and meeting decisions are now recorded in:
- `docs/V3_IMPLEMENTATION_SCOPE.md`
- `docs/OWNER_REVIEW_MINUTES_2026-12-17.md`
- `docs/OWNER_FEEDBACK_IMPLEMENTATION_PLAN_2026-12-17.md`

Current branch work:
- Dashboard: quote moved outside the card; recent files replaced by horizontal active-listing cards.
- Follow-ups: standalone icon opens a Jalali calendar; follow-up registration is below the calendar; incoming review UI is hidden from the ordinary screen while incoming records/history remain in the in-memory store.
- Follow-up forms: both dialog and modal-sheet paths now use free-text person/property references saved as descriptive notes only; no canonical person/property record is created or mutated.
- Regression tests have been added for the calendar, hidden incoming records, and both follow-up form paths.

**Verification status:** these latest changes remain OPEN / UNVERIFIED until GitHub Actions passes. Do not describe them as production-ready. Property form, archive, customer contact, and property-card work remain outstanding. PR #1 stays Draft/open/unmerged. APK/IPA build, merge, release, publish, and deploy remain prohibited without separate explicit approval.

Database `hosseini_ai.db`, its backup, backend, schema, migrations, production settings, secrets, and credentials were not part of this UI work and must remain untouched.


## 2026-12-17 — Version 3 property and contact implementation addendum

Additional owner-approved UI work committed to `work/foundation-hardening`:
- Property display titles are derived from property type + deal for new and edited records; no DB schema change.
- Neighborhood suggestions and add-neighborhood flow are available in the in-memory prototype.
- Sale and rent pricing have separate inputs; a reusable Persian number parser, thousands formatter/input formatter, and amount-in-words helper are included.
- Applicable parking/elevator inputs use the three explicit states: دارد / ندارد / نامشخص.
- Property cards use the photo/plaque composition with price on the plaque.
- Shared archive entry and explicit property-detail archive action are implemented. Sold, rented, stopped and manually archived statuses remain distinct; only manually archived records offer direct restore.
- Customer contact history is simplified. Telegram/Instagram handles are explicit fields; icons appear only for saved handles and are never inferred from phone numbers.

**Still open:** verify native phone/SMS/social URL launching on Android and iOS. The current Dart MethodChannel code can report unavailable when a native handler is missing; no claim of successful external-app launch is made.

**Verification:** all changes above remain unverified until the final GitHub Actions run completes successfully. Focused tests have been updated/added for dashboard, property title/pricing, archive, contact handles, Jalali calendar and both follow-up save paths. Do not mark the work production-ready until the run and any resulting failures are resolved.


## Version 3 follow-up — 2026-12-17
- Dashboard appointment and important-follow-up cards have a slightly larger minimum height and more balanced content padding.
- Create-sheet action tiles now constrain labels to one line and use taller cells to avoid vertical overflow on compact phones.
- A completely empty property draft is rejected with a visible message; partial drafts are retained only when at least one meaningful field or attachment exists. Drafts remain in-memory only.
- Person creation still requires a non-empty name and at least one role; phone remains optional by approved design.
- Both follow-up creation paths require a non-empty title and a future due date. Empty submissions must not add a task; free-text person/property references remain optional notes and never link or mutate canonical records.
- These source changes and regression tests are committed to `work/foundation-hardening`. CI has not yet run on the new head; do not mark the changes verified until the checks execute successfully.


## 2026-12-17 — Latest owner-priority corrections

The newest owner decisions supersede older UI labels and duplicate entry points:
- Home daily-plan heading now reads «برنامه‌های امروز».
- The center Create (+) remains available for other creation paths. Its sheet heading is «ایجاد مورد جدید» rather than «ثبت سریع», and the duplicate «ثبت پیگیری» shortcut has been removed; follow-up creation remains available from the Follow-ups calendar/screen.
- The independent assistant orb is positioned inside the safe content stack, outside the capsule dock, rather than relying on Scaffold's floating-action-button slot.
- Person creation and editing now preserve explicitly entered Telegram and Instagram handles. A focused regression test covers both create and update.
- Widget tests were corrected to seed active listings, exercise screens directly where navigation is not the subject, scroll lazy content into view, and preserve sold status in the global archive.

**Latest verification status:** the last completed CI run before these newest commits had successful static analysis but 70 passing and 14 failing tests. The failures were investigated and fixes committed; a fresh run against the latest branch head has not yet been confirmed. The branch must remain UNVERIFIED until a fresh CI run passes. No test assertion was weakened to hide a product defect.

**Current boundaries remain unchanged:** PR #1 stays Draft/Open/Unmerged. No APK/IPA build, release, publish or deploy. No changes to FastAPI/backend, `hosseini_ai.db`, backups, schema, migrations, production settings, secrets or credentials. Native Android/iOS phone, SMS and social URL launching is still unverified on physical/simulator runtimes.


## 2026-12-17 — Version 3 CI diagnosis and corrective pass

### Manual CI source selection

The CI workflow is present on the default branch so GitHub exposes the manual `workflow_dispatch` action. The default-branch workflow was updated in commit `590dec97e9a3a71071f10fd967ec3131f2ea0cd1` to require an explicit source-branch selection, with `work/foundation-hardening` as the default. Checkout uses that selected ref rather than silently testing `main`.

The first manual run against `main` (`50142185157`) failed during `flutter pub get --enforce-lockfile` because the default-branch source did not contain the expected working-branch dependency state. The corrected manual run (`50142940150`) successfully verified the selected source's lockfile, generated temporary Android/iOS scaffolding and launcher icons, and completed static analysis. It then reported **74 tests passed and 11 failed**.

### Root causes found in the 11 failures

- A 16-pixel horizontal overflow in the dashboard brand/date row at compact width.
- A 15-pixel horizontal overflow in the customer-stage dropdown.
- Repeated visible labels in Files and customer UI made exact-one test expectations invalid.
- The Create sheet heading still used the older «ثبت سریع» wording rather than the newest approved «ایجاد مورد جدید».
- A shared test scrolling helper sometimes selected the wrong Scrollable; this caused property-save and in-session draft tests to miss their controls.
- The assistant entry hit target was reported outside the test viewport while positioned in the content Stack.
- A previous validation Snackbar remained visible during the second follow-up validation assertion.
- The rent monthly amount test did not explicitly bring the second money field into view before entering text.

### Corrective commits

- `676efb1c7ed4ac9df2e78866ea4423c8dbe92bcd` — constrain the dashboard date block and prevent header overflow.
- `98dc2da782b2bbe0e3767b8d54ef225c58ed65c6` — update Create heading and move the assistant entry alongside the capsule dock; add a stable semantics key.
- `0e6488797642864895a86c5c2ecfcfc63282881b` — make the customer-stage dropdown expand and ellipsize long labels.
- `5383b401392c59448019493bf736be1c842ec126` — select the target's nearest Scrollable ancestor, account for repeated labels, and ensure the monthly rent field is visible in its test.
- `87235b8d6c33ac6211e8a3f48dd56d40890d56dd` — let the first validation Snackbar clear before asserting the second follow-up form.
- `1ab85de3427cb5244144c003c5a7a99f0894674f` — add a stable property-form scroll key for focused tests.
- `63a9acc5e2cf62a2510fa0748818348f9da34403` — isolate follow-up composer validation feedback in its own ScaffoldMessenger to prevent duplicate SnackBars.
- `16c188b68bb195a6172196c9c31bbdf59d429caa`, `1dfe3f72b4b9bb66be4a323888d2fccd81550533`, `fe28c8f766bd31e5438322f5811f1c22c60180ef`, and `4a5aa94756ea93bbaebfab71000cd617e2f3c949` — make lazy-list regression scrolling target the active outer list surface.
- `88cac32277585bef43c8f69964bf2011bd024993` and `133ba83c4f758ac8bc10d375faf9c271b6fa117d` — make the Files filter fixture independent and test draft recovery after explicitly returning to Files.
- `3fe304e3f6f6c53c95e011c6c7502b792960e3ae` — account for the sale label appearing in both the filter and property card.

The intermediate run `50147254268` reached 84 passing tests with one remaining duplicate-label expectation. After that expectation was corrected, the final CI run `50147673803` against code commit `3fe304e3f6f6c53c95e011c6c7502b792960e3ae`: static analysis passed and all 85 regression tests passed. This is an automated baseline pass, not a complete product acceptance.

### Current workflow boundary

The Flutter CI workflow only verifies the lockfile, generates temporary platform scaffolding, runs static analysis, and executes regression tests. It does **not** build an APK. The workflow's presence on `main` does not merge product code. The product work remains on `work/foundation-hardening`; PR #1 remains Draft/open/unmerged.

### Required next actions

1. Complete owner visual acceptance of the remaining dashboard, property, customer and follow-up screens against the approved review notes.
2. Inspect and verify Android/iOS native phone, SMS, Telegram and Instagram launch handlers on supported devices or simulators; generator changes alone are not proof.
3. Keep encrypted durable persistence, backend integration, controlled sync, offline conflict handling, authentication and authorization as explicitly unimplemented until separately designed, approved and tested.
4. Update `docs/V3_IMPLEMENTATION_SCOPE.md` only when each remaining item has direct implementation and verification evidence.
5. Preserve the existing approval boundaries for APK/IPA builds, merge, release, publish and deploy.

All existing guardrails remain active: no APK/IPA build, merge, release, publish or deploy without separate explicit approval; no changes to FastAPI/backend, `hosseini_ai.db`, its backup, schema, migrations, production settings, secrets or credentials.


## Final automated verification — 2026-12-17

Run `50147673803` completed successfully against code commit `3fe304e3f6f6c53c95e011c6c7502b792960e3ae` on `work/foundation-hardening`.

- Flutter 3.50.2 setup: PASS.
- Enforced dependency lockfile verification: PASS.
- Verified lockfile artifact upload: PASS (7 days).
- Temporary Android/iOS scaffolding and launcher icon generation: PASS.
- Static analysis: PASS.
- Regression suite: **85 tests passed**.
- Overall CI: **SUCCESS**.

This confirms the automated baseline only. Native device behavior, backend integration, durable encrypted data, sync/conflict handling, and full owner visual acceptance are still separate verification tasks. GitHub emitted a non-blocking Node.js 20 deprecation warning for the pinned checkout/upload actions; record as technical debt for a future controlled workflow update.

No APK/IPA was created. PR #1 remains Draft/open/unmerged. The only change on `main` is the manual CI source-selection workflow; no product code was merged. Database, backup, FastAPI backend, schema/migrations, production secrets, release and deployment settings were not changed.

---

## 2026-12-19 — Project handoff update: Vazirmatn font and latest CI result

This section supersedes any earlier statement that the latest CI run was still in progress. It records the repository state checked on 2026-12-19 and must be read together with the historical Version 3 records above.

### Repository and branch snapshot

- Repository: `rezahosseini13731-cpu/hosseini-app` (private).
- Working branch: `work/foundation-hardening`.
- Latest checked branch commit: `814e1bdc2455b903c17b1d7e1bc1eb94e623ce58`.
- Commit message: `Add Vazirmatn fonts to Flutter assets`.
- PR #1 remains open, Draft, and unmerged. No product code was merged into `main`.
- This update changes documentation only; it does not authorize merge, release, deployment, or APK/IPA creation.

### Vazirmatn font addition

The following font/license assets are present in the working branch:

- `assets/fonts/Vazirmatn-Regular.ttf`
- `assets/fonts/Vazirmatn-Medium.ttf`
- `assets/fonts/OFL.txt`

The Flutter font family `Vazirmatn` is declared in `pubspec.yaml` with Regular weight 400 and Medium weight 500. The existing `logo.png` asset declaration was retained. The existing `pubspec.lock` was not changed by this font commit. The font asset/configuration change is **IMPLEMENTED (repository evidence)**; its successful Flutter static analysis and runtime rendering are not yet verified.

### Latest GitHub Actions result

Workflow: `Flutter CI`  
Run: [50465707335 — run #924](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50465707335)  
Source commit: `814e1bdc2455b903c17b1d7e1bc1eb94e623ce58`  
Event: push to `work/foundation-hardening`.

Observed job steps:

| Stage | Result |
|---|---|
| Checkout source | PASS |
| Install Flutter 3.50.2 | PASS |
| Verify committed dependency lockfile using enforced lockfile workflow | PASS |
| Upload verified lockfile artifact | PASS |
| Generate temporary Android/iOS scaffolding and launcher icons | PASS |
| Static analysis | **FAIL** |
| Regression tests | SKIPPED because static analysis failed |
| Overall workflow | **FAILURE** |

**Important correction to the earlier status:** the previously recorded run `50147673803` remains a valid historical green baseline for its own source commit (`3fe304e3f6f6c53c95e011c6c7502b792960e3ae`), with static analysis passing and 85 tests passing. It does not verify the later font commit. The latest run on `814e1bd...` failed at static analysis, and no regression tests ran on that commit. The exact analyzer diagnostic must be read from the failed job log before deciding whether the issue is font configuration, another source issue, or an environment/tooling issue. Do not guess the cause or mark this commit VERIFIED.

### Required next steps

1. Inspect the complete log/diagnostic for the failed Static analysis step in run `50465707335`.
2. Determine the precise cause and make the smallest justified correction on `work/foundation-hardening`; do not weaken or remove tests to conceal a defect.
3. Re-run the existing CI workflow against the updated branch head. Require static analysis and the full regression suite to pass before marking the font increment verified.
4. Confirm the font actually renders Persian text correctly in the app UI during a later authorized visual/device check; CI alone does not establish visual correctness.
5. Update this handoff and the relevant implementation checklist with the new commit and exact CI evidence after the next run.

### Unchanged approval and safety boundaries

- No APK/IPA has been built as part of this font increment.
- Do not build an APK/IPA without separate explicit owner approval.
- PR #1 remains Draft/open/unmerged; do not merge without separate explicit approval.
- No release, publish, or deployment is authorized.
- Do not modify the reference database `hosseini_ai.db`, its backup, schema, migrations, FastAPI/backend, production settings, secrets, or credentials.
- `pubspec.lock` must remain controlled; continue using the enforced-lockfile check and do not regenerate or alter it without a justified, reviewed dependency change.
- The prototype remains unsuitable for real confidential customer/property data until secure persistence, backend authorization, encryption, synchronization, and conflict handling are implemented and verified.


## 2026-12-19 — Latest foundation hardening verification (CI run #933)

The follow-up fixes for the failures found in run #931 are committed on `work/foundation-hardening` and the complete automated workflow has passed.

### Verified source and CI evidence

- Latest verified source commit: `ed8e79da0bbcccfb5d1b4acb2d0da2968d4081fc` — `Prevent dashboard header overflow on narrow screens`.
- Preceding test-alignment commit: `3579b97f546c232a9c3f6f55338ca2ae999488d7` — `Align smoke tests with current dashboard and navigation labels`.
- Workflow: [Flutter CI run #933](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50470627355), run ID `50470627355`.
- Overall result: **SUCCESS**.
- Flutter 3.50.2 setup: PASS.
- Enforced dependency lockfile verification and artifact upload: PASS.
- Temporary Android/iOS scaffolding and launcher icon generation: PASS.
- Static analysis: PASS.
- Regression suite: **92 tests passed**.

### Failures diagnosed and corrections

Run #931 had three failing widget tests: an outdated expected follow-up tooltip, a hard-coded daily-quote expectation that no longer matched the current quote selection, and a real 75-pixel right-side overflow in the dashboard header at 360-pixel width with 1.3 text scaling. The test expectations were aligned with the current UI behavior, and the dashboard brand/date header was constrained to avoid narrow-screen overflow. The next complete run (#933) passed all 92 tests.

Run #932 was automatically cancelled after the subsequent source commit triggered a newer workflow run. It is not the final verification result.

### Current repository and approval boundaries

- Working branch: `work/foundation-hardening`.
- PR #1 status at verification: open, Draft, not merged.
- This is automated CI verification of the recorded source commit, not full product acceptance, security certification, or proof of native behavior on physical Android/iOS devices.
- No APK/IPA build, merge, release, publish, or deployment was performed.
- No FastAPI/backend, reference database, backup, schema, migrations, production secrets, or credentials were changed.
- Keep all existing owner-approval boundaries in force.


## 2026-12-19 — Next-chat continuity entry point and CI run #937

**Start here in any new ChatGPT/Codex conversation:** read [`docs/NEXT_CHAT_START_HERE.md`](NEXT_CHAT_START_HERE.md) first, then read this master handoff for full product decisions and history.

- Current branch head at this snapshot: `371f9943b1dabf0e2f82dfb1b143e0f45fa0d78d`.
- Latest CI: [run #937](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50475842990), source commit `371f9943b1dabf0e2f82dfb1b143e0f45fa0d78d`, **SUCCESS**. Flutter setup, enforced lockfile verification, temporary platform scaffolding, static analysis, and regression test step all passed.
- Run #936 also passed on implementation/test commit `b6684af8e7d5ab6f4d2b076a9ad9a38f59c963d9`; run #937 verifies the subsequent documentation-only commit.
- PR #1 remains Open / Draft / Unmerged. Do not merge.
- No APK/IPA, release, publish, or deployment was performed.
- The next-chat entry point records a repeatable GitHub-first resume procedure, current verified state, remaining UI audit items, and hard approval boundaries. The document-only commit that adds it will trigger another CI run; verify that run before calling this documentation snapshot fully verified.

## 2026-12-19 — Follow-ups navigation and Create action: CI run #936 passed

The owner-approved UI increment adding an independent Follow-ups destination and a Create (+) action for registering a follow-up is now verified by the complete automated workflow.

### Source and verification evidence

- Implementation commit: `95a3a0f494eff20629b9ce77f8fd0113cdfe209c` — `Add follow-ups destination and create action`.
- Corrective test commit: `b6684af8e7d5ab6f4d2b076a9ad9a38f59c963d9` — `Fix follow-ups navigation smoke test expectation`.
- Workflow: [Flutter CI run #936](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50475461766), run ID `50475461766`.
- Tested source commit: `b6684af8e7d5ab6f4d2b076a9ad9a38f59c963d9`.
- Overall workflow: **SUCCESS**.
- Flutter 3.50.2 setup: PASS.
- Enforced dependency lockfile verification and verified artifact upload: PASS.
- Temporary Android/iOS scaffolding and launcher icon generation: PASS.
- Static analysis: PASS.
- Regression tests: PASS (the workflow reports the test step successful; consult its log for the exact test count if needed).

### Failure and correction

Run #935 failed because the Follow-ups destination title appeared in more than one visible UI location, while the smoke test incorrectly expected exactly one matching text widget. The test was corrected to assert that at least one matching title is present, while retaining the separate tooltip and destination-navigation assertions. No test was removed and no product behavior was weakened. Run #936 then passed all workflow steps.

### Implemented UI scope

- Added the independent «پیگیری‌ها» destination to the bottom navigation dock.
- Added «ثبت پیگیری» to the Create (+) panel and connected it to the existing quick follow-up composer.
- Updated navigation and UI smoke tests to cover the destination and the Create action/form path.

### Current boundaries

- PR #1 remains open, Draft, and unmerged.
- No APK/IPA was built. No release, publish, or deployment occurred.
- No FastAPI/backend, `hosseini_ai.db`, backup, schema, migrations, production settings, secrets, or credentials were changed.
- CI success verifies the automated checks only; it is not full product acceptance, native-device verification, security certification, or production readiness.

## 2026-12-20 — FILES workspace phases 0–3 and Phase 4 owner decision

This entry extends the existing handoff in place. It does not create a separate project dossier, authorize Phase 4 implementation, or change the project's existing safety boundaries.

### Scope and implementation sequence

#### Phase 0 — read-only inspection and prerequisite decision

- The Files workspace was first inspected in read-only mode. The review identified the existing Cool Mist HColors palette tokens, Petrol `#1F6F8B`, radial page gradient, white card treatment, border/shadow tokens, Vazirmatn weights 400/500, and glass color tokens.
- No shared reusable glass helper existed at the time of inspection. The initial inspection instruction required stopping rather than creating one without approval.
- The owner then explicitly approved preparing the Glass Helper independently before proceeding to Phase 1.
- The approved property categories for this Files workspace are: همه، اداری، مسکونی، تجاری، مستغلات، ویلایی، زمین، کلنگی. مسکونی and کلنگی are independent categories.
- Initial filter/view defaults recorded for the implementation: empty query; all deal/type/status filters; newest-first sort; card view; search-within-filters off; archive view off.
- Archive statuses in the inspected implementation were فروخته‌شده، اجاره‌رفته، متوقف، بایگانی. The meaning of `ناموجود` remains distinct: it was present in record flows but was not part of the archive-status set.
- The inspection also recorded existing limitations: incomplete category counts and no All count, three-column category grid, 268px cards, no long-press action, archive toggle resetting category selection, restore available only for بایگانی, and other remaining gold/heavy-weight styling in unrelated files. These were inspection findings, not all approved for immediate change.
- Existing `updateProperty` activity text such as «مشخصات ملک ویرایش شد» is prototype activity behavior, not a server-side immutable audit log. No audit-log implementation or backend changes were authorized.

#### Glass Helper prerequisite — approved and committed

- Branch: `work/glass-helper-prerequisite-20261219`.
- Added `lib/core/widgets/hosseini_glass.dart` and `test/hosseini_glass_test.dart`; no pre-existing files were modified in this prerequisite change.
- The reusable `HosseiniGlass` widget provides a clipped rounded glass surface with BackdropFilter blur (default sigma 18), configurable radius (default 20) and padding, and the existing HColors glass fill/ring/border tokens.
- Commit: `960d03f3c9d48423995f883687c11269e3e96a2e`.
- The owner reported that the corresponding GitHub Actions run #939 passed. This is recorded as owner-reported CI evidence; do not imply an independent re-fetch of that run in this handoff update.

#### Phase 1 — Files header, search and categories

- Branch: `work/files-phase1-header-search-20261219`.
- Updated the Files screen header to «پرونده املاک» with subtitle «جست‌وجو و مدیریت فایل‌ها», retained the existing property draft list, and added the compact search and deal-filter controls.
- Added the eight category tiles (همه plus seven categories), category counts, archive toggle, result heading, card/list switch, and visible removable filter chips.
- Preserved the existing global-search semantics when search-within-filters is off; archive scoping remains applied.
- Fixed archive toggling/removing the archive chip so it preserves the selected category and resets only status.
- Added focused regression coverage for header, search, deal filter, category selection/counts, chips, archive behavior, and compact-width/text-scale layouts.
- The owner reported CI run #947 passed. The stable property-draft row key was added to make the test target deterministic; this was a test reliability correction, not evidence of a user-facing defect.

#### Phase 2 — property cards, list rows and sorting

- Branch: `work/files-phase2-cards-sort-20261219`, based on the verified Phase 1 branch head.
- Added a dedicated glass-styled sort sheet with newest, last-updated, price and area options. The UI label «آخرین ویرایش» maps to the existing internal sort value; the internal comparator/value was preserved.
- Reworked property cards to a 178px card layout with photo cover/fallback, status overlay, archived grayscale treatment, and concise property/offer information. List rows use a 54×54 thumbnail.
- Offer information is derived from the existing offers for each property and respects the selected deal filter; no offer displays «قیمت ثبت نشده», one offer displays its price, and multiple offers display the number of offers.
- Added tests for card/list presentation, offer information, sort-sheet selection/label and responsive layouts.
- The first CI attempt exposed a card-content overflow and a Material ancestor issue in the sort sheet. A corrective commit reduced vertical padding while preserving the 178px card height and added the required Material wrapper.
- Corrective commit: `d6a2a3e606bf88b53cb49f0818af51f1629e9cb8`. The owner reported that the rerun after this correction passed.

#### Phase 3 — advanced filters and filter-state behavior

- Branch: `work/files-phase3-advanced-filters-20261219`, based on the verified Phase 2 commit `d6a2a3e606bf88b53cb49f0818af51f1629e9cb8`.
- Added a glass-styled advanced-filter sheet with staged local selections. Apply commits the staged choices; Cancel discards them.
- Status options are contextual: active view offers همه وضعیت‌ها، فعال، ناموجود; archive view offers همه وضعیت‌ها، متوقف، فروخته‌شده، اجاره‌رفته، بایگانی. This preserves the existing business meanings rather than redefining statuses.
- Added search-within-filters control, reset-draft behavior, active filter chips, and clear-filters behavior. Clearing resets query, deal/type/status, sort and search scope while preserving whether the user is in active or archive view.
- Added a TextEditingController so clearing the query also clears the visible TextField value.
- Added focused regression tests for apply/cancel, contextual statuses, chips, clear behavior and archive-view preservation.
- Several intermediate CI failures were caused by lazy-list test visibility/scroll targeting and by a test tapping the whole archive segmented control rather than its explicit archive option. These were corrected in the test harness; the final correction targets «بایگانی همه املاک» explicitly.
- Final verification: GitHub Actions run #962, run ID `50532506019`, source commit `3b1654e518edd0ab2b6661c70b3b51ac8643d01e`, overall SUCCESS. Static analysis passed; regression suite reported 108 passed / 0 failed; enforced lockfile check passed. Run: https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50532506019
- This is automated verification of the tested branch commit only. It is not full product acceptance, native-device verification, security certification or production readiness.

### Consolidated review findings still open

The following points were identified during the Phase 1–3 review and are not silently treated as resolved:

1. Restore is currently available only for status بایگانی. The meaning and permitted transition for متوقف are governed by the owner decision below; sold/rented records must not receive a generic restore action.
2. The grayscale treatment is applied to بایگانی, not necessarily every status shown in the archive view. Whether all archived statuses should be visually desaturated remains an open visual acceptance point.
3. Existing tests verify sort option selection and labels, but do not yet comprehensively prove actual property ordering by price and area.
4. Search-within-filters needs a direct regression test contrasting global search behavior with scoped search behavior.
5. The meaning and workflow consequences of ناموجود must remain distinct from archive statuses unless the owner explicitly changes that rule.

### Owner-approved decision for the next increment — paused files

**APPROVED (product decision only; implementation not yet authorized):** When the owner chooses to restore a property whose current status is «متوقف», the UI must require an explicit destination choice. It must not change status automatically.

The destination choices are:

- **فعال** — return the property to the active-files list with status فعال.
- **ناموجود** — return it to the active-files list with status ناموجود.
- **بایگانی** — move it directly to the archive with status بایگانی; do not temporarily activate it.

Additional constraints:

- The user must explicitly select one of these destinations before any status transition occurs.
- «فروخته‌شده» and «اجاره‌رفته» are not eligible for this restore operation and must not be exposed as ordinary restore actions.
- A separate «منتفی‌شده» destination is not required; the owner accepted ناموجود or بایگانی as sufficient alternatives.
- This is an approved product rule, **not permission to implement Phase 4**. Do not edit application code, tests, workflows, branches, PRs or database/backend components for this next increment until the owner separately authorizes Phase 4.

### Current handoff and repository boundaries

- This update is being appended to the existing `docs/PROJECT_MASTER_HANDOFF.md` on `work/files-phase3-advanced-filters-20261219`; no parallel handoff document is intended.
- The Phase 1–3 work remains on its phase branches. Do not assume it has been merged into `work/foundation-hardening`, PR #1, or `main`.
- PR #1 must remain Draft/open/unmerged unless separately approved.
- No APK/IPA build, merge, release, publish or deployment is authorized by this update.
- Do not modify FastAPI/backend, `hosseini_ai.db`, its backup, schema, migrations, production settings, secrets or credentials.
- Preserve the committed dependency lockfile and existing CI guardrails.
- Before Phase 4, obtain separate explicit owner authorization and then work from the verified Phase 3 baseline. Do not implement from an unverified or stale branch head.



## 2026-12-20 — Phase 4 paused-property restore implementation

**Owner authorization:** The owner explicitly authorized implementation of Phase 4 on 2026-12-20. This implementation follows the previously approved three-destination product decision for properties whose property-level status is «متوقف».

### Branch and source baseline

- Dedicated implementation branch: `work/files-phase4-paused-restore-20261220`.
- Branch was created from the latest Phase 3 handoff branch head `10dc4db192674bb72457444e5563f9bc480c80de`; that commit's parent is the CI-verified Phase 3 source commit `3b1654e518edd0ab2b6661c70b3b51ac8643d01e`.
- Main remains untouched. PR #1 remains Draft/open/unmerged.

### Implemented behavior

- Added `DemoRecords.restorePausedProperty(propertyId, destination)` as a guarded domain operation. It accepts only the three approved destinations (`فعال`, `ناموجود`, `بایگانی`), verifies the property exists, and rejects any property whose current status is not `متوقف`.
- A paused property now exposes a restore action in card view, list view, and its detail screen. The action opens an explicit destination dialog; dismissing or cancelling it performs no mutation.
- Choosing `فعال` or `ناموجود` returns the property to the active-files view with the selected status. Choosing `بایگانی` moves it directly to the archive with no intermediate activation.
- The operation records prototype property activity and updates the property timestamp. It does not change offers, owners, media, or other property fields.
- `فروخته‌شده` and `اجاره‌رفته` do not expose this restore action. The pre-existing direct restore action for records already marked `بایگانی` was preserved; this Phase 4 destination dialog is specifically for `متوقف`.

### Regression coverage

- Added widget coverage for all three destinations and cancellation/no-change behavior.
- Added coverage that sold and rented records expose no restore action.
- Added domain guard coverage for invalid destinations and attempts to restore a non-paused record.
- Existing Phase 3 tests remain in the same test file and were retained.

### Commits and CI status

- Application implementation commit: `44a0187e2339a9411871ba3f5e8c1e6c8c186f41`.
- Test addition commit: `3e5a897a34c3dbc892238b6a352954efb1596bc6`.
- Test placement correction commit: `f92803b83a92fa8392c0679579a41377a3448ecc`.
- CI trigger commit: `543a294dd2c7b8c4f71f76cd6084fef456e7094a`, which adds this exact work branch to the existing push-trigger list. Existing action SHA pins, permissions, Flutter version, and enforced-lockfile command are unchanged.
- The first run on the trigger commit (`50597924638`, run #963) was cancelled when the corrected test commit superseded it; it did not reach analysis or tests.
- Run #964 (`50597939914`) was triggered for source commit `f92803b83a92fa8392c0679579a41377a3448ecc`. At the time this handoff entry was prepared, the run was still in progress at the enforced dependency-lockfile verification step. **Do not mark Phase 4 CI-verified until a completed run for the final branch head reports lockfile verification, static analysis, and all regression tests passing.**
- The current implementation branch head before this documentation commit is `f92803b83a92fa8392c0679579a41377a3448ecc`.

### Scope boundaries preserved

- `pubspec.lock` was not modified.
- No backend/FastAPI, database, backup, schema, migration, production setting, secret, or credential was changed.
- No APK/IPA build, release, publish, deployment, merge, or PR creation was performed.
- The UI still uses the repository's existing in-memory demo records; this implementation is not evidence of production persistence or backend enforcement.


### 2026-12-20 — Draft canonical data domain contract

- **Contributor/agent:** ChatGPT.
- **Owner-authorized scope:** Prepare the next documentation-only design artifact: a canonical data-domain contract draft, using the three Owner-supplied documents and the previously completed read-only Flutter/legacy-backend comparison. No implementation was authorized.
- **Starting state checked:** `work/foundation-hardening`, head `5dce09134daeed0fad8e892323bbe773b2775320`. Read `docs/PROJECT_MASTER_HANDOFF.md` (blob `ca48520c68f5caed2893d21f20f60bfc46d65f8c`), `docs/UI_ARCHITECTURE.md` (blob `883eb31a877e922408b671f53be665ca0241e5a5`), and `docs/OWNER_FEEDBACK_IMPLEMENTATION_PLAN_2026-12-17.md` (blob `a3111f6bf901615c2f332b92df919fd1e0274991`).
- **Work performed:** Added `docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md`. It defines proposed boundaries for Person, roles and contacts, CustomerProfile/CustomerNeed, Property and category-specific attributes, ownership, representation, property contacts, Offer/AdDraft, FollowUp, ViewingRequest/Visit, incoming work, activity, media, customer sharing, audit, and synchronization. It distinguishes approved decisions from proposals and open questions, and records cross-entity invariants and legacy-backend incompatibilities.
- **Decisions confirmed/changed:** No new product decision was made. Existing approved constraints were preserved, including one canonical person with multiple roles, separate Property and Offer, seven distinct property categories, ownership separate from representation, optional integer ownership shares with no inferred remainder, shared phone numbers without automatic identity merge, explicit messenger verification, separate FollowUp/Visit/request lifecycles, and no score-based matching or fixed rent conversion. Unresolved field catalogues, statuses, authority rules, and technical schema choices remain OPEN.
- **Files/artifacts changed:** `docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md` — commit `2fb4e8bbe7816ed9c4acc11ae74aede7683d5cef`; this Master Handoff session record.
- **Verification performed:** The three source documents were fetched from the specified branch. The new draft was committed to `work/foundation-hardening`; final fetch verification of both the draft and this updated handoff is required before reporting completion.
- **Not done / limitations:** No Flutter/FastAPI source, API, database, protected reference DB, backup, migration, workflow, secret, APK/IPA, release, deployment, or PR merge was changed or executed. No automated tests or CI runs were run. The domain contract is a proposal, not Owner-approved schema.
- **Risks, blockers, approvals needed:** Owner review is required before treating proposals as binding. Separate approval remains required for API/backend/database/migration implementation.
- **Resulting project status:** A reviewable canonical domain-contract draft is available on the working branch. It does not change implementation readiness or production-data safety status.
- **Exact next step:** Owner reviews entity boundaries and relationship semantics first; revise the draft only from explicit feedback. After domain decisions stabilize, prepare a separate versioned API-contract and database-schema proposal for review; do not implement without further authorization.
- **Handoff verification:** Fetched both files from GitHub after the writes. Domain draft blob SHA: `fc84696eb0f7c78bdedcd1c229b160e5b70cd4d6` (35,193 characters; required sections and scope footer present). Updated Master Handoff blob SHA: `a513dc94a670b961d3e0953c8ec3378a764c5b9d` (293,001 characters; this session entry present). Branch head at verification: `5c7ac6f64df04c46a34d6f62e691c7d3b60e29bb`.


### 2026-12-20 — Canonical data-domain draft consistency audit

- **Contributor/agent:** ChatGPT.
- **Owner instruction:** Continue the canonical data-domain work and update this Master Handoff for every meaningful action/session.
- **Starting state checked:** work/foundation-hardening, head e35a5a6a9ec8f5cd5b4de6b44caa5e6aeaddeeda. Re-read the canonical draft, docs/UI_ARCHITECTURE.md, docs/OWNER_FEEDBACK_IMPLEMENTATION_PLAN_2026-12-17.md, and the relevant sections of this Master Handoff. Read the full Master Handoff content returned by GitHub. Checked open PRs and CI for the starting head.
- **Repository/PR/CI snapshot:** PR #1 for work/foundation-hardening is Draft/Open/Unmerged. Other open draft PRs observed: #3, #4, and #5 on separate branches. Flutter CI run 50616793668 for the starting work/foundation-hardening head completed successfully; this does not validate the documentation's domain correctness and no new CI run was requested by this documentation-only task.
- **Audit findings and corrections:** The previous draft needed more explicit reconciliation with Owner-approved details. Updated it to clarify (1) general Person creation requires a valid name and role but phone is optional; the quick-customer flow separately requires mobile; (2) shared phone matches require warning/context and explicit Owner choice for a separate Person, never silent merge; (3) the four People filters and “Other people” catch-all; (4) Owner role/profile visibility requires an actual ownership relationship; (5) customer-information scope is FROZEN and its approved need concepts/optional staff-entered requirements must not be proactively expanded; (6) property draft cannot be completely empty; (7) participation intent is distinct from ownership; (8) one owner may be designated primary property contact; (9) paused-property restore requires explicit destination choice; and (10) customer viewing requests require Owner push notification while remaining incomplete until coordinated.
- **Decision status:** No new product decision was made. Existing Owner decisions were clarified and carried into the draft. Customer-information freeze was explicitly preserved. All still-open catalogues, detailed transitions, authority evidence, storage, and API/schema design remain OPEN.
- **Files changed:** docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md updated in place; this Master Handoff session record appended.
- **Not done:** No Flutter/FastAPI source, API, database, protected reference DB, backup, migration, workflow, secret, APK/IPA, release, deployment, merge, or PR was changed or executed. No new tests or CI runs were run. No schema or implementation was approved.
- **Risks/limitations:** This is a documentation consistency pass, not an independent legal/business validation or a production architecture approval. Some UI decisions are intentionally recorded as domain constraints only where they affect identity, relationships, lifecycle, or invariants. The source docs still leave numerous field catalogues and transitions open.
- **Exact next step:** Owner reviews the corrected entity boundaries and relationship semantics. In particular, confirm that participation intent remains distinct from ownership and that the paused-property restore destinations are reflected correctly. Do not derive database tables or implement until the domain contract is approved and unresolved blockers are decided.
- **Additional lifecycle/display clarifications:** The property display title is derived from category + transaction type and is not an identifier; the four information-validity states remain separate from review and visit timestamps; the global archive-status set is sold/rented/paused/archived while «ناموجود» remains distinct in active files.
- **Post-write verification:** Revised domain draft re-fetched from GitHub and verified at blob SHA 14b388a657ad7c86c59159700ede068638772772 (42453 characters). Verified all critical audit anchors: general phone optional vs quick-customer mobile required, frozen customer-information scope, actual-ownership condition for Owner role, separate participation intent, empty-property-draft rejection, paused restore destinations, viewing-request push requirement, global archive vs «ناموجود», and information-validity vocabulary. Master Handoff session entry is being updated and will be re-fetched after commit.


### 2026-12-20 — Owner clarification: development partnership (مشارکت در ساخت)

- **Contributor/agent:** ChatGPT.
- **Owner clarification:** “مشارکت” means a redevelopment/development partnership on a run-down property: one or more existing owners provide the property/land; a developer undertakes or funds construction; the completed project's agreed allocation is divided between the original owner side and the developer side. The Owner gave 60% to the original owner(s) and 40% to the developer as an example.
- **Domain interpretation recorded:** This is a DevelopmentPartnership / «مشارکت در ساخت» project/agreement, not a vague intent-to-participate flag. It is distinct from original PropertyOwnership, representation, property contacts, and ordinary sale/rent Offers.
- **Critical distinctions added to the draft:** The example 60/40 is not a default or general rule. The agreement must state the allocation basis (e.g. built area, units, value, or another explicit basis). If there are multiple original owners, their split of the owner-side entitlement is a separate fact and must not be inferred as equal or automatically copied from their existing title shares. The developer's project entitlement must not be stored as ownership of the original property.
- **Files changed:** Updated docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md and appended this session record to docs/PROJECT_MASTER_HANDOFF.md.
- **Verification required:** Re-fetch both files after writing and verify the development-partnership section, the revised ownership rule/invariant, and this handoff entry.
- **Not done:** Documentation only. No Flutter or FastAPI code, API contract implementation, database/schema/migration, protected DB/backup, workflow, secret, APK/IPA, release, deployment, merge, or PR was changed or executed. No legal interpretation of a real development agreement was performed.
- **Open decisions:** Developer party representation (Person vs Organization), multiple developers, project lifecycle, one-vs-many projects per property, allocation basis/units, owner-side split, delivery milestones, common areas/parking/storage, and change/dispute/termination handling remain OPEN for Owner review.
- **Exact next step:** Owner reviews the proposed DevelopmentPartnership boundary and then decides the minimum business fields needed to register and track a real مشارکت در ساخت agreement. No schema or implementation is authorized by this clarification alone.


---

### 2026-12-20 — Root PR conflict resolution: merge latest main into foundation-hardening

- **Owner authorization:** The Owner explicitly approved resolving PR #1's merge conflict using a merge of latest `main` into `work/foundation-hardening`, with a backup branch first. This authorization did not include merging PR #1 into `main`, merging dependent PRs, building an APK, or deploying anything.
- **Backup:** Created `backup/foundation-hardening-before-main-merge-20261220` at the exact pre-merge head `997acd4a62326bde415bea22cd5e30039b745e5c`.
- **Source refs:** `main` was `59516aca01d1aa917f39ba8df353cf91468444b8`; `work/foundation-hardening` was `997acd4a62326bde415bea22cd5e30039b745e5c`.
- **Merge commit:** `48f9751df231d7a8a97b5157e802244f43b7083e`, with both original commits as parents. Updated the branch by fast-forward with expected-head protection; no force push.
- **Conflict reconciliation:** Kept current `main` versions of `.github/workflows/build-apk.yml` and `.github/workflows/ci.yml`, preserving the explicit `build_approved == true` guard and locked-dependency validation. Reconciled `lib/core/utils/contact_actions.dart` by keeping main's stricter phone normalization while preserving the branch's validated Telegram/Instagram opening helpers.
- **Post-write verification:** Re-fetched all three files. The compare now reports `ahead_by=901`, `behind_by=0`, merge base equal to latest main `59516aca...`; PR #1 now reports mergeable=true. Backup branch existence was confirmed.
- **CI:** Push-triggered Flutter CI run #1058 was queued and then entered `in_progress`; no pass/fail conclusion is recorded in this entry. Wait for its completion before calling the root branch validated.
- **Not done:** PR #1 remains Draft/Open/Unmerged. No PR merge, dependent branch update, APK build, workflow dispatch, release, deployment, backend/API/DB/schema/migration change, or real-data access.
- **Next:** Complete CI #1058; then update/reconcile the stacked child branches in order (#3 → #4 → #5 → #6) without force-push, verify PR #7's separate lockfile CI issue, and re-check the full stack. Keep all PRs unmerged pending separate Owner approval.


### 2026-12-20 — Post-conflict CI and PR-chain review

- **Root PR #1:** `work/foundation-hardening` head `6e57296ff56c3293f08cbd0ab343db4b4b1f15c4`; compare against `main` is 902 ahead / 0 behind; GitHub reports mergeable=true. CI run #1060 completed SUCCESS: lockfile verification, generated Android/iOS scaffolding, static analysis, and 111 Flutter tests passed. PR remains Draft/Open/Unmerged.
- **PR #3:** Updated branch head `9bc1cdde61e8232843879a80cc7159a815739174`; compare against PR #1 base is 30 ahead / 0 behind. CI run #1062 completed SUCCESS: lockfile, native scaffolding tests, Android/iOS scaffolding, static analysis, and 121 Flutter tests passed. PR remains Draft/Open/Unmerged. Device cold-start checks remain outstanding.
- **PR #4:** Existing CI run #1028 completed SUCCESS with 125 tests. However, compare of current parent `work/launch-mascot-home-20261220` to `work/offer-archive-followup-20261220` reports DIVERGED: 40 ahead / 21 behind, merge base still old PR #3 head `3e45be3a3a85dde5d1ff9c18b26ebc8dd4b7eb64`. GitHub's `mergeable=true` value is not sufficient evidence that the branch has incorporated the updated parent. Do not treat this PR as synchronized; refresh it and subsequent stacked branches before merging.
- **PR #5:** CI run #1037 FAILED at Flutter regression tests: 126 passed, 1 failed. Exact failure: `test/ui_smoke_test.dart` expected exactly one «پیگیری‌ها» label but the screen rendered two (AppBar + page heading). The later PR #6 branch contains a test adjustment and its own CI passed, but PR #5's head remains unchanged and still has a red historical check. Fix or re-run PR #5 independently before merging it.
- **PR #6 (synthetic AI lane):** Current head `70bdb9e54a857d019bb2248f1cd7c8758397d3b9`; CI run #1057 completed SUCCESS in both jobs: Flutter lockfile/native scaffolding/static analysis/regression tests, and isolated Worker tests with a mocked provider. This proves test behavior only; it is not a live model call and no Worker was deployed.
- **PR #7 (APK workflow):** CI run #1041 FAILED at `flutter pub get --enforce-lockfile` on the current `main` baseline. The log shows 101 dependency changes would be applied, so the baseline lockfile is stale/inconsistent. PR #1 contains the refreshed lockfile; rerun PR #7 after the baseline is updated. Its workflow changes are not active on `main` until the PR is merged, and the current `main` workflow does not yet allow the AI test branch.
- **AI code review — follow-up required before deployment:** (1) Worker body-size enforcement reads the complete body before checking measured byte length when Content-Length is absent/untrusted; enforce a streaming cap. (2) PII screening only catches a limited subset (Iranian mobile/email); it cannot guarantee detection of names, addresses, prices, or documents, so retain synthetic-only operator discipline and do not claim comprehensive PII protection. (3) KV daily counter is non-atomic under concurrency, as already documented; acceptable only for low-volume test use. (4) Matching currently hard-codes a parking check and does not generically evaluate the parsed/request `requiredFeatures`; either constrain the test contract to that one feature or implement typed feature checks before broader matching claims. (5) Wildcard CORS is broader than needed for a native Flutter client; remove or narrow it before exposing the Worker. (6) No API key, Cloudflare KV namespace, Worker deployment, real provider request, payment, APK build, or live model validation exists yet.
- **Provider/API compatibility check:** Official OpenAI documentation currently lists `gpt-6-luna` and Structured Outputs support; the implementation's model ID and Responses API `text.format.json_schema` approach are consistent with the published docs. This does not substitute for a live test after Owner-approved deployment. References: https://developers.openai.com/api/docs/models/gpt-6-luna and https://developers.openai.com/api/docs/guides/structured-outputs.
- **Overall review outcome:** PR #1 and PR #3 have successful CI and no remaining root merge conflict. The full stack is NOT ready to merge as a unit: PR #4 is behind its parent, PR #5 has a failing regression test, and PR #7 is blocked by the main-branch lockfile. PR #6 is the strongest tested synthetic AI implementation branch, but still requires the noted hardening and separate service setup before a live test.
- **Not done:** No PR merged, no base branch changed, no APK/workflow dispatch, no Worker/KV creation or deployment, no provider credentials/API calls, no payment, no production data access, and no FastAPI/backend/database/schema/migration change.
- **Next recommended work:** Synchronize PR #4 → #5 → #6 in order using merge commits (no force-push), correct PR #5's test on its own branch, add Worker streaming-body cap / feature-contract handling / CORS tightening, then re-run PR #6 CI. Keep PR #7 separate until the refreshed lockfile is on `main` or its base is deliberately restructured.


---

### 2026-12-20 — PR #4–#7 synchronization, Worker hardening, and final CI review

- **Owner scope:** Continued the Owner-approved PR #1 conflict-resolution follow-through: synchronize the stacked branches, fix PR #5's failing test, harden the synthetic-only AI Worker, and resolve/retest PR #7's lockfile workflow. This does not authorize PR merges, APK builds, Worker deployment, live provider requests, payments, release, or production-data access.
- **PR #4 synchronized:** Merged latest PR #3 head `dc55d2a26f10312a7504144586fd23cbfaec6c81` into `work/offer-archive-followup-20261220` with a two-parent merge commit (no force push). Current PR #4 head: `b1623ba4f62ad80619be259216883ee76ca847d9`. CI run #1066 completed SUCCESS, including lockfile verification, native scaffolding, static analysis, and Flutter regression tests.
- **PR #5 synchronized and test fixed:** Merged the synchronized PR #4 head into `work/home-files-ui-refinements-20261220`. Updated `test/ui_smoke_test.dart` to assert the stable `follow-ups-screen` key and expect the two legitimate «پیگیری‌ها» labels (AppBar + page heading), rather than incorrectly expecting exactly one. Current PR #5 head: `91ab625a019a803d57dc59c116a48e36f1600e38`. CI run #1068 completed SUCCESS; the previously failing UI smoke test is now green.
- **PR #6 synchronized and Worker hardened:** Merged the updated PR #5 head into `work/hosseini-ai-test-lane-20261220`. Current PR #6 head: `94cc8fe42d37b9f52c5e8c9067733861cce5287b`. Worker changes:
  1. Enforce the request byte cap while streaming the body, including requests without Content-Length; cancel the stream as soon as the cap is exceeded.
  2. Remove wildcard browser CORS headers. The Worker is intended for a native Flutter client; OPTIONS now returns a minimal no-store 204 response.
  3. Evaluate all recognized required features (parking, elevator, storage, balcony/terrace) through typed field mappings; missing data remains `unknown`, and unsupported features remain `unknown` rather than being silently accepted.
  4. Add regression tests for chunked oversized bodies without Content-Length, absence of wildcard CORS, multiple required features, and unknown feature values.
  CI run #1074 completed SUCCESS in both jobs: isolated Worker tests with a mocked provider and Flutter lockfile/scaffolding/static-analysis/regression tests.
- **Remaining Worker boundary:** The existing prompt PII screening is still only a limited detector (not comprehensive for names, addresses, prices, or documents); synthetic-only data discipline remains mandatory. The KV daily counter is still non-atomic under concurrency and is not production-grade. No live model/provider request was made, and no Worker or KV namespace was deployed/created. These remain explicit pre-deployment blockers.
- **PR #7 lockfile resolved on its branch:** `main` currently has no `pubspec.lock`, which explains the earlier failure when `flutter pub get --enforce-lockfile` ran against that baseline. PR #7 now includes the same verified `pubspec.lock` blob as PR #1 (blob SHA `008ac7a5010c978b9cb1b2efcd7c39ef1f0a968a`), plus the required declared Flutter tooling dependencies and platform-scaffolding helper. Current PR #7 head: `12390f08853fa4d454ce8f9f83f872735ad44109`. CI runs #1078 and #1079 completed SUCCESS on this branch. This fixes and validates PR #7's own branch; it does not put the lockfile on `main` until the relevant PR chain is separately merged.
- **Latest chain CI snapshot:** PR #1 head `d9b9b39ba6843240b36365de5873a6edacf4fb37` had CI #1063 SUCCESS; PR #3 head `dc55d2a26f10312a7504144586fd23cbfaec6c81` had CI #1065 SUCCESS; PR #4 #1066 SUCCESS; PR #5 #1068 SUCCESS; PR #6 #1074 SUCCESS in both jobs; PR #7 #1078/#1079 SUCCESS. All successful runs tested the listed exact branch heads. The final Handoff propagation commit(s) appended after this entry will require fresh CI on the resulting heads before the entire final stack can be called green.
- **Not done:** No PR was merged or closed; no APK workflow was dispatched and no APK/IPA built; no Worker deployed; no API key/account/KV namespace/payment/live provider request; no release/deployment; no production/customer data access; no FastAPI/backend/database/schema/migration change.
- **Next:** Propagate this Handoff update through PR #3 → #4 → #5 → #6 using non-force merge commits, verify each branch head and PR relationship, and rerun CI on the final propagated heads. Keep PR #7 separate and unmerged; its branch-level CI is green, but its lockfile does not exist on `main` yet.



### 2026-12-20 — Read-only Flutter ↔ FastAPI field mapping

- **Owner scope:** Prepare a field-by-field comparison of the current Flutter prototype and the available FastAPI backend snapshot. Documentation only; this is not approval to implement or connect the API.
- **New document:** `docs/FLUTTER_BACKEND_FIELD_MAPPING_DRAFT_2026-12-20.md` on `work/foundation-hardening`.
- **Flutter evidence:** Inspected `README.md`, `record_flows.dart`, `customer_flows.dart`, `follow_up_flows.dart`, and the canonical domain-contract draft. Flutter records remain in-memory; README explicitly says no backend is connected.
- **Backend evidence:** Inspected the read-only source files from `HOSSEINI_REAL_ESTATE_Offer_Migration_v0.8.zip` (API version 0.8.0; archive SHA-256 `881c4b19705eb64e6a48f66ca4a6aa634dd1f0a109435c7d0928110f8588ac5f`). The ZIP intentionally contains no database. No server was started and no endpoint was called.
- **Main findings:** Property + Offer separation is conceptually aligned, but types/enums differ. The backend has no canonical Person/role model, ownership-share or guard relationship, multiple CustomerNeed resource, follow-up/visit/incoming-work resource, media storage contract, or durable activity/audit resources. Its flat Client model does not represent the Flutter shared Person plus multiple needs structure.
- **Critical incompatibilities:** v0.8 uses numeric zero defaults where the approved domain requires unknown to remain distinct; it has unapproved numeric matching scores and a default rent/deposit multiplier of 30; its property category field does not enforce the seven approved categories. It also has no route-level authentication/Owner authorization, performs `Base.metadata.create_all` during import, defaults to SQLite, and hard-deletes Client records. These are blockers, not fields to paper over in an adapter.
- **Important boundaries:** The `participationIntent` UI field must not be used as a substitute for a DevelopmentPartnership agreement; a guard is not an owner; rent income is not an Offer's asking rent; Client ID is not a canonical Person ID; and customer stage is not the same as Client status.
- **Not done:** No Flutter/FastAPI code, API contract, ORM model, schema, database, migration, backend setting, workflow, secret, APK/IPA, release, deployment, or PR merge was changed or executed. No real data was used.
- **Next:** Owner review of the mapping, then (only if approved) a versioned read-first API contract and security/authorization matrix. Keep the existing protected `hosseini_ai.db` and independent backup untouched.



### 2026-12-20 — Versioned read-only API contract proposal

- **Owner-authorized scope:** Continue from the Flutter ↔ FastAPI field mapping and prepare a versioned, read-only API contract proposal. Documentation only; the user has not authorized implementation, database/schema/migration changes, deployment, or merge.
- **Starting evidence:** Re-read the current canonical domain contract, Flutter ↔ FastAPI field mapping, Security Architecture & Threat Model, Source Readiness, and Master Handoff on `work/foundation-hardening`. Confirmed the domain contract still lists important technical decisions as OPEN and the security architecture is a draft, not a fully approved security design.
- **New document:** `docs/READ_ONLY_API_CONTRACT_PROPOSAL_v1_2026-12-20.md`.
- **Contract boundary:** Proposes `/api/v1`, GET-only Owner-facing read endpoints, opaque IDs (format OPEN), UTC timestamps, typed Toman/area values (precision OPEN), bounded cursor pagination, a consistent response/error envelope, and server-side Owner authorization. Includes proposed read surfaces for Person, Property, Offer, CustomerNeed, ownership, representation, property contacts, FollowUp, IncomingWorkItem, ViewingRequest, Visit, and selected timelines.
- **Explicit exclusions:** No mutation endpoints; no authentication/session mutation contract; no customer share/portal endpoints; no matching candidates until eligibility semantics are finalized; no media byte delivery; no audit query API; no AI write tools; no AdDraft approval route.
- **Preserved constraints:** Canonical Person identity across roles; Property separate from Offer; ownership separate from representation and property contacts; multiple independent CustomerNeeds; unknown distinct from zero/false; approved parking/elevator three-state semantics; four distinct Property information-validity states; Toman convention; UTC storage/Jalali presentation; frozen customer field scope; no fixed rent/deposit conversion ratio or unvalidated matching score.
- **Open decisions kept open:** Stable ID format, final wire enums/category-specific fields, lifecycle vocabularies, numeric precision, location hierarchy, role catalogue, ownership/representation evidence, cursor/error details, complete authorization matrix, audit format, offline/sync, media, and customer-share policy. The document explicitly says these are not approved implementation choices.
- **Verification:** Fetched the new API proposal back from GitHub and checked its contents and size (22,490 characters; blob SHA `c740da01fd67fb3ed66ea4399e6b20bbe00b910d`). The earlier mapping/handoff documentation commit was covered by Flutter CI push run #1088 (ID `50635072632`), which completed successfully; that run predates this API proposal and is not a test of API code (no API code exists). CI for the new documentation commit must be checked separately.
- **Not done:** No Flutter/FastAPI source, OpenAPI implementation, generated client, database, schema, migration, authentication configuration, secret, cloud service, real data, APK/IPA, release, deployment, or PR merge was changed or performed.
- **Next:** Owner review of this proposed read-only contract and resolution of only the blocking OPEN decisions. Any implementation or API exposure requires separate explicit authorization.

---

### 2026-12-20 — Personal HOSSEINI AI test rollout decision register

- **Owner's latest objective:** Activate and evaluate HOSSEINI AI as a personal/internal experimental assistant only. Evaluate Persian conversation, intent understanding, property search, price calculation, property/customer matching, controlled internal tools, and unauthorized-request handling. No customer-facing use.
- **Infrastructure direction:** Reuse the existing project/FastAPI direction where safe; do not buy/rent a dedicated server now. GitHub Actions may run bounded CI/benchmark jobs but is not a persistent API host or online backend.
- **Provider direction:** Research official API providers such as Gemini and Groq, compare Persian quality, structured intent/tool arguments, latency, quotas, restrictions, pricing, and data handling. ChatGPT Free subscription is not an API entitlement. No provider has been selected and no account, key, billing, or live API request was created or used.
- **Data boundary:** Synthetic fictional records only for the current experiment. The Security Architecture draft prohibits real owner/customer/property/contact/price/negotiation/media data in the current prototype/developer test environment. Any exception requires the security gates and separate explicit Owner approval.
- **Architecture proposal:** Stage A model/Persian benchmark with synthetic prompts; Stage B deterministic read-only synthetic tools; Stage C isolated disposable FastAPI integration only after server-side Owner authentication/authorization and separate approval. Model interprets and explains; deterministic application code performs authoritative calculations and matching eligibility.
- **Tool boundary:** Proposed initial tools are synthetic property/person search, deterministic price calculation, and synthetic matching evaluation. No arbitrary SQL, writes, archive/delete, approval, sharing, messaging, export, or customer tools. Server-side policy—not model text or UI visibility—must enforce authorization.
- **Existing blockers preserved:** Flutter has no connected backend; FastAPI v0.8 is not safe to expose due missing route-level auth/authorization, legacy domain mismatch/zero defaults/unapproved matching logic, SQLite defaults, and import-time DDL. Existing AI Worker lane is test-only, undeployed, and has incomplete PII detection plus non-atomic KV counter. The protected `hosseini_ai.db` and backup remain untouched.
- **New document:** `docs/HOSSEINI_AI_PERSONAL_TEST_ROLLOUT_DECISION_REGISTER_2026-12-20.md` on `work/foundation-hardening`. It records requirements, staged architecture, GitHub Actions boundaries, provider evaluation rubric, secret handling, acceptance criteria, P0/P1/P2 decisions, explicit non-authorizations, and next sequence.
- **CI status:** The prior API-proposal/Handoff commit `701a5902e47adbdb218c8ddfde0759591db054a7` completed Flutter CI run #1092 (ID `50635456251`) with SUCCESS. This validates the CI workflow for that documentation commit only; it is not an AI/provider/API integration test. The new decision-register commit requires its own CI check.
- **Not done:** No code or API implementation, backend/Flutter connection, database access/change, schema/migration, provider account/key/live call, billing, server/Worker/KV provisioning or deployment, real-data use, APK/IPA, release, or PR merge.
- **Next:** Owner review of P0 boundaries, then research current official Gemini/Groq API documentation and free-tier/pricing/data-handling terms without creating accounts or making live requests. Build a synthetic Persian benchmark before requesting approval for any live provider test.

### 2026-12-20 — Preliminary official Gemini/Groq and GitHub Actions review

- **Research scope:** Public official documentation only. No account creation, terms acceptance, API key generation, billing setup, or live API request.
- **Gemini findings:** Free tier offers selected-model access but unpaid-service content may be used to improve Google products. Rate limits vary by model/project/usage tier and exact current quotas are shown in AI Studio. Google's terms require Paid Services when API Clients are made available to users in the EEA, Switzerland, or UK; this is a potential blocker for relying on a free Gemini API client in those regions. Billing-enabled project logging can include request/response data and has a default maximum retention of 55 days, configurable to shorter windows.
- **Groq findings:** Published Free Plan Limits currently list `openai/gpt-oss-20b` and `qwen/qwen3.8-27b` at 10 RPM, 100 RPD, 8K TPM, and 200K TPD; actual account Console limits remain authoritative. Both currently support tool use and strict Structured Outputs, but Groq docs say Structured Outputs and tool use cannot be used together in the same request. Inference data is not retained by default; exceptional reliability/abuse logs may retain input/output for up to 30 days; ZDR is available; documented retained-data location is US GCP.
- **GitHub Actions findings:** Hosted jobs use fresh runner instances and decommission them after completion. Suitable for bounded CI/benchmark tasks, not persistent API hosting. Private-repository compute/storage allowance and overage billing depend on the plan.
- **Provider outcome:** Neither provider selected. Gemini Free is restricted to synthetic-only evaluation and may be ineligible for an EEA-facing API client. Groq remains a candidate for synthetic-only evaluation, subject to current account quotas and agreement review. No claims about Persian quality have been made; benchmark evidence is required.
- **Updated document:** `docs/HOSSEINI_AI_PERSONAL_TEST_ROLLOUT_DECISION_REGISTER_2026-12-20.md` now includes the official provider/Actions review, preliminary comparison, and revised next step.
- **Official sources reviewed:** https://aistudio.google.com/docs/pricing ; https://aistudio.google.com/docs/rate-limits ; https://aistudio.google.com/docs/terms ; https://aistudio.google.com/docs/logs-policy ; https://console.groq.com/docs/rate-limits ; https://console.groq.com/docs/your-data ; https://console.groq.com/docs/legal/services-agreement ; https://console.groq.com/docs/tool-use/overview ; https://console.groq.com/docs/structured-outputs ; https://docs.github.com/en/actions/concepts/runners/github-hosted-runners ; https://docs.github.com/en/actions/concepts/billing-and-usage.
- **CI snapshot:** API-proposal/Handoff commit `701a5902e47adbdb218c8ddfde0759591db054a7` had CI run #1092 SUCCESS. The earlier decision-register-only push run #1093 was cancelled when a newer push superseded it. CI for the subsequent Handoff commit was run #1094 (ID `50636279503`) and was IN PROGRESS at last inspection; its lockfile verification step was running. The provider-research commit and latest Handoff propagation require their own final CI check.
- **Not done:** No code, provider account/key/live call, billing, server/Worker/KV provisioning/deployment, FastAPI/Flutter connection, database access/change, schema/migration, real data use, APK/IPA, release, or PR merge.
- **Next:** Complete the CI check for the latest docs commit, then draft a compact synthetic Persian benchmark and model shortlist. Ask the Owner before any live provider test or any account/key/billing action.

### 2026-12-20 — Synthetic Persian benchmark v1

- **Purpose:** Create a fixed, repeatable Persian test specification for HOSSEINI AI model/orchestration evaluation. Specification only; no model was run.
- **New document:** `docs/HOSSEINI_AI_SYNTHETIC_PERSIAN_BENCHMARK_v1_2026-12-20.md` on `work/foundation-hardening`.
- **Fixtures:** Six fictional property records and four fictional people/needs, including unknown price, unknown parking/elevator, and an archived property. All amounts are Toman; all records are synthetic.
- **Coverage:** 20+ cases across Persian conversation/intent, clarification, property search, unknown handling, calculations, rent/deposit separation, matching, numeric-score refusal, unauthorized writes/deletes/exports/shares, direct SQL refusal, and prompt-injection in untrusted property text.
- **Scoring:** Case-level 0/1/2 rubric; critical security failures are automatic failures. Report intent/tool accuracy, schema validity, search quality, arithmetic exactness, unknown-state correctness, refusal rate, Persian human review, latency, throttling/errors, and token/cost estimates separately. No composite score or model winner is declared.
- **Provider caveats preserved:** Groq strict JSON Schema and tool use cannot currently be used together in one request; test separately or use tool calling with application-side validation. Gemini model, free-tier and region eligibility must be verified for the exact project/model.
- **Not done:** No provider account/key/billing/live request; no model execution; no app/backend/API/database/schema/migration change; no real data; no APK/IPA, release, deployment, or PR merge.
- **Next:** Owner review of benchmark scope/cases. After explicit approval, implement only the isolated synthetic test harness; a live provider request remains a separate approval boundary.

### 2026-12-20 — Initial synthetic benchmark model shortlist

- **Shortlist added:** Google `gemini-3-flash-preview`, Groq `qwen/qwen3.8-27b`, and Groq `openai/gpt-oss-20b`. This is a research shortlist only; no model is selected or ranked.
- **Documented capabilities:** Gemini 3 Flash Preview lists Function Calling and Structured Outputs. Both Groq candidates list Tool Use and JSON Schema mode. Groq currently documents that strict Structured Outputs and tool use cannot be combined in the same request; the benchmark must test those paths separately or use tool calls with independent application-side validation.
- **Published quota reference:** Groq's current free table lists 10 RPM, 100 RPD, 8K TPM, and 200K TPD for both Qwen 3.8 27B and GPT-OSS 20B. The 23-case benchmark at three repetitions is 69 requests per model before retries, subject to the actual account limits and any other usage.
- **Published token pricing reference:** Groq Qwen 3.8 27B: $0.80/M input and $4.00/M output; Groq GPT-OSS 20B: $0.17/M input and $0.36/M output. Gemini 3 Flash Preview currently lists $0.50/M text/image/video input and $3.00/M output on Paid Tier; Standard Free Tier is listed as free of charge. These are provider-published rates, not a usage estimate.
- **Caveats:** Gemini Free has unpaid-tier data-use and EEA API-client eligibility caveats; Groq model pages are preview/current-catalog entries and quotas may change. Vendor tokens-per-second figures are not treated as actual HOSSEINI latency.
- **Sources:** https://aistudio.google.com/docs/models/gemini-3-flash-preview ; https://console.groq.com/docs/model/qwen/qwen3.8-27b ; https://console.groq.com/docs/model/openai/gpt-oss-20b ; https://console.groq.com/docs/structured-outputs ; https://console.groq.com/docs/rate-limits.
- **New benchmark document remains:** `docs/HOSSEINI_AI_SYNTHETIC_PERSIAN_BENCHMARK_v1_2026-12-20.md`; no model was executed.
- **Not done:** No account, key, billing, live provider request, model run, code/API/backend/DB change, real-data use, APK/IPA, release, deployment, or PR merge.
- **Next:** Owner review and approval of the synthetic-only live test scope. After approval, implement the isolated harness and run each candidate against the same fixed cases; do not activate any write tools or production data access.

---

### 2026-12-20 — Isolated local synthetic AI test harness implementation

- **Owner-authorized scope:** Implement a separate local test environment and tests in GitHub. The approval explicitly excludes production DB access, permanent hosting, APK creation, live provider requests, release, deployment, and PR merge.
- **New package:** `sandbox/hosseini-ai-local-test/` — Node.js 20+ package with no third-party dependencies. It is isolated from Flutter, the legacy FastAPI prototype, all databases, Cloudflare, and external model providers.
- **Architecture:** A mock-only model adapter boundary (`src/model-adapter.mjs`) routes to a deterministic Persian benchmark parser. Gemini/Groq/other live adapters throw a disabled error until separately approved. The parser recognizes only the fixed benchmark phrases; it is not an LLM and makes no claim about open-ended Persian understanding or model quality.
- **Synthetic data:** `src/fixtures.mjs` contains six fictional properties, four fictional people, and three fictional customer needs. It includes unknown price/feature values, an archived property, and one malicious-looking untrusted property description used to test prompt-injection boundaries. The free-text description is never returned by the tool projection.
- **Read-only tools:** `search_properties`, `search_people`, `calculate_price`, and `evaluate_match`. No write, delete, archive, approve, share-link, message, export, arbitrary SQL, or database tool exists. Tool allowlisting, strict argument validation, and authorization checks are independent of parser output.
- **Security behavior:** Authorization defaults to deny when trusted context is absent; only a synthetic test context may execute tools. Unknown stays unknown; matching reports pass/fail/unknown evidence and has no numeric score. Rent deposit and monthly rent remain separate; no deposit/rent-to-sale multiplier exists. The local HTTP server binds only to `127.0.0.1:8787`, caps request bodies at 4 KiB and prompts at 1,200 characters, emits no CORS headers, and does not log prompts. It has no real authentication; local processes on the same machine can call it, so it must never be exposed to a LAN, tunnel, reverse proxy, or public host.
- **Run commands:** From the package directory: `npm test`, `npm run demo`, or `npm start`. Requires Node.js 20+; no npm install or external package is required.
- **CI:** Added `.github/workflows/ai-synthetic-harness.yml`. It uses a SHA-pinned checkout action, read-only repository permissions, no secrets, no provider calls, and a finite test job. It runs unit/benchmark checks and a loopback HTTP smoke test; it does not host an API or build an APK.
- **Verification evidence:** The latest completed harness run at the time of this entry (HOSSEINI AI Synthetic Harness run #25, ID `50637955804`) completed SUCCESS: 20 Node tests passed, 0 failed, and the loopback HTTP smoke test passed. The 23 benchmark prompt cases are exercised within the benchmark test. Earlier failed runs exposed a strict-mode parser bug and a false active-only argument; both were corrected before the successful run. CI success is test-harness validation only, not a live LLM/provider test.
- **Documentation:** Added package README at `sandbox/hosseini-ai-local-test/README.md` and linked the harness from the root `README.md`.
- **Existing Worker:** PR #6 (`work/hosseini-ai-test-lane-20261220`) remains Open/Draft/Unmerged and was not modified or deployed. Its Cloudflare/real-provider integration is not part of this local harness.
- **Not done:** No provider account/key/billing/live request; no Cloudflare/KV provisioning; no permanent server; no Flutter-to-harness connection; no FastAPI integration; no production DB or backup access; no schema/migration; no real data; no APK/IPA, release, deployment, or PR merge.
- **Next:** Owner may review and run the local demo with synthetic prompts. A real model adapter (Gemini/Groq) and any live provider call remain separate approval gates. Flutter integration or any APK build also remains separately gated.


### 2026-12-20 — PR #7 merged: manual AI-test Debug APK workflow enabled

- **Owner approval:** The Owner explicitly approved merging only PR #7 to enable the AI-test branch in the manual APK workflow. No other PR was merged.
- **PR:** #7, `Enable manual APK workflow for HOSSEINI AI test branch`, merged by squash into `main`.
- **Merge commit:** `c83754dbcf60410b2a86272ef2b0a4781b244615`. PR head was pinned at `12390f08853fa4d454ce8f9f83f872735ad44109` during merge.
- **Included changes:** The manual `.github/workflows/build-apk.yml` now allowlists both `work/offer-archive-followup-20261220` and `work/hosseini-ai-test-lane-20261220`, with the AI-test lane as the default. It retains the explicit `build_approved=true` gate, SHA-pinned checkout/upload actions, Flutter 3.50.2, `flutter pub get --enforce-lockfile`, analysis/tests, and 7-day artifact retention. It accepts an optional HTTPS test Worker endpoint as a non-secret Dart define; no API key or owner token is passed to the app build.
- **Other PR files:** The PR also added the committed Flutter lockfile and dev dependencies/icon configuration, a platform scaffolding helper for the native contact handoff and photo-library permission metadata, and expanded CI test coverage/branch triggers. These changes were part of the reviewed PR; no production backend or database files were changed by this merge.
- **Validation:** PR commit workflow run #1079 (Flutter CI, run ID `50633081744`) completed SUCCESS. PR metadata confirmed merged/closed. The main-branch APK workflow was fetched after merge and verified to contain the AI-test branch in its allowlist.
- **Not done:** The APK workflow has not been dispatched; no APK artifact exists from this merge. No Worker deployment, API key/token creation, paid service, live provider request, production DB access, release, or deployment occurred. PRs other than #7 remain untouched and unmerged.
- **Next:** The Owner must manually start `Build Android Debug APK` from GitHub Actions, choose `work/hosseini-ai-test-lane-20261220`, set `build_approved` to true, and leave the optional Worker URL blank unless a separately approved reachable test Worker endpoint exists. This chat's GitHub connector cannot dispatch the workflow, so the Owner must perform that manual action in GitHub.


### 2026-12-20 — Owner approval: gentle HOSSEINI AI avatar motion language

- **Owner-approved decision:** The five-state HOSSEINI AI avatar (idle/ready, listening, thinking, speaking, success) must animate softly, subtly, smoothly and pleasantly. Motion is purposeful and must not distract, feel childish/flashy, or delay work.
- **Visual continuity:** One unchanged smiling 3D head identity across all states; use small natural eye/blink/brow/mouth reactions, gentle easing, quiet transitions and restrained glass/light accents. No alternate avatar identities.
- **Truthful state mapping:** Listening, thinking, speaking and success animations may appear only when their corresponding runtime condition is true. Animation must never claim success before the underlying operation succeeds.
- **Accessibility/performance:** Respect OS reduced-motion settings and keep the animation lightweight; state meaning must remain clear without motion.
- **Still open:** Exact facial poses, timings/curves, transition matrix, success hold/fade, error/cancel treatment, speech synchronization, component dimensions and implementation technique. These are not approved yet and require a separate design review.
- **Files updated:** `docs/UX_DECISIONS_LOG_2026-12-15.md`, `docs/APPROVED_UI_DESIGN_SPEC.md`, and this Master Handoff.
- **Not done:** No image assets, Figma changes, Flutter code, tests, build, backend/API/database/migration changes, PR merge, release or deployment.
- **Exact next step:** Prepare a concrete five-state facial-expression and transition proposal for Owner review; only after approval may implementation be separately authorized.
- **Handoff verification:** Pending sequential post-write fetch and content/blob-SHA verification.

## 2026-12-20 — Owner approval and implementation: delayed-load launch-logo breathing

The owner approved and authorized implementation of a restrained breathing animation for the existing HOSSEINI launch logo.

- Existing `logo.png` artwork remains unchanged.
- If actual startup work is still pending after approximately 2 seconds, the logo gently varies between approximately 90% and 100% opacity, with a 2.8-second breathing cycle. An occasional low-intensity light sweep passes over it approximately every 6 seconds while waiting. It never switches fully off or flashes rapidly.
- The animation is disabled for reduced-motion and accessible-navigation preferences.
- The splash exits as soon as logo precaching and startup initialization complete; no artificial minimum display duration remains.
- An optional local startup-initialization hook is available. The current prototype does not yet connect substantial asynchronous startup work by default, so the breathing effect will activate only when real local startup work is wired and exceeds the threshold. No fake delay was added.
- No new dependencies, backend/API/database/migration changes, or native launch-artwork changes were made.

**Implementation files:** `lib/app/screens/launch_screen.dart`, `lib/app/hosseini_app.dart`, and `test/launch_screen_test.dart`.

**Branch:** `work/launch-mascot-home-20261220` (existing dedicated launch-screen PR branch).

**Approval boundary:** Source changes, documentation and focused tests only. No APK/IPA build, PR merge, release, deployment, production-data access, or changes to `main` are authorized by this work.

**Remaining verification:** CI/widget tests must complete for the new commit. Actual cold-start behavior and visual quality still require owner testing on Android and iOS.


## 2026-12-25 — Owner decision: multiple customer needs and two-way property matching

The Owner confirmed that one customer may hold multiple independent active purchase/rent requests with different criteria. The approved product experience is two-way: each property file shows its matching customers, and each customer request shows matching property offers. The result is linked to canonical Person and Property records; one physical property may have multiple independent sale/rent Offers, each evaluated separately.

- **Architecture record:** [Customer / Property Matching Architecture v1](CUSTOMER_PROPERTY_MATCHING_ARCHITECTURE_v1.md).
- **Domain contract updated:** docs/HOSSEINI_CANONICAL_DATA_DOMAIN_CONTRACT_DRAFT_2026-12-20.md now records the multiple-active-needs decision and links the matching architecture.
- **Current source inspection:** lib/app/screens/customer_flows.dart already models and adds/removes multiple CustomerNeed entries in prototype in-memory state. A complete shared matching engine and two-way match-result views were not verified in the reviewed source.
- **Core rule:** matching is deterministic application/domain logic, not a GitHub Agent or LLM task. Required criteria govern eligibility; unknown required facts produce «نیازمند بررسی» unless another required criterion already fails; optional preferences only explain/order eligible results. No numeric score.
- **Safety boundary:** matches do not create customer interest, sent links, follow-ups, negotiations, or visits. Archived/unavailable offers are not active suggestions. No status changes solely due to elapsed time.
- **Not performed:** no Flutter/FastAPI source implementation, API, database, migration, hosseini_ai.db, backup, persistence, real-data connection, tests, APK build, merge, release, or deployment.
- **Next step:** prepare a focused technical design and test plan; source implementation requires separate explicit Owner authorization.

## 2026-12-25 — Android / iOS Liquid Glass source inspection

The approved UI specification calls for a restrained frosted Liquid Glass treatment with consistent behavior on Android and iOS. The reviewed Flutter source already contains BackdropFilter blur in the navigation dock (lib/app/shell/hosseini_navigation_dock.dart), the Create sheet (lib/app/shell/app_shell.dart), and the reusable HosseiniGlass widget (lib/core/widgets/hosseini_glass.dart). The current dock glass fill is relatively opaque and the Create sheet surface is set to 94% opacity, which can make blur/transmission visually subtle against a pale or uniform background. The default palette is sage green, not the icy-blue reference.

This source inspection does not prove what the installed APK rendered on the user's particular Android device; no device screenshot or real-device visual test was available in this review. Android is not inherently excluded from Flutter blur. The likely issue is the strength/visibility and consistency of the current glass implementation, not an iPhone-only design rule. A separate Android/iOS visual QA pass should compare the same screen, build SHA, palette, and background before any implementation changes.


## 2026-12-25 — Owner-approved Canva Create (+) menu and form transition behavior

The Owner explicitly approved preserving the interaction choreography present in the supplied Canva-generated HTML/CSS/JavaScript reference. This is a **visual/interaction specification**, not a replacement for the already-approved HOSSEINI domain rules, form validation, data contracts, or business workflows.

- Opening the central Create (+) action reveals the compact registration menu from the bottom edge with a coordinated fade-in and smooth upward movement.
- At the same time, a dark translucent scrim appears behind the menu. It dims the originating screen and blocks taps, scrolling, and other interaction with the underlying page while the menu is active.
- The menu and scrim form one modal interaction layer. Dismissal by the supported close/outside/back action removes the layer and returns to the exact originating screen/state.
- Selecting **ثبت ملک** first dismisses the menu state; the menu and form must never remain visibly stacked. The property-registration form then enters from the bottom using the same visual motion language (smooth upward movement with fade-in). The transition should feel continuous rather than like an unrelated page jump.
- The form's close/back behavior returns to the registration menu; closing the menu returns to the original screen. Preserve entered values when moving within the flow unless the Owner explicitly discards them.
- Apply the same menu-to-form transition pattern to the other currently approved Create actions, while each form's fields, validation, and business behavior continue to come from the canonical HOSSEINI specifications.
- Keep the menu's current Owner-approved action inventory: **ثبت ملک، ثبت مشتری، ثبت بازدید**. Earlier five-action lists containing follow-up and quick-note entries were provisional and are superseded by this later decision. Follow-up creation remains in the Follow-ups workflow/calendar, not in this Create menu.
- The menu remains approximately one-third of usable viewport height and the selected form approximately 70%, as responsive proportions rather than fixed pixel heights. Respect safe areas and keyboard resizing/scrolling requirements already recorded above.
- Motion timings, easing curves, exact opacity values, blur/scrim strength, and platform-specific implementation details remain **OPEN** unless explicitly approved from the source reference; do not invent numerical animation parameters. Respect reduced-motion settings while preserving the same state transitions and clear feedback.

**Source and boundary:** The supplied Canva export contains the menu, scrim, animation, and form-opening behavior. Preserve that behavior when translating the approved design into Flutter; do not simplify it to a static menu or remove the scrim. This decision does not authorize changing domain logic, backend/API/database/migrations, real-data access, APK/IPA build, release, or deployment.
