# HOSSEINI REAL ESTATE — Approved UI Design Decisions

Status: approved design direction; implementation is incremental and remains subject to review.

Latest detailed owner-approved decisions from the 2026-12-15 UX discussion are recorded in [UX_DECISIONS_LOG_2026-12-15.md](UX_DECISIONS_LOG_2026-12-15.md). That log captures the Files workspace, property-detail sections and gestures, property-registration wizard, selectable/free-text field rules, compact Wheel Picker behavior, and the confirmed seven-category taxonomy. The owner explicitly confirmed that مستغلات and ویلایی are separate categories; the earlier spelling "مستقلات" in the six-tile draft was an error.

## Visual direction
- Primary visual reference: Aurex Living Real Estate Mobile App by Orbix Studio (Dribbble shot 27326789).
- Use a luxury, minimal, light visual language with restrained dark surfaces, high-quality property photography, clean typography, generous spacing, and carefully controlled glass/blur surfaces.
- Do not copy Aurex screen-for-screen. Aurex is a customer-facing property discovery app; HOSSEINI is a professional real-estate work tool.
- Motion language is inspired by recent iOS interaction principles: continuous transitions, natural easing, subtle depth, responsive gestures, and no animation that delays work. Keep motion consistent on Android and iOS and respect reduced-motion preferences.

## App identity, icon, and launch
- The original HOSSEINI 3D smiling head is the assistant's identity. Preserve its recognizable hair, face, and original smile exactly; do not substitute a generic avatar or change the smile.
- The assistant visual combines the original head artwork with a restrained transparent-glass orb and subtle internal light.
- The same head identity is the app launcher icon on the phone and the central symbol on the launch screen.
- Launch screen: plain uncluttered background, centered assistant head/orb only, no title, brand text, slogan, or extra decoration. Use one short, subtle animation and transition promptly to Home. Do not force a long splash delay.
- Assistant is a small floating entry point on every app page, not a bottom-navigation destination. Assistant states may later include ready, listening, processing, and speaking; their final motion details remain to be designed.

## Main navigation — owner-approved (2026-12-15)
The Home screen bottom navigation has five positions, in this exact order: Home (خانه), Files (فایل‌ها), centered Create (+ / ثبت), Customers (مشتری‌ها), and Follow-ups (پیگیری‌ها). Follow-ups is an independent navigation destination. Its detailed content and workflows are intentionally deferred until a later design discussion; do not assume its final feature set yet.

The Create sheet is a restrained blurred/glass panel with a dimmed background and five actions: add property, add customer, record a visit, add a follow-up, and quick note. Calendar belongs inside Follow-ups, not as a separate navigation tab.

## Home
- Keep the dashboard minimal, but never hide important operational information.
- Show the Jalali date and weekday with a calendar entry point.
- Daily agenda, important follow-ups, recent/selected files, and customers needing attention are the core sections.
- If the daily agenda is empty, use a quiet empty state with the HOSSEINI assistant character; do not show fabricated data.
- No permanent AI suggestion card and no decorative KPI/statistics cards. Show AI suggestions only when there is a real, actionable suggestion or warning.

## Files
- Search first; allow global search and an option to restrict search to current filters.
- Sale and rent are transaction filters, separate from the seven property categories: اداری (administrative), تجاری (commercial), مسکونی (residential), کلنگی (old/redevelopment), مستغلات (income-producing properties), ویلایی (villas/independent homes), and زمین (land).
- مستغلات and ویلایی are separate categories in the UI, domain model, and filters. Never merge villas into مستغلات.
- Use the correct Persian spelling مستغلات; the earlier draft spelling مستقلات was incorrect.
- Keep all seven category tiles visible, including zero counts. Category counts must follow active filters and their scope must be clear.
- Keep the category-specific schemas and filters for مستغلات and ویلایی separate.
- Results support both image-card and compact-list views. Advanced filters live in a separate panel; active filters appear as removable chips.
- Suggested sort options: newest, recently updated, price, and area. Keep the first view uncluttered.
- One physical property can have multiple independent offers (sale/rent). Filtering by transaction filters offers; it must not duplicate property records or couple offer statuses.

## Property detail
- Large hero photo with dark gradient and title/location/price overlay; bright information cards below.
- Keep property, owner relationships, and transaction offers distinct.
- Primary actions: edit, record visit, share, more. More includes add sale/rent offer, property status, note, history, owner management, and archive.
- A card photo should transition into the detail hero where technically practical.

## Customers
- Customers replace the old People label in navigation.
- Quick creation is launched from Home → Create (+) → Customer and opens in the same approximately 70%-height responsive bottom sheet used by other selected Create actions. The form itself remains a direct single-page intake: required name and mobile first, followed by optional customer-interest details. Further profile enrichment can happen later from the canonical person profile; follow-up work belongs to the separate Follow-ups workflow.
- Preserve phone-number history; do not merge identities by phone alone.
- Customer stages are distinct from priority/activity. Each customer has a unified timeline.
- Per-customer expiring links retain independent history. Link opened is not proof of interest; interest or follow-up request is recorded only when the customer explicitly acts.
- Link activity reporting should be privacy-conscious and avoid inferring intent from time spent on a page.

## Follow-ups
- Contains calls, reminders, visits, negotiations, and the calendar. Calendar is not a separate tab.
- Keep customer stage, follow-up urgency, and property status separate.

## Safety and implementation boundaries
- The current repository is an early Flutter UI prototype with mock/in-memory data. Do not connect real customer/property data.
- Preserve the existing property/person form validation and matching regression behavior while changing navigation and visual presentation.
- Do not modify the approved reference database, backend, or migrations during UI work.
- No merge, production deployment, or release without explicit owner approval.


## Shared people directory and role-based lists — approved direction (2026-12-15)

- Use one canonical person record shared across the app, not separate duplicated contact books for owners, customers, guards/caretakers, representatives, and other contacts.
- Add an Owners (مالکین) view in the Customers/People area. Role-based lists are filtered views of the same people directory.
- A person can have multiple roles and appear in multiple lists; opening the person from any list opens the same record.
- In property registration, show one default owner card and an explicit "افزودن مالک دیگر" action. Select an existing person or create a new person in the same flow.
- Name entry suggests matching people and their known phone numbers; phone entry suggests the associated person. Require explicit selection for ambiguous matches and never silently merge identities based on name or phone.
- Keep representative/contact records distinct from owners. Multiple ownership shares are supported, but shares are optional, never inferred or auto-adjusted, and totals are validated without silent correction.
- Keep property-specific negotiations and activity in the property/transaction context, while person-specific contact history remains on the shared person record.


## Person profile and quick communication — owner-approved direction (2026-12-15)

- The shared person profile supports an optional photo; use a neutral default avatar when no photo exists.
- Include communication details when available, including phone numbers and WhatsApp/Telegram contact information.
- Provide quick actions for call, SMS, WhatsApp, and Telegram. Each action opens the corresponding native app/action for the explicitly selected contact detail.
- Do not infer WhatsApp/Telegram ownership from a phone number alone. Messenger account details must be explicitly associated or verified; do not guess when multiple numbers/accounts exist.
- Exact profile layout, messenger data model and verification flow, and fallback behavior when an app is unavailable remain open for design.


## Person profile header — owner-approved (2026-12-15)

- Use a compact identity header with a back control, optional person photo/default avatar, name, role labels, a concise secondary detail when available, and an edit affordance.
- Place call, SMS, WhatsApp, and Telegram quick actions immediately below the identity row.
- Keep the header compact and immediately useful; do not require scrolling to reach the primary communication actions.


## Person profile content layout — owner-approved direction (2026-12-15)

- Below the compact identity and quick-communication header, use one vertically scrollable profile page with compact expandable/collapsible sections rather than separate topic tabs.
- Give upcoming appointments and near-term actions prominent placement near the top.
- Show relevant role-based sections in the same shared profile:
  - Customer: sent property links, arranged/completed visits, recorded requests/interests, negotiations, and follow-up history.
  - Owner: owned properties with a "view all properties" action, completed transactions with concise factual summaries, property-related negotiations/offers, and upcoming appointments.
  - Multiple roles: show all applicable sections without creating duplicate person profiles.
- Shared content can include notes, contact history, and activity history.
- Match the established HOSSEINI visual system in typography, spacing, cards, surfaces, and motion. The profile must feel native to the app, not like a separate visual module.
- Treat this as the initial approved direction. Review it after practical use; future refinements may be proposed and approved separately.
- Exact section order, fields, empty states, and navigation details remain open.

## Person profile section order and outgoing call history — approved direction (2026-12-15)

- Keep the first release of the person profile focused; avoid adding CRM complexity before practical use validates the need.
- Initial section order below the identity/communication header:
  1. Upcoming appointments and near-term actions.
  2. Role-specific information (customer and/or owner sections as applicable).
  3. Communication and follow-up history.
  4. Internal notes.
  5. Important profile activity/history.
- Treat this as the initial usable arrangement; refinements can be proposed after real use and approved separately.
- When a user initiates an outgoing call through the app's person-profile call action, record an event in that person's history when the selected number is handed off to the native phone/dialer flow.
- Store at least the date/time and destination number used, linked to the correct person.
- Label this accurately as an initiated call attempt/handoff. Do not claim that a call connected, was answered, or completed merely because the dialer opened.
- Record a connected/completed outcome only if a reliable, permitted platform signal is available; otherwise leave the outcome unknown.
- This covers calls initiated from within the app only; it does not authorize or imply automatic logging of external calls.
- Validate Android/iOS API and permission constraints during technical design. Do not promise call duration or answer detection without confirmed platform support.

## People directory list ordering — owner-approved (2026-12-15)

- Present people as one continuous, phonebook-style list; do not separate newly created people from active customers into different sections.
- Default sort is by most recent meaningful activity/update, descending. A newly registered person appears near the top; when the user later updates their information or records a meaningful action such as scheduling a property visit, that person moves upward based on the latest activity.
- Keep rows compact and readable, with useful context such as role and latest activity rather than large image cards.
- Retain search and role filters (All people, Customers, Owners, Other people).
- The people directory is a quick directory/profile entry point, not a replacement for the dedicated Follow-ups workflow or property/customer matching workspace.
- The exact event taxonomy that updates the activity timestamp must be defined carefully; passive views and incidental background reads must not reorder the list.

## Quick customer creation from Home — owner-approved (2026-12-15)

- Launch quick customer creation from the Home screen's existing Create (+) action.
- Initial fields: name, phone number, budget, desired property-area range (متراژ), preferred location/area (محدوده), and company or occupation (شرکت یا شغل).
- Only name and phone number are required to save the initial customer record.
- Budget, desired area range, preferred location, and company/occupation are optional; their absence must not block registration.
- Support saving with only name and phone number, with remaining details editable/completable later in the shared person profile.
- Connect the created customer to the canonical shared people directory. Show relevant existing-person/phone matches and require explicit user choice; never silently merge or overwrite identities by name or phone alone.
- Exact input controls, budget/area data structures, and location option inventory remain open for later refinement.

### Quick customer save and profile editing — approved (2026-12-16)

- After saving a quick customer from Home, provide two clear actions: **ذخیره و بازگشت** (return Home) and **ذخیره و تکمیل پروفایل** (open that person's profile).
- The person's profile remains accessible and editable from the Customers section as well; completing the profile immediately after quick creation is optional.
- Both entry points open and edit the same canonical person record. Never create a duplicate profile or silently merge/overwrite identities based only on name or phone.


### Quick customer form structure — approved (2026-12-16)

- Use a standalone, single-page form rather than a compact modal or bottom sheet.
- Organize the form into two clear groups: **اطلاعات ضروری** first (full name and phone number), followed by **اطلاعات تکمیلی** (budget, desired area range, preferred location/area, and company/occupation), with the latter clearly marked optional.
- Keep quick creation direct and avoid a multi-step form. Missing optional values must never prevent saving.
- Keep the save action readily accessible. On successful save, use the approved next-step choices: **ذخیره و بازگشت** or **ذخیره و تکمیل پروفایل**.
- Only the structure and information hierarchy are approved at this stage. Defer visual styling decisions—including colors, glass effects, icons, animation, and detailed visual polish—until the Home-screen Create (+) flow is designed, then style the form consistently with the app.


### Duplicate phone handling in quick customer creation — approved (2026-12-16)

- Treat name and phone as the primary identity-validation fields.
- When the entered phone number matches an existing person record, prevent creation of a new person and show the existing person's profile/match clearly.
- Provide an action to open/view the existing profile and an action to return to the form to correct the phone number.
- Never silently merge or overwrite records, and do not create a duplicate person record for the matched phone number.
- Exact name normalization, phone formatting, international-number handling, and exceptional shared-number cases remain open for later definition.


### Name validation and similar-name suggestions — approved (2026-12-16)

- Full name is required and cannot be empty or whitespace-only.
- Safely trim leading/trailing whitespace and normalize repeated spaces for comparison/display; do not otherwise rewrite the entered name silently.
- Reject a name value made up only of digits.
- If similar existing names are found, show them as suggestions with useful identifying context for the user to review.
- Similar names alone must not block creation. Never automatically merge or overwrite records based on name similarity; two different people may share a name.
- The exact similarity algorithm, Persian character normalization, and punctuation/compound-name rules remain open for later definition.


### Mobile-only phone validation — approved (2026-12-16)

- The quick customer form accepts mobile numbers only. Landline numbers are not accepted in this field.
- Validate supported Iranian mobile formats; the proposed domestic format begins with 09. Exact accepted formats and any international mobile-number support remain to be specified before implementation.
- Normalize equivalent formatting for comparison, including Persian/Arabic and Latin digits and harmless spaces or hyphens, so duplicate detection works across presentation variants.
- Do not use cosmetic normalization to make an invalid number pass validation.
- If a normalized mobile number already exists, apply the approved duplicate flow: prevent new-person creation, show the existing profile, and offer opening it or returning to correct the number.


### Desired property-area range — approved (2026-12-16)

- Represent desired property area using optional minimum and maximum inputs.
- Allow minimum-only, maximum-only, both values, or both empty.
- When both values are present, validate that minimum is less than or equal to maximum; otherwise explain the issue and prevent saving until corrected.
- Leaving both area fields empty must not prevent customer creation.


### Customer preferred locations — approved (2026-12-16)

- Preferred location is optional and must support multiple selections for a single customer.
- Use searchable options to make selecting several known areas practical.
- Allow a user-entered custom area when the desired location is not available in the predefined list.
- An empty location selection must not block customer creation.
- The canonical area taxonomy, hierarchy, aliases/normalization, and downstream matching behavior for custom entries remain open for later definition.


### Customer company or occupation — approved (2026-12-16)

- Provide one optional free-text field for company name or occupation/title.
- Do not impose a predefined company or occupation picker in the first version.
- Allow the field to remain empty without blocking customer creation.
- Keep the interaction simple; defer any structured employer/occupation directory or advanced employment model.


## Quick customer creation — reconciled end-to-end behavior (approved, 2026-12-16; presentation superseded 2026-12-16)

This section is the consolidated UI behavior reference for the Home quick-customer flow. Its earlier standalone presentation wording is superseded by the owner's later explicit decision below. This document does not authorize implementation.

### Entry and form hierarchy
- Home → central Create (+) → add customer.
- The action panel transitions to the selected customer form in the general approximately 70%-height responsive bottom sheet; do not stack both surfaces.
- The form content remains a direct single-page intake, not a multi-step form.
- First group: **اطلاعات ضروری** — full name and mobile number.
- Second group: **اطلاعات تکمیلی** — budget range, desired property-area range, preferred locations, and company/occupation. Mark every field in this group optional.
- Keep the form direct, without a multi-step quick-create flow. Saving with only a valid name and mobile number must be possible.

### Field behavior
- **Full name:** required; reject empty/whitespace-only and digits-only values. Trim outer whitespace and normalize repeated spaces safely. Show similar-name suggestions, but do not block creation based only on name similarity or merge records automatically.
- **Mobile:** required; mobile only, no landline. Validate supported Iranian domestic mobile formats (proposed domestic form starts with 09). Normalize Persian/Arabic and Latin digits plus harmless spaces/hyphens for duplicate comparison; normalization must not legitimize invalid input.
- **Duplicate mobile:** before creating, check the normalized number against the shared people directory. If a match exists, prevent new-person creation and show the existing profile. Provide **مشاهده پرونده موجود** and **بازگشت و اصلاح شماره** actions. Never silently merge, overwrite, or create a duplicate record for the same matched number.
- **Budget:** optional minimum/maximum range in Toman. Either bound may be supplied independently, both or neither. Validation for reversed bounds remains open; do not silently swap values.
- **Desired area:** optional minimum/maximum range in square metres. Either bound may be supplied independently, both or neither. If both are present, minimum must be less than or equal to maximum; otherwise show a clear error. Empty values do not block save.
- **Preferred locations:** optional searchable multi-select, plus free entry for custom areas not in the predefined list. Do not silently substitute another area. Empty selection does not block save.
- **Company/occupation:** one optional free-text field; no mandatory predefined list in v1.

### After save and profile access
- On successful save, show **ذخیره و بازگشت** (return Home) and **ذخیره و تکمیل پروفایل** (open the saved person's canonical profile).
- The same profile is accessible and editable from Customers later. Both paths must edit the same canonical person record, never a separate quick-customer copy.
- Similar-name suggestions are advisory. A duplicate normalized mobile number blocks creation and routes the user to the existing profile or back to correct the number.

### Deferred details and scope
- International mobile-number support, exceptional shared-number cases, exact name-similarity and Persian normalization algorithms, budget reversed-range validation, area taxonomy/aliases, and matching treatment of custom areas remain open for later design/technical specification.
- The consolidated behavior above defines UX only. No code, database, API, migration, or deployment change is implied.

## Quick customer creation — owner clarifications and superseding decisions (2026-12-16)

This addendum supersedes any conflicting quick-customer wording above, including the earlier rule that a duplicate phone number must block creation.

### Offline save and synchronization
- Allow the customer to be saved while offline to the device's encrypted local store.
- Keep the record queued/pending synchronization and sync it to the server automatically when internet connectivity returns.
- Never lose the locally saved record because connectivity is unavailable. Follow the app-wide no-silent-overwrite rule: record synchronization conflicts and require explicit owner resolution where needed.
- Exact pending/sync status presentation, retry behavior, and conflict-resolution UI remain open for later design/technical work.

### Mobile numbers
- Iranian mobile formats are the default entry experience, but valid international mobile numbers must also be accepted; do not require every number to start with 09.
- Landline numbers are not accepted in this quick-customer mobile field.
- Exact international validation and formatting rules remain to be defined before implementation.

### Shared phone numbers
- Multiple distinct people may legitimately share one phone number (for example, spouses).
- A matching number must trigger a clear shared-number warning/context, not an automatic duplicate-person rejection.
- Allow the user to explicitly continue and associate that number with another distinct person when appropriate.
- Keep each person's canonical profile separate. Never merge or overwrite people solely because they share a phone number.

### Visual consistency
- Keep the form visually consistent with the established HOSSEINI app theme.
- At this stage, prioritize a clear, fast, readable form over extensive custom visual effects or detailed polish. Refine it together with the Home/Create (+) flow.

## Global Create (+) interaction — approved direction (2026-12-16)

- The central Create (+) navigation action opens a compact bottom panel approximately one-third of the usable screen height.
- Use a compact icon-led selection layout rather than a tall text menu. Exact icons, ordering, labels, and final action inventory remain pending confirmation.
- Current candidate actions: property, customer, visit, follow-up, and quick note. Their detailed workflows are not all approved by this entry.
- Selecting an icon transitions to its corresponding form in a bottom sheet rising from the bottom and covering approximately 70% of the usable screen height.
- The selection panel must disappear during the form state; do not stack the two panels.
- Keep the form sheet visually consistent with the restrained luxury/minimal HOSSEINI design language, with a clear title, close affordance, scrollable content, and reachable primary action.
- Closing the form returns to the icon-selection panel; closing that panel returns to the originating screen.
- Preserve entered values when moving between these states unless the user explicitly discards them.
- Treat one-third and 70% as responsive proportions of usable viewport height, not fixed pixel dimensions. Respect safe areas and device variations.
- Keyboard handling is a first-class usability requirement: when the software keyboard opens, adapt the sheet to the reduced viewport, keep the focused field visible, scroll it into view when needed, and keep the primary save action accessible above the keyboard. Prevent clipped content, abrupt layout jumps, and trapped scrolling.
- Verify equivalent predictable behavior on Android and iOS.
- Exact icon artwork/order, final action inventory, detailed visit/follow-up/note forms, and implementation mechanics remain open. This is a design decision only; it does not authorize code, backend, database, migration, or deployment changes.


### Create (+) action-panel visual arrangement — approved 2026-12-16
- Use a two-row, three-column grid for the action-selection panel.
- Each action uses a simple, consistent line icon with a short centered label underneath.
- Show the five current illustrative actions (Property, Customer, Visit, Follow-up, Note) and intentionally leave the sixth position empty.
- The five actions are a provisional example, not the finalized action inventory. Do not populate the sixth position until a future action is explicitly approved.
- Exact icon artwork and ordering remain open. This approval is limited to the grid structure and visual treatment; it does not authorize implementation or other technical changes.

## Current light-theme visual direction — owner-approved preliminary reference (2026-12-16)

This addendum captures the current visual direction from the reviewed full Home-screen mockup and the owner's iPhone Liquid Glass Dock reference. It is a working visual baseline, not a final production design or a pixel-perfect specification. Where this addendum differs from older broad visual wording in this document, use this newer light-theme direction as the current design baseline. The owner will provide a separate dark-mode palette later; do not invent or finalize dark-mode tokens now.

### Light palette and glass material
- Use the HOSSEINI light palette direction: icy blues, very pale blue tints, white, and restrained neutral/dark text for contrast. The exact final color-token inventory and values remain subject to the owner's palette reference and later confirmation; do not treat incidental colors sampled from generated mockups as final tokens.
- The principal material reference is the floating iPhone Liquid Glass Dock: a single floating glass object with rounded ends, visible depth, soft reflections, and subtle transmission of the background.
- Make the glass somewhat more opaque/frosted than the earlier highly transparent mockup, while preserving the impression of a physical glass layer. Avoid a flat white card, heavy blur that erases all background context, excessive glow, or hard borders.
- Keep the overall result light, calm, elegant, and restrained rather than dark, metallic, or gold-accented.

### Home-screen composition — preliminary approved direction
- Put a concise motivational text line above the main daily-plan area.
- The main image-backed/visual area is for the daily agenda/plan, not a hero KPI card whose primary purpose is to show "today's visits" and "active properties".
- Size the glass surface for the daily-plan area to align with the supporting visual/background area; make it a little more frosted/opaque than the earlier mockup and place it slightly lower.
- Replace the "دسترسی سریع" (Quick Access) section with a compact notifications-and-messages surface that can show notifications and messages.
- Replace "املاک اخیر" (Recent Properties) with "آگهی‌های فعال" (Active Listings), keeping the same general image-led property-card style shown in the reviewed mockup.
- Exact layout measurements, copy, content rules, card dimensions, and interaction behavior remain open for future refinement.

### Bottom navigation — Liquid Glass Dock direction
- Use a floating, continuous, rounded dock inspired by the owner's iPhone Dock screenshot, rather than a conventional flat bottom bar or a simple white rounded rectangle.
- The dock glass should be moderately frosted/less transparent, but retain subtle background visibility, soft reflections, and physical depth.
- Give line icons an extremely subtle raised appearance, as if they sit a tiny distance above the glass, with a delicate soft shadow on the surface beneath them. Do not make icons look embossed, thick, or glow-heavy.
- Keep the central + control geometrically circular. Do not surround it with a broad white halo that makes its silhouette look irregular.
- In the resting state, keep + nearly flush with the dock or only minimally raised. On selected/active state, it may lift/protrude slightly more. The state change must remain restrained and preserve a clean circular shape.
- Exact icon artwork, dock dimensions, spacing, blur/refraction values, shadows, selected-state transition, and Android/iOS implementation details are not yet final.

### Scope and status
- This is the approved preliminary light-theme direction only; further refinement is expected.
- Dark-mode colors and dark-mode surface behavior await the owner's palette input.
- Generated mockups are visual exploration references, not final assets or evidence that the design has been implemented.
- No application code, data, backend, database, migration, merge, or deployment changes are authorized by this design addendum.


## Quick-customer presentation — owner superseding decision (2026-12-16)

- Quick customer is not an exception to the general Create (+) form presentation.
- Home → Create (+) → Customer opens the customer form in the same responsive bottom sheet covering approximately 70% of usable viewport height.
- The icon-selection panel disappears during the form state; the two panels do not stack. Closing the form returns to the action panel; closing the panel returns to the originating screen.
- The form content remains a single-page intake with required full name/mobile and optional customer-interest details; it is not a multi-step flow.
- Preserve entered values unless explicitly discarded. Keyboard handling must keep the focused field and primary save action reachable.
- The already approved post-save choices remain **ذخیره و بازگشت** and **ذخیره و تکمیل پروفایل**.
- This explicit later owner decision supersedes every earlier standalone-form statement in this UI spec. Dark-mode colors remain pending owner input; do not invent them.


## People directory — owner-approved filter structure (2026-12-16)

- Use one shared people directory with role-based filtered views, not separate independent contact databases.
- Show exactly four filters: **مشتری‌ها**, **مالکین**, **نگهبان‌ها**, and **سایر اشخاص**. Do not include an **همه** filter.
- Select **مشتری‌ها** by default whenever the People screen opens.
- Keep search above the list and apply it within the selected role view.
- Treat **سایر اشخاص** as one general catch-all view. Do not add predefined subcategories or a nested role taxonomy unless the owner explicitly approves them later.
- A person with multiple roles may appear in more than one relevant view, but all entries must open the same canonical profile. No duplicate identity records.
- The list remains one continuous compact list, sorted by latest meaningful activity; passive profile viewing does not change order. The exact meaningful-activity event taxonomy remains open.
- This is an approved information-architecture decision only. It does not authorize implementation or changes to code, data, backend, or APIs.


## Person profile — separate expandable sections for each applicable role (owner-approved, 2026-12-16)

- Maintain one canonical person profile and one identity header for each person, regardless of how many roles they hold.
- Inside the role-specific information area, render a distinct expandable/collapsible section for every role assigned to that person. Examples include **اطلاعات مشتری** and **اطلاعات مالک** when both roles apply.
- Each role section can be expanded or collapsed independently. Never create duplicate person profiles to separate role data.
- Display only sections for roles the person actually has; do not show empty role sections for unrelated roles.
- Preserve the previously approved overall profile order: appointments/actions; role-specific information; communication/follow-ups; notes; activity history.
- Exact role-specific fields, empty states, default expansion state, and details for roles other than customer/owner remain open. This is an information-architecture/interaction approval only, not implementation authorization.


## Person profile — role-specific sections collapsed by default (owner-approved, 2026-12-16)

- On first opening a person profile, all applicable role-specific accordion sections (for example, **اطلاعات مشتری** and **اطلاعات مالک**) start collapsed.
- Each role section can be expanded or collapsed independently by the user.
- This default-state decision applies only to role-specific sections. It does not establish default expansion states for the other profile sections.
- Preserve one canonical profile and render only the role sections corresponding to roles the person actually has.


## WhatsApp and Telegram contact verification — owner-approved (2026-12-16)

- Never infer that a WhatsApp or Telegram account belongs to a person merely because the person's phone number is recorded in the app.
- The app may hand off to/open the relevant messenger so the owner can inspect the intended contact. That handoff or an account lookup is not verification by itself.
- The owner may manually mark the exact messenger contact as verified only after personally confirming that it belongs to the correct person. Label this honestly as **تأییدشده توسط مالک**; do not imply that the messenger or platform performed an automated verification.
- Automatic verification may be used only when a reliable, technically supported, and permitted method is genuinely available. Never infer verification from a phone match, app launch, profile lookup, or message handoff.
- Keep distinct UI states for **تأییدنشده**, **تأییدشده توسط مالک**, and **نامشخص / قابل احراز نیست**. An unavailable or unknown result must never appear verified.
- Verification applies only to the exact messenger contact detail checked for that person. A changed phone number does not inherit the previous number's messenger verification; the new detail requires a separate check.
- Messenger contact and verification data must remain distinct from the person's ordinary phone-number history.
- Exact identifier format, visual placement, confirmation/audit interaction, unverified-launch behavior, and fallback when the target app cannot be opened remain open. If the destination cannot be inspected reliably, keep it unverified/unknown.
- This is a UX/UI decision only; it does not authorize code, backend, database, messenger API integration, or deployment work.


## Follow-ups — incoming items and actionable workflow (owner-approved, 2026-12-16)

- Place a distinct **ورودی‌های جدید** section at the top of the Follow-ups screen. Keep it separate from ordinary open follow-ups (today, overdue, upcoming) and completed/history records.
- Use this section for actionable events originating outside the owner's manual task entry, including system-generated property/customer match suggestions and customer-submitted requests from shared property links.
- **Match suggestion:** when the matching system finds a property file that meets a customer's recorded requirements, surface a review item showing the customer, property, and evidence/explanation supported by the actual matching data. Do not fabricate a score/rank or overstate certainty; preserve unknown/incomplete states. The owner decides whether to share/recommend the property, defer, or dismiss. No automatic property-link sending is allowed from a match alone.
- **Customer viewing request:** when a customer explicitly submits a viewing request through a shared link, create an incoming item and an important owner notification. Preserve the customer, property, originating link, submission time, and only the visit preference/message actually supplied. Its initial state is **در انتظار هماهنگی**, not a confirmed visit. Missing requested time must remain visibly unspecified. Owner review and coordination are required before the visit is confirmed/scheduled.
- Notifications are alerts, not the work record: a notification must not close the incoming item. The request remains actionable in Follow-ups until explicitly resolved or converted into a scheduled visit/ordinary follow-up.
- After review, an incoming item can be explicitly converted to an ordinary follow-up/task, scheduled visit, property-sharing action, deferred item, or dismissed/rejected as appropriate.
- Keep customer stage, follow-up urgency, property status, match outcome, and visit-confirmation state independent.
- Exact status transitions, notification delivery/deduplication/preferences, match explanation details, and repeated-request handling remain open.
- This is a UX/workflow approval only. It does not authorize implementation, automatic customer messaging, matching-algorithm changes, notification-service integration, API/database changes, or deployment.


## Customer viewing request — device-level push notification (owner-approved, 2026-12-16)
- An explicit **درخواست بازدید** submitted by a customer through a shared property link must trigger a real device-level push notification to the owner's authorized phone on Android and iOS. An in-app badge/feed item alone does not satisfy this requirement.
- The notification should arrive while HOSSEINI is backgrounded or not currently open, subject to OS notification permission, device connectivity, and platform delivery constraints. Do not imply guaranteed delivery when permissions are disabled or the device is offline.
- Tapping the push opens HOSSEINI directly at the exact incoming viewing-request record under Follow-ups → **ورودی‌های جدید**. The record remains **در انتظار هماهنگی** until the owner coordinates and confirms the visit.
- Persist the request server-side as the durable source of truth and use push only as an alert. Dismissing/missing a notification must not dismiss, delete, or complete the request; it remains available in Follow-ups.
- Provider selection, notification permission onboarding/settings, lock-screen privacy/content, retry/deduplication, and multi-device behavior remain open. This is a UX requirement, not implementation authorization.


## Follow-ups — distinct terminal outcomes (owner-approved, 2026-12-16)

- Keep **انجام‌شده** and **ردشده / لغوشده** as separate terminal outcomes.
- **انجام‌شده** records that the intended action was completed; **ردشده / لغوشده** records that the item was stopped and will not proceed.
- Preserve the distinction in item history and any future reporting. Do not map both to one undifferentiated closed/done state.
- Only this terminal-outcome distinction is approved. The complete status vocabulary, transitions, reopening behavior, and interaction with incoming items/visits remain open.
- Design approval only; no implementation or technical changes are authorized.


## Follow-ups — review boundary, repeatable response cycle, and deferral reminder (owner-approved, 2026-12-16)

- Reserve **در انتظار بررسی** for new items in **ورودی‌های جدید**; do not use it for ordinary follow-ups.
- Ordinary follow-ups may move repeatedly between **در حال پیگیری** and **منتظر پاسخ**. Every transition is a distinct history/activity event; preserve the full sequence rather than overwriting prior states.
- A follow-up cannot be saved as **به تعویق افتاده** unless both a reminder date and time are supplied.
- At the reminder time, make the item due/eligible for the due queue and surface an appropriate reminder under the eventual notification rules. Do not automatically change its status to **در حال پیگیری**; the owner decides and records the next action.
- Notification channels/delivery/deduplication, snooze behavior, time-zone edge cases, calendar presentation, and the exhaustive status/transition model remain open.
- UX approval only; no implementation, scheduling/notification service, API, database, migration, build, or deployment is authorized.

## Follow-ups — simple dated task reminders and calendar (owner-approved, 2026-12-16)

- Include a lightweight calendar/task-reminder capability within the existing **Follow-ups** destination; do not add another bottom-navigation destination.
- The owner can create a simple reminder with a task title and a selected future date. Linking it to a person, property, or other record is optional and must not be required.
- The interaction should be as straightforward as Google Tasks: record what needs to be done, choose when, and receive a reminder when due. This is a simplicity reference, not a requirement to reproduce Google's UI or full feature set.
- On the due date, surface the reminder in the Home screen's **برنامه روزانه**.
- A reminder such as “call the owner” is a task, not a confirmed appointment, meeting, or property visit.
- Keep the UI minimal; avoid forcing CRM fields or a complex task-creation flow for these reminders.
- Exact time-of-day support, notification channel/delivery, repeat behavior, overdue handling, completion/rescheduling controls, and calendar visual design remain open.
- UX/UI approval only; no implementation, scheduling service, local/push notification integration, API, database, migration, build, or deployment is authorized.

## Follow-ups — distinct reminder timing and completion behavior (owner-approved, 2026-12-16)

### Standalone scheduled tasks
- The lightweight task form supports selecting a calendar date **and an exact time**.
- Notify the owner at the selected date/time.
- Keep CRM associations optional; a task can exist independently.
- Do not visually present a reminder such as “call the owner” as a confirmed appointment or visit.

### Ordinary customer follow-ups and office actions
- Surface the reminder at the **start of the due day**.
- Keep the item in the open follow-up/work list until the owner explicitly marks it **انجام‌شده**.
- On explicit completion, remove it from the open list and place it in the separate **کارهای انجام‌شده** list/history.
- Notification display/delivery alone never completes or removes the item.
- Preserve **ردشده / لغوشده** as a separate outcome, not as a completed task.

### Remaining open details
- Recurrence/repeating reminders are excluded from the initial scope; each item is one-time. Reconsider only after observing real usage and needs.
- Exact notification channel(s), delivery/deduplication, quiet hours, OS permission behavior, and delivery guarantees remain open. The approved user-facing timing is exact scheduled date/time for standalone tasks and start-of-day for ordinary customer follow-ups.
- If an ordinary follow-up is not completed by its due date, keep it in the open list as overdue until explicitly completed or otherwise resolved. Do not auto-complete it and do not invent repeated daily alerts.
- Detailed calendar/list visual presentation remains open for later refinement.
- UX/UI approval only; no implementation, scheduling/notification service, API, database, migration, build, or deployment is authorized.


## External real-estate CRM references — research only (2026-12-16)

The following public references were reviewed to inform future visual/interaction exploration. They are **not approved designs or assets**, and do not authorize copying screens or implementing features:
- EstBook mobile real-estate CRM portfolio case study: https://contra.com/p/Y3UYmXcP-est-book-real-estate-crm-mobile-app-for-i-os-and-android — mobile-first property/client/task workflows, list and Kanban views, task calendar, and extensive screen/state coverage claimed by the designer.
- Full Broker product-design case study: https://www.numaux.com/en/projects/full-broker — clear operational hierarchy, readable lists/statuses, client next steps, and responsive mobile adaptations.
- Dribbble real-estate CRM visual search: https://dribbble.com/tags/real-estate-crm — visual inspiration only; not evidence of working product behavior.
- Persian RTL GitHub reference: https://github.com/Erfaani/real-estate-crm — useful for domain terminology and right-to-left examples, but repository adoption and quality are not established.

Research caution: portfolio mockups and repository feature lists do not prove usability or production readiness. HOSSEINI's approved visual direction and owner decisions remain authoritative. No new UI pattern or feature is approved by this reference list.


## Connected-screen interaction review — person, property, and Follow-ups (proposal only, 2026-12-16)

This is a non-binding design exploration to keep the three core work surfaces coherent. It does not supersede any owner-approved layout or interaction decision and does not authorize implementation.

- Preserve the existing navigation and screen responsibilities: the canonical person profile owns relationship context; the property detail owns the property/offer context; Follow-ups owns actionable work and incoming items.
- Use consistent linked-record affordances so a person/property/offer reference opens its canonical detail. Avoid duplicate embedded profile/property cards that compete with the main record.
- In Follow-ups, a compact context line may identify the related person and property/offer, while the row's primary hierarchy remains the action title, due/overdue cue, and current state. Exact layout remains open.
- In the person profile, a concise last-interaction/next-action summary may be explored, but it must not duplicate the full task queue or displace the already approved section order.
- In property detail, a compact related-customers/request entry point may be explored. It must distinguish interest, match suggestion, submitted viewing request, and confirmed visit; these are not interchangeable statuses.
- When navigating from a linked record back to a list, preserve search/filter/scroll context where practical. Do not change the already approved property hero gestures, person-profile accordion rules, or bottom navigation.
- Reuse the app's established visual language and compact hierarchy. Do not import desktop CRM density, Kanban boards, 14-stage pipelines, or decorative KPI cards from benchmark references.
- The exact summary components, placement, row/card anatomy, badges, timeline visualization, and navigation transition remain OPEN pending owner review.

No visual assets were copied. No implementation or production-readiness claim is made.


## Detailed connected-screen scenario — proposed interaction specification (not approved, 2026-12-16)

This is a concrete interaction proposal extending the earlier connected-screen review. All scenario data is fictional. It is not a final visual design, an owner approval, or implementation authorization.

### Test scenario
- Customer: مریم رضایی (fictional; one canonical customer profile).
- Recorded need: buy an administrative office in Vanak or Jordan; 110–130 m²; maximum 75 billion Toman; at least two rooms; parking required.
- Property A: 120 m², Vanak, two rooms, parking, active sale offer at 72 billion Toman. All required criteria are known and satisfied.
- Property B: 125 m², Jordan, two rooms, parking, active sale offer at 76 billion Toman. It fails the known budget ceiling and is not an eligible match.
These values are test fixtures only, not real records or recommended default values.

### Person profile — proposed content and interaction
- Keep the compact approved identity header and four communication actions.
- Preserve the approved section order exactly: appointments/near-term actions; role-specific information; communication/follow-up history; internal notes; activity/history.
- Role sections remain independently expandable and collapsed on first open. In «اطلاعات مشتری», show recorded requirements with source/validity and unknown indicators, then canonical links to properties and factual relationship states.
- Put a compact next-action cue in the already approved appointments/near-term-actions section only when a real linked task/appointment exists. The cue opens the authoritative Follow-ups item.
- Put last-interaction information in communication history, backed by an actual person-level event. Do not add a separate dashboard-like summary panel or duplicate the full task list.
- Property-specific negotiation detail remains in the relevant property/offer; use a link/reference from the person timeline when needed.

### Property file — proposed content and interaction
- Preserve the approved photo hero and existing property-detail structure.
- Keep property facts, validity/source, owners, and offers distinct. Each offer has its own terms/status/history.
- Add a compact «مشتریان مرتبط و درخواست‌ها» entry point. Its expanded view separates: match suggestions awaiting review; actually shared files; explicitly recorded interest; viewing requests awaiting coordination; confirmed visits.
- Each row identifies the canonical person and exact property/offer context, states the event/status and date when known, and opens the exact canonical record or Follow-ups item.
- Do not show Property B as a positive match. If an exclusion explanation is shown, state the concrete budget mismatch; do not display a misleading score.
- Do not duplicate full customer profiles or treat an offer as another physical property.

### Follow-ups — proposed content and interaction
- Keep «ورودی‌های جدید» separate and at the top, then ordinary open work (today/overdue/upcoming), then completed and rejected/cancelled history.
- A match-suggestion row/card prioritizes action title, customer + property/offer context, explicit evidence, unknowns/freshness, and review actions. Owner review is required before sharing.
- After an explicit share, any required next action is one authoritative follow-up linked to customer + property + exact offer. It remains open until explicit resolution.
- A viewing request from a customer link is a separate incoming item initially «در انتظار هماهنگی». Push notification opens the exact item but never resolves it.
- Completed and rejected/cancelled are visibly distinct. Notification delivery, link opening, record viewing, or an unanswered call attempt does not mean «انجام‌شده».

### Navigation and visual constraints
- Tapping linked customer/property/offer opens its canonical detail; tapping a task/request opens its one authoritative Follow-ups record.
- Restore prior list search/filter/scroll state on return where practical.
- Use compact mobile-first RTL cards/rows and the approved restrained glass/light visual language. No desktop tables, default Kanban, excessive pipeline stages, duplicated summary cards, or decorative KPIs.
- The screen should always distinguish customer need, property fact, offer term, match result, task urgency, and visit-confirmation state.

### Open for owner review
Exact component placement, card anatomy, typography/dimensions, event taxonomy, multiple-related-record density, repeated viewing-request presentation, and final copy remain OPEN. Existing approved decisions remain unchanged. No code, data, backend, API, database, migration, test, build, merge, or deployment is authorized by this proposal.


## Owner-approved architecture boundary — connected three-screen workflow (2026-12-16)

The owner explicitly accepted the overall responsibility model after reviewing the fictional one-customer/two-property scenario. The following architecture and behavior are **APPROVED** (not merely proposed):

- Person profile is the canonical relationship hub for identity, roles, customer needs, person communications, and person-level history.
- Property detail is the canonical asset/offer hub for one physical property, its facts/status/ownership, and independent sale/rent offers.
- Follow-ups is the action and incoming-work hub for authoritative tasks, reminders, match suggestions awaiting review, and viewing requests.
- Links open canonical person/property/offer records or the one authoritative task/request; no duplicate mini-records, tasks, or timeline events.
- Mandatory matching criteria remain strict: a known failure such as a price above the customer's recorded ceiling excludes that property from eligible results. Show reasons/evidence and unknowns; do not use an opaque score to mask a failed criterion.
- Sharing requires explicit owner action. A shared file is not automatically an expression of customer interest. A viewing request begins as «در انتظار هماهنگی», not a confirmed visit.
- The person communication history and property/offer negotiation history remain properly scoped; linked references may expose the same event in context without duplicating it.

**Not approved by this decision:** exact card/row placement and anatomy, dimensions/typography, detailed relationship labels, timeline taxonomy, multiple-record density, repeated viewing-request edge cases, and implementation. These remain OPEN. Existing approved visual and navigation decisions remain unchanged. This approval does not authorize code, data, backend, API, database, migration, test, build, merge, or deployment work.


## سه صفحه متصل — مشخصات پیشنهادی بصری و تعامل (OPEN / نیازمند تأیید مالک، 2026-12-16)

**مرز وضعیت:** این سند پیشنهاد طراحی را ثبت می‌کند؛ تنها معماری و اصول رفتاری مندرج در بخش «Owner-approved architecture boundary» تأیید شده‌اند. اجزای زیر هنوز Approved نیستند و مجوز پیاده‌سازی ندارند.

### Design language مشترک
- Light theme فقط: زمینه‌ی icy white/blue، کارت‌های شیشه‌ای با frosting متوسط، مرز بسیار ظریف، بازتاب و سایه‌ی نرم. حفظ خوانایی بر شفافیت مقدم است.
- رنگ‌های مرجع مالک: #78C6FF، #9DD7FF، #BCE7FF، #D6F0FF، #EAF7FF، #F5FBFF. semantic colors و typography tokens هنوز نهایی نیستند.
- شبکه‌ی spacing پیشنهادی 8pt؛ شعاع گوشه و ارتفاع کنترل‌ها در سه صفحه یکپارچه؛ آیکون‌های line سبک؛ عنوان‌ها کوتاه و متن متادیتا کم‌کنتراست اما خوانا.
- حفظ floating Liquid Glass Dock و دستیار مستقل از bottom navigation. عدم طراحی dark palette تا دریافت ورودی مالک.

### Person profile — proposed screen anatomy
1. Compact identity header: portrait/avatar, full name, actual roles, primary phone, overflow actions.
2. Four compact communication shortcuts (call, SMS, WhatsApp, Telegram) only where applicable; verification status is not inferred from phone number or app launch.
3. Near-term appointments/actions section, shown only when actual linked records exist; each item deep-links to its canonical Follow-ups item.
4. Independent role accordions, all collapsed on first open; render only actual roles. Customer requirements show source/validity and explicit unknowns.
5. Person communication/follow-up history, internal notes, then profile activity/history, preserving approved section order.
6. Property/offer negotiation details stay in the property/offer record; person timeline may show a factual reference but not a duplicated event.

### Property detail — proposed screen anatomy
1. Preserve approved photographic hero with restrained dark gradient, property title, location, status and relevant price/offer context.
2. Compact key-specification strip/cards below hero; visually distinguish confirmed, owner-reported, unverified and unknown values.
3. Preserve single-page expandable sections; no topic-tab redesign.
4. Independent offer cards for sale/rent, each with its own terms, status, date and history; the property remains one canonical physical asset.
5. Compact expandable «مشتریان مرتبط و درخواست‌ها» area with five separate states: match awaiting review; actually shared; explicit interest; viewing request awaiting coordination; confirmed visit. Do not merge these into one ambiguous total.
6. Rows link to canonical person or exact authoritative Follow-ups item. Any ineligible match explanation states the actual mandatory mismatch; no misleading score.

### Follow-ups — proposed screen anatomy
1. Vertical sections in this order: «ورودی‌های جدید»; open work grouped as overdue/today/upcoming; «کارهای انجام‌شده»; «ردشده / لغوشده». Calendar remains within Follow-ups.
2. Incoming item card shows item type/title, canonical person, exact property/offer, received timestamp, evidence/unknowns and review action.
3. Match review exposes each mandatory criterion and its evidence/status. Sharing action remains gated by explicit owner review.
4. Viewing request starts «در انتظار هماهنگی»; push opens the exact item and never changes its status.
5. Ordinary task row shows title, due cue, state, related person/property/offer and next action. Completion and rejection/cancellation remain visually and semantically distinct.
6. Standalone exact-time reminders and ordinary due-day follow-ups must retain their separately approved reminder timing.

### Cross-screen and responsive behavior
- Canonical deep links only; no duplicate task, request, person, property, offer, or timeline event.
- Preserve list search/filter/scroll context on return where practical.
- Use compact mobile-first RTL cards and progressive disclosure. Do not use desktop tables, default Kanban, excessive pipeline stages, decorative KPIs or duplicate summary cards.
- Opening a file, notification, messenger, or link is not proof of interest, a confirmed visit, a successful call, or completed work.
- Motion should be restrained, respect reduced-motion preferences and not obscure status changes. All controls need accessible labels and usable touch targets; verify contrast in both supported mobile platforms.

### Open design decisions
Exact spacing/dimensions, typography scale, semantic status colors, component states, event taxonomy, multiple-record density, repeated viewing-request grouping, calendar/filter anatomy, empty/loading/error states and final microcopy require owner review. No dark palette is proposed.

**No implementation authorization:** No application code, data, backend, API, database, migration, tests, build, merge, release or deployment is authorized by this proposal.


## Owner confirmation — preserve approved property-detail presentation (2026-12-16)

**Status:** The owner approved the overall three-screen design direction, with the following explicit preservation constraint for Property Detail. This is not authorization to implement.

Do not redesign or visually simplify the established property-detail model:
- Large rounded photographic hero with high-quality property imagery; title, location, price/offer context and status overlaid on a restrained dark gradient.
- Bright, separated information cards/sections below; expandable/collapsible detail sections, not topic tabs or one long text block.
- Preserve hero/gallery gestures: swipe inside hero changes photos; tap opens full gallery; horizontal swipe outside hero moves to adjacent property in the current list context; vertical movement scrolls normally. Full-screen gallery supports horizontal paging, downward dismissal and visible back control.
- Retain the established luxury/minimal property-presentation quality: strong photography, generous spacing, clean Persian typography, restrained dark surfaces and controlled glass/blur. Aurex Living remains an inspiration reference only, never a screen-for-screen template.
- Property detail remains the physical asset record; sale/rent offers remain distinct records and must not be collapsed into the property visual identity.

The connected-screen proposal may refine surrounding content and relationships, but this property hero, gallery behavior and presentation character are protected approved design decisions. Exact new dimensions/tokens and implementation details remain open unless separately approved. No code, data, API, backend, database, migration, test, build, merge, release or deployment is authorized.


## 2026-12-16 — Refined Person Profile and Follow-ups visual/interaction proposal (OPEN)

**Status:** Design proposal only. The existing approved architecture and interaction rules remain authoritative. New anatomy and presentation details below require owner review; no implementation is authorized.

### Person Profile — proposed screen composition

- **Header zone:** compact portrait/avatar at leading RTL edge; full name and actual role chips; primary phone shown clearly; a restrained overflow action. Keep one identity header regardless of role count.
- **Contact actions:** compact icon-led actions for call, SMS, WhatsApp and Telegram. Render only actions supported by available contact details. Messenger verification is a small explicit state label, not a decorative checkmark; only owner-confirmed verification receives «تأییدشده توسط مالک».
- **Next-action zone:** a compact, single-purpose row/card only when a real upcoming appointment or open Follow-ups item exists. Show title, date/due cue and linked record context. Tapping opens the canonical Follow-ups item. No permanent empty placeholder and no duplicate task controls.
- **Role zone:** separate full-width accordion rows, independently expandable and collapsed by default. A concise one-line factual synopsis may sit under the role title when useful. Expanded content uses grouped label/value rows, with unknown/source/validity clearly visible. Customer-stated needs and internal office notes use different visual treatments.
- **Communication timeline:** compact chronological rows with a subtle event icon, date/time, interaction type, direction and actual outcome. Keep person-level communication here; link out to property/offer negotiation context rather than repeating its full event.
- **Internal notes:** visually distinct low-noise note cards, explicitly marked as internal.
- **Profile activity:** subdued audit rows for profile/role/contact/requirement changes, visually quieter than the communication timeline.

### Follow-ups — proposed screen composition

- **Header:** «پیگیری‌ها» title, calendar control, search/filter control and one prominent but restrained «یادآور جدید» action.
- **Incoming section:** first section, visually distinct with a subtle icy-blue surface and a small nonzero count. Cards use a compact two-line hierarchy: action/title first; person and property/offer context second; received time and current state as metadata. Expand/open to reveal evidence and review actions. Avoid bright warning colors except for genuine overdue/important conditions.
- **Match-review detail:** use a clear criterion/evidence list rather than an opaque percentage gauge. Each mandatory row has a factual state (منطبق / مغایر / نامشخص) and evidence. The review decision is explicit; share action is visually primary only after the owner has inspected the criteria.
- **Viewing-request detail:** keep «در انتظار هماهنگی» visible near the title. Display the exact customer-provided time preference/message, or «زمان پیشنهادی ثبت نشده» when absent. Coordination and confirmation are separate actions.
- **Open-work list:** simple vertical groups «عقب‌افتاده»، «امروز»، «آینده». Task rows prioritize title and due date, then state and linked-record context. Use a compact explicit completion affordance; rejection/cancellation and deferral live in a secondary action menu.
- **History:** completed and rejected/cancelled items are visually separated, not blended into a generic archive.
- **Calendar:** lightweight month selector with small date markers and a selected-day agenda. Selecting a date filters the same task records; no separate calendar event objects. Avoid a full-screen calendar-first experience.
- **Reminder creation:** short bottom sheet with title, date and exact time; optional person/property association below the required fields. No recurrence in the initial scope.

### Property Detail — unchanged visual baseline

The existing high-quality rounded photo hero, restrained dark-gradient overlay, bright information cards, expandable sections and approved gallery/property-navigation gestures remain protected. Only the already proposed compact relationship entry point and canonical links are in scope; do not add a competing hero-level banner or flatten the property presentation.

### Visual rules carried forward

- Use a shared light icy-blue/white and restrained frosted-glass language without making every surface translucent.
- Preserve readable contrast, clear RTL alignment, generous but disciplined spacing and Persian numeral/price legibility.
- Use semantic colors sparingly and consistently; exact tokens are not finalized.
- Keep cards compact and scannable; progressive disclosure handles detail density.
- Avoid desktop tables, default Kanban, excessive badges, decorative metrics, duplicated mini-profiles and duplicate task summaries.
- Motion is restrained and must respect reduced-motion settings. Touch targets and accessible labels require validation on both Android and iOS.

### Owner review required

Header/action placement; exact role synopsis; timeline event taxonomy; card density and multiple-link behavior; completed/rejected history navigation; calendar details; repeated viewing-request handling; empty/loading/error states; exact type scale, spacing, semantic colors and motion. All remain OPEN.



## 2026-12-16 — Person Profile structure approval and owner-section condition

**Approved by owner:** The proposed Person Profile structure and behavior are approved, with this explicit rule: a customer is not automatically an owner. The «اطلاعات مالک» accordion is rendered only when the person has at least one actual ownership relationship to a property registered in the system. Otherwise, omit the entire section rather than showing an empty placeholder. Do not infer ownership from customer status, inquiries, contact/representative relationships, or unverified statements.

The remainder of the proposed Person Profile structure is approved: one identity header with genuine roles; contact actions only when supported by contact data; real linked upcoming actions only; independent role accordions collapsed by default; person-level communication timeline; distinct internal notes; separate profile activity/audit history; canonical links without duplicated tasks or events.

This approval does not finalize exact dimensions, typography, semantic color tokens, all visual states, or implementation. The Follow-ups proposal remains open for owner review. No implementation is authorized.


## 2026-12-16 — Follow-ups incoming-work separation approved

The owner explicitly approved the «ورودی‌های جدید» section as a distinct top-level section at the top of Follow-ups, separate from ordinary open work. Items awaiting review or an owner decision must not be mixed into overdue/today/upcoming work until explicitly reviewed and triaged. Preserve the existing conceptual order: incoming items first; ordinary open work grouped by overdue/today/upcoming; completed and rejected/cancelled kept distinct; calendar remains within Follow-ups and operates on the same authoritative items.

This approval is limited to the information hierarchy and separation rule. Exact visual anatomy, card density, header controls, typography, dimensions, colors, calendar details and remaining states/interactions remain OPEN. No implementation is authorized.


## 2026-12-16 — Follow-ups incoming-card progressive disclosure approved

The owner explicitly approved compact summary cards for «ورودی‌های جدید» in their default collapsed state. Opening a card reveals the full relevant details, evidence, unknown/missing information and owner decision actions. The collapsed card should remain scannable and must not become a dense miniature form.

Expanded details may include the canonical person profile, exact property/offer record, original customer request/message, customer-proposed visit time when supplied, received timestamp, missing/unknown information and relevant coordination/review history. Actions remain item-specific and must preserve approved domain rules; for example, opening/reviewing a viewing request does not confirm the visit.

This approval covers progressive disclosure and the information categories, not exact dimensions, typography, colors, icons, animation, precise field order or all edge cases. Those remain OPEN. No implementation is authorized.


## 2026-12-16 — Incoming-card actions restricted to expanded state

Collapsed «ورودی‌های جدید» cards display only the compact summary and status. They contain no decision buttons or direct action controls. All review, decision and action controls are exposed only after the owner opens the card and can inspect its details and evidence.

This interaction rule reduces accidental/premature actions. It does not alter item-specific authorization, evidence requirements or domain state transitions. Exact labels, control layout/order, confirmation dialogs and edge cases remain OPEN. No implementation is authorized.


## 2026-12-16 — Expanded incoming-item detail hierarchy approved

Inside an expanded «ورودی‌های جدید» card, present information in this order:
1. **Original request:** what the customer actually sent or asked.
2. **Information and evidence:** known facts, unknown/missing information, and what needs verification.
3. **Owner actions:** decisions/actions currently available for this item.

This order makes the owner understand the request and inspect its evidence before acting. Do not surface actions ahead of their supporting context in the expanded detail hierarchy.

This approves the content hierarchy/order only. Exact typography, dimensions, visual treatment, action labels, confirmation behavior and item-specific fields remain OPEN. No implementation is authorized.


## 2026-12-16 — Collapsed incoming-card summary fields approved

A collapsed «ورودی‌های جدید» card displays these five content fields:
1. Incoming item type.
2. Review/status state.
3. Person name and role, only when known/available (never infer a role).
4. One-line request summary.
5. Received date/time.

Keep the card compact. No decision buttons or direct action controls appear in the collapsed state. Expanded details/evidence and all owner actions remain available only after opening the card, following the approved order: original request; information/evidence and unknowns; owner actions.

This approves the content set and compact-summary intent only. Exact typography, dimensions, icons, semantic colors, date formatting, truncation and empty/unknown-data handling remain OPEN. Missing values must not be invented or presented as facts. No implementation is authorized.

## HOSSEINI AI agent avatar — owner-approved visual direction (2026-12-16)

### Approved identity and material direction
- Retain the existing HOSSEINI smiling 3D head as the single recognizable AI-agent identity; head only, without neck or shoulders.
- Preserve the recognizable face shape, brown hair and smile.
- Apply Liquid Glass sparingly: refined depth, subtle glass-like edge highlights and controlled reflections. The face itself must remain readable and must not become fully transparent or uniformly glass-like.
- Maintain one consistent character across five behavioral states: idle/ready, listening, thinking, speaking and success.
- Facial reactions may use natural, restrained eye movement, blinking, eyebrow and mouth changes; they must not alter the character's identity or create separate avatars.
- OpenAI Dots, Meta agent reactions and Grok were inspiration references only, not templates to copy.

### Still open / not approved
Exact facial poses, animation timing/curves, transition behavior, expression intensity, asset variants, placement, component sizing and final visual tokens remain open for later design review. This approval does not authorize image generation, asset creation, Figma changes, implementation, tests, builds, merge or release.


## 2026-12-16 — Follow-ups daily-work groups approved

**Owner-approved structure:** Below the separate «ورودی‌های جدید» section, present ordinary open work in three independent accordion groups, ordered «عقب‌افتاده»، «امروز»، «آینده». Show each group's item count beside its title. Emphasize «عقب‌افتاده» more strongly only when it contains one or more items; an empty overdue group must not look like an active warning.

**Expanded task content:** Opening a task reveals its title and description, canonical linked person/property/offer as applicable, due date/time and due-date change history, notes, and follow-up activity history. Provide explicit task actions as appropriate, including completion, rescheduling, and cancellation/rejection. Opening a task or receiving/dismissing a notification never completes it; completion requires an explicit owner action. Completed and rejected/cancelled remain distinct outcomes.

**Visual/interaction boundary:** This approval does not finalize exact card/row anatomy, dimensions, typography, spacing, colors, icons, animation, confirmation dialogs, or all edge cases. Keep «ورودی‌های جدید» separate and above these daily-work groups. No implementation is authorized.


## 2026-12-16 — Follow-ups task details: inline expansion approved

**Default interaction:** Tapping a task row expands its details inline within the current Follow-ups list. Tapping that row again collapses it. Do not navigate to a separate detail screen as the routine/default response to a row tap.

**Interaction intent:**
- Preserve the user's current list context, including the surrounding group and position.
- Keep task actions inside the expanded state; the collapsed row remains a scan-friendly list item.
- If a task has unusually extensive information or activity history, expose a secondary route from the expanded item to a dedicated full-detail page.
- Keep the expanded content readable rather than turning the list into a dense form. Motion should be restrained, and ordinary vertical scrolling must remain predictable.

**Still open:** Exact row/card anatomy, expansion height, animation, scroll positioning, action placement, and the contents/layout of the secondary full-detail page. The owner has approved that only one task may remain expanded at a time. This is a UX approval only; no implementation is authorized.


## 2026-12-16 — Person Profile header and contact-action layout approved

### Approved composition
- A single compact identity row contains the person's photo/default avatar, full name and genuine recorded role chips.
- Show the primary phone number clearly below identity information when available.
- Place secondary/profile operations in a restrained three-dot overflow menu.
- Place call, SMS, WhatsApp and Telegram as independent icon actions in a separate communication-shortcut row, rather than hiding them behind one generic communication button.
- Render each action only when supported by valid contact details. A phone number alone does not establish WhatsApp/Telegram ownership or verification; retain the separately approved verification rules.

### Still open
Exact dimensions, avatar size, typography, spacing, icon treatment, overflow-menu contents, responsive behavior and visual states remain OPEN. This approval covers only the header hierarchy and independent communication-shortcut arrangement, not the full Person Profile design. No asset generation, Figma work, implementation, tests, build, merge, release or deployment is authorized.


## 2026-12-16 — Person Profile role accordions: simultaneous expansion approved

- Role sections are independent accordions and may remain expanded simultaneously; opening one does not collapse another.
- Preserve the approved initial state: all applicable role sections start collapsed when the profile is first opened.
- Render only genuine roles. The ownership section appears only when a real ownership relationship to a registered property exists; customer status or other indirect clues never imply ownership.
- Expanded sections remain in the normal vertical page flow and readable.

Exact row anatomy, spacing, animation, scroll positioning, expanded-state persistence after navigation/re-entry and detailed role content remain OPEN. This is UX approval only; no implementation, tests, build, merge, release or deployment is authorized.


## 2026-12-16 — Person Profile customer-role content groups approved

Organize customer-role information into five conceptual subject groups:
1. Purchase or rental need.
2. Desired property characteristics.
3. Budget and financial conditions.
4. Preferred areas and priorities.
5. Customer notes and constraints.

This grouping is approved to avoid a single long, undifferentiated form. It does not finalize exact fields, internal field order, labels, visual/card anatomy, editing behavior, validation or data architecture. Missing or unverified information must remain identified as such and must not be inferred.

Exact detailed content and all visual/interaction specifications remain OPEN. This is conceptual UX approval only; no implementation, tests, build, data/backend/API/database/migration, merge, release or deployment is authorized.


## 2026-12-16 — Customer need group: four core fields approved

The «نیاز خرید یا اجاره» group contains four core areas:
1. Transaction type: purchase, rent/lease, or both.
2. Need status: active, or inactive/archived.
3. Transaction purpose: residential use, investment, office use, commercial use, or other.
4. Timing: immediate, within one month, one to three months, more than three months, or unknown.

**Important distinction:** Transaction type and property type/use are separate dimensions. «Purchase» is a transaction; «office» is a property/use category. Do not combine them into one field. Unknown timing must remain explicit and must not be inferred.

Exact controls, multi-value behavior, labels, validation, editing/history behavior, visual anatomy and edge cases remain OPEN. Content/UX approval only; no implementation or data/backend/API/database changes are authorized.


## 2026-12-16 — Property-type-specific customer requirement fields approved

In the customer-role «مشخصات ملک موردنظر» group, display only the fields relevant to the selected property type. Do not show irrelevant fields as empty or disabled controls, and do not impose one universal field set across all property types.

A characteristic not applicable to a property type must not become a requirement for that type. For example, room count is not mandatory by default for an office property; it should be included only when relevant and supported by the customer's actual stated need.

This approves conditional visibility/applicability only. Exact per-type field lists, mandatory/preferred/optional classification, validation, ranges/multiple values, matching weights and detailed UI remain OPEN. No implementation is authorized.


## 2026-12-16 — Property requirement fields: optional staff entry; stop expanding current list

The proposed property requirement fields are entered by HOSSEINI staff from information obtained from the customer. They are **not mandatory form fields**: staff may leave values uncollected/blank, and the profile must not be blocked by incomplete property details. The owner considers the current apartment-field proposal sufficient for now; do not expand the field list further unless asked.

**Matching distinction:** Optional data entry does not weaken strict matching. A criterion explicitly collected and marked mandatory remains mandatory for matching. A missing value is unknown; it must not be treated as «doesn't matter», «not required», or a match.

This clarifies data-entry behavior only. It does not complete all property-type catalogs or authorize implementation, tests, build, data/backend/API/database/migration, merge, release or deployment.


## 2026-12-16 — Customer information design frozen at current scope

The owner considers the customer information section sufficiently defined and has approved not returning to or expanding it during the current design work. Treat this section as **FROZEN**. Do not proactively reopen its groups, fields or details. Revisit only on the owner's explicit request, or if a concrete blocking inconsistency is found; explain such an issue before making changes.

The freeze is not a claim that every possible field/edge case has been exhaustively specified and is not implementation authorization. All existing decisions remain in force, including optional staff-entered fields, explicit unknown values, property-type-specific relevance and strict matching semantics.


## 2026-12-16 — Follow-ups: single expanded task at a time approved

- At most one task row may be expanded in the Follow-ups list.
- Tapping a collapsed row expands it inline. Tapping that same row again collapses it.
- Tapping another row collapses the previously expanded task and opens the newly selected task.
- Preserve the user's current list context, group and scroll position; do not navigate away as part of this interaction.
- Keep task actions visible only in the expanded state.

This resolves the simultaneous-expansion question. Exact row/card anatomy, expansion height, animation, scroll positioning, action placement and the secondary full-detail page remain OPEN. UX approval only; no implementation is authorized.


## 2026-12-16 — Follow-ups: collapsed task row content approved

For an ordinary task row in its collapsed state, show the task title, status, due date/time, and linked person/property when those canonical relationships exist. Place the person and property in a separate quiet line below the title with restrained icons. Omit absent relationships; never guess or infer them. Keep task actions hidden until expansion. This decision does not change the already-approved one-expanded-task interaction or task grouping/status rules. UX approval only; no implementation is authorized.

Exact dimensions, typography, spacing, colors, icon treatment, animation, scroll positioning, action placement, confirmation dialogs, edge cases, and the secondary full-detail page remain open.


## 2026-12-16 — Follow-ups collapsed-row status/date hierarchy approved

Place task status and due date/time together on one line above the task title in the collapsed ordinary-task row. In RTL, status occupies the leading/start side and due date/time the opposite end. Keep the title as the main text beneath; retain the quiet canonical person/property line below the title and keep actions hidden until expansion.

**Design delegation:** The owner delegated minor visual/presentation decisions for the remaining Follow-ups row design to the assistant's judgment without per-detail approval. This covers low-impact choices such as spacing, alignment, subtle icon treatment and restrained visual hierarchy only. It cannot alter approved workflows, data semantics, matching, canonical relationships, permissions, security, destructive actions, or material interactions/behavior; those require explicit owner approval. Record delegated decisions. No implementation is authorized.


## Follow-ups — expanded ordinary-task detail presentation (2026-12-16)

The expanded task is an inline detail panel within its existing list row. It preserves the list context and uses a readable vertical flow, not a dense form.

### Content hierarchy
1. Task title, followed by its description when one is recorded.
2. Canonical linked person, property and/or offer, each clearly labelled and shown only when the actual relationship exists. Each link opens the authoritative record; absent links are omitted.
3. Current due information and, only when available, a compact due-date-change history. Show recorded previous/new due values and change time when stored; do not manufacture missing history.
4. Task notes as a separate section. Show author/time metadata only when recorded.
5. A compact activity timeline, newest first, containing factual recorded events only. Event time must not be confused with the task's due time. Opening/viewing/dismissing is not task completion.

Omit empty sections and missing relationships rather than showing blank cards, placeholders or inferred data. Do not add note editing/creation behavior as part of this presentation specification.

### Actions and secondary detail
- Place actions after the content/history, with visual separation.
- «انجام‌شده» is the primary action; «تغییر موعد» is secondary; «لغو / رد» is visually restrained and must remain distinct from completion.
- Actions are visible only in the expanded state and require explicit owner action.
- For unusually extensive information/history, provide a secondary «مشاهده همه سوابق» route to a dedicated full-detail page. It is not the default response to opening a task.
- Keep the expanded content in normal vertical flow; do not use a fixed/sticky action bar that consumes list space.

### Presentation direction
Use quiet section labels, readable spacing, subtle separators and restrained icons. Follow the approved light icy-blue/white palette and moderate Liquid Glass treatment; do not invent the still-unapproved dark palette. Preserve one-expanded-task-at-a-time behavior and the user's list/group/scroll context.

**Still open:** exact typography/dimensions/spacing, animation and scroll positioning, threshold for the full-detail route, confirmation-dialog behavior, rescheduling interaction, cancellation/rejection details, and the full-detail page composition.

**Boundary:** Presentation specification only, recorded under the owner's bounded delegation for minor Follow-ups visual details. No implementation, assets, Figma work, tests, builds, data/backend/API/database/migration, merge, release or deployment is authorized.


## Follow-ups — dedicated full-detail task page (2026-12-16)

A dedicated «جزئیات کامل پیگیری» page is a **secondary** route reached from «مشاهده همه سوابق» in the expanded inline task, for unusually extensive task information/history. It is not the default task-opening path and must display the same authoritative task record, not create a duplicate.

### RTL page composition
1. Compact top bar: explicit back control and page title.
2. Task identity: title, recorded description when present, current status and current due date/time.
3. Canonical relationships: clearly labelled person/property/offer links only when the corresponding authoritative relationship exists; each opens its canonical record.
4. Due-date history: recorded prior/new values and change timestamps when available; omit when no changes exist.
5. Notes: recorded notes, with author/time metadata only when stored; no note creation/editing is introduced.
6. Full factual activity timeline, newest first, with event time and actor only when recorded. Event timestamps remain distinct from due date/time.

### Visual treatment and navigation
- Single-column, readable RTL layout with generous section spacing, quiet labels, subtle separators and restrained icons.
- Use approved light icy-blue/white and moderate Liquid Glass direction; do not define the unapproved dark palette.
- Normal vertical scrolling for long history; no fixed/sticky action bar.
- Omit empty sections, blank cards, guessed values and fabricated history.
- Back returns to the originating Follow-ups list with the same task expanded and the user's group/scroll context preserved.
- Opening or navigating this page creates no duplicate task, note or event.

### Explicitly not included / still open
No new state-changing controls, note editing, rescheduling, cancellation or completion action is added to this page. Existing task actions remain in the expanded inline task unless the owner separately approves otherwise. Whether full-page actions should exist, overflow-menu contents, history filtering/pagination, attachments/media and editing workflows remain OPEN.

**Boundary:** Presentation/navigation specification only; no implementation, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment authorized.


## Dedicated full-detail Follow-ups page — final visual specification (2026-12-16)

**Design status: COMPLETE (visual composition only).** Secondary route from «مشاهده همه سوابق» inside the expanded inline task. This page presents the same authoritative task record; it is not a new task and is not the default task-opening path.

### Final page structure (RTL, mobile-first)

**1. Top app bar**
- Compact back control and clear title «جزئیات کامل پیگیری».
- No overflow menu in this version.
- Back returns to the originating Follow-ups list with the same task expanded and its group/scroll context preserved.

**2. Task summary surface**
- One restrained, lightly elevated surface.
- Actual task status as a small semantic label/chip; prominent task title; recorded description only when present; distinct due date/time row.
- No task action buttons. Status and due date/time are separate facts.

**3. Related canonical records**
- Compact tappable rows for person, property and offer, when the authoritative relationship exists.
- Each row has a restrained icon, explicit relationship label and canonical record title; opens that canonical record.
- Omit absent links. Never infer a person/property/offer relationship.

**4. Due-date history**
- Quiet chronological log, oldest to newest.
- Each entry shows previous → new due date/time and recorded change timestamp, when available.
- Make the current due value visually identifiable without conflating it with the time of the change event.
- Omit the entire section when no due-date changes are recorded.

**5. Notes**
- Separate readable note surfaces, newest first.
- Note body is primary; author and timestamp are subdued metadata and shown only when stored.
- No create, edit, pin or delete controls on this page.

**6. Activity history**
- Final section, newest first, grouped under quiet date dividers.
- Each event: small timeline marker, concise event title, optional factual detail, actor and event timestamp only when recorded.
- Event timestamp must remain distinct from due date/time.
- Never synthesize page views, notification views, or inferred events.

### Visual system
- Single-column mobile-first RTL, consistent horizontal gutters, comfortable line length and generous separation between sections. Wider layouts keep the same reading order and use a comfortable max-width rather than stretching text.
- Strong hierarchy: task title first, section titles second, metadata/relationship labels quiet. Follow established Persian typography, numeral and date conventions.
- Approved light icy-blue/white palette and moderate Liquid Glass only. Blur/glass is restrained and selective; do not define dark-mode colors here.
- Consistent rounded surfaces. Elevation reserved for task summary and selective grouping; whitespace and subtle dividers take precedence over nested cards.
- Semantic restrained status colors only for actual task statuses. Historical entries and due-date changes remain neutral.
- Clear touch targets and affordance for back/canonical links. No decorative motion; navigation motion, if present, is subtle and state-neutral.

### Data and UI states
- Omit missing description, actor, timestamp, relationship and history. No guessed values, placeholder facts, fabricated records or empty cards.
- Omit empty due-date history, notes and activity sections. If all optional sections are absent, the task summary and valid canonical links are sufficient.
- Long notes/history use normal vertical scrolling. No sticky action footer, filters, pagination or toolbar actions.
- Loading state may use quiet skeleton placeholders matching final geometry; placeholders must never look like saved records.
- Page-level load failure: show a clear, non-destructive message that details could not be loaded and preserve a safe route back. Retry/recovery interaction is not specified in this design.
- Maintain readability at larger system font sizes and never rely on color alone to communicate status.

### Out of scope / requires separate owner approval
Task state-changing actions on this page; note creation/editing/deletion; rescheduling; cancellation/rejection/completion; overflow menu; attachments/media; filtering/search/pagination; event taxonomy changes; canonical relationship changes.

**Boundary:** Final UX/UI design only. No implementation, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment authorized.


## Person Profile — completed UX/UI specification (2026-12-16)

**Design status: COMPLETE for the current approved scope.** The customer information section remains FROZEN exactly as previously approved; this specification does not expand it.

### Final page order and structure
1. Identity/contact header.
2. Appointments and upcoming actions, only if real authoritative items exist.
3. Role-specific information with independent accordions for genuine roles.
4. Person-level communication/follow-up history and phone-number history.
5. Internal notes.
6. Profile activity/audit history.

One canonical person record, one continuous Persian RTL vertical page. No role tabs, duplicate profiles or sticky action footer.

### Identity and contact header
- Preserve the approved single row: photo/default avatar, full name and genuine recorded role chips.
- Primary phone below identity when available.
- Separate call, SMS, WhatsApp and Telegram icon shortcuts; render only with valid supporting contact details.
- Secondary operations remain in a restrained three-dot menu. This specification does not invent destructive or new account/identity actions; its action inventory remains limited to separately authorized existing capabilities.
- Messenger verification is per exact contact/person association: not verified, owner-confirmed, or unknown/unverifiable. A phone number, app handoff or account lookup is not proof of ownership, sending, delivery or reading. Changed numbers do not inherit verification.

### Appointments and upcoming actions
- Compact preview of actual upcoming appointments/actions linked to the person.
- Show recorded title/type, due/appointment time, actual status and canonical property/offer link when present.
- Open the same authoritative task/appointment; never create a duplicate. Task status and scheduling remain governed by Follow-ups.
- Sort nearest upcoming first. Show overdue only for genuinely open items with a real due time. Omit the section when there are no relevant items; do not fabricate reminders.

### Role-specific accordions
All applicable accordions start collapsed on first opening and can remain expanded simultaneously. Omit roles the person does not genuinely hold. Never infer roles from messages, inquiries, phone calls or unverified statements.

**Customer — FROZEN:** preserve the five approved groups unchanged: purchase/rental need; desired property characteristics; budget/financial conditions; preferred areas/priorities; customer notes/constraints. Keep optional staff-entered values, explicit unknowns, property-type relevance and strict matching. Do not expand this scope.

**Owner:** show only registered canonical property ownership relationships. Each property row may show thumbnail, title/location and recorded ownership share. Support multiple owners and properties; shares are optional, never inferred or auto-corrected. A total below 100% is incomplete; above 100% is invalid. Show primary property-contact designation only when recorded. Participation/development intent is separate and appears only when explicitly recorded. Property rows open the canonical property file. If no actual registered ownership relationship exists, omit the owner accordion entirely.

**Guard/caretaker:** show only recorded property assignments, explicit role label, current/previous assignment state when stored, canonical property links and available contact details. Never infer employment, authority, ownership, residence or assignment. If the role is genuine but no property association is recorded, show a short factual «ملک مرتبط ثبت نشده» line, not an invented property. Phone history remains in the shared contact section.

**Other people:** retain «سایر اشخاص» as one general catch-all; no nested taxonomy. Show only explicitly recorded relationship labels and canonical links to relevant property/project/person records. Builder/developer, representative, colleague or service-provider associations appear only when explicitly recorded. Do not duplicate property/project details; if no structured relationship exists, keep the section minimal and factual.

### Communication and phone history
- Person-level history is distinct from property/offer negotiations and task activity. Show only recorded interactions, newest first; channel/type, direction, summary, time and actor only when stored.
- A shortcut, messenger handoff, notification or page view is not proof of a conversation/message. Never label sent/delivered/read without reliable evidence for that exact state.
- Dedicated «شماره‌های تماس» subsection: current numbers first, one explicit primary designation, then previous numbers in quieter collapsed history. Preserve number/status/change dates when stored. Number replacement appends history; it never silently erases prior values or transfers messenger verification.
- Link a communication to a property/offer only when the canonical relationship is recorded. Do not copy full negotiation history into the person profile.
- If no communication is recorded, show a quiet one-line empty state, not a large blank card. This specification does not add a message-sending or call-logging workflow.

### Internal notes
- Separate internal notes from customer-facing messages and communication events.
- Newest first, readable body, subdued author/time only when stored.
- A note is not verified domain data and does not establish a canonical relationship. Do not duplicate note content in audit history; an audit event may indicate note change only if actually stored.
- Compact empty state when none exist. Note permissions/editor behavior are not expanded here.

### Profile activity/audit history
- Factual history of changes/actions on the canonical person record, newest first; concise event label, safely available changed-field context, event time and actor only when stored.
- Communication events remain in communication history; task lifecycle remains on its authoritative Follow-ups item; property/offer negotiations remain in property/offer history. Use canonical links rather than duplicating histories.
- Passive profile viewing does not reorder the People directory or create meaningful activity by default.
- Never fabricate actor, time, prior value, outcome or event. Use a compact empty state if no audit events exist.

### Visual system and interactions
- Mobile-first Persian RTL, single-column, consistent gutters, comfortable line length and ordinary vertical scroll.
- Approved light icy-blue/white palette and restrained Liquid Glass. Avoid nested translucent cards; use whitespace and subtle dividers.
- Compact identity header; quiet factual role chips; restrained consistent icons; clear hierarchy for name/title, section headings and metadata.
- Role accordions use subtle affordance and short transition; multiple may remain open. No sticky footer. Wider layouts keep the same reading order within a comfortable max-width.
- Maintain readability at larger system font sizes; never rely on color alone.

### Empty, loading and error states
- Omit inapplicable roles, absent shortcuts, unknown contact fields and absent relationships; no fact-implying placeholders.
- A genuine role with no expected relationship may show a short factual line, not an empty card.
- Quiet geometry-matched skeletons may be used while loading; they must not resemble saved records.
- Page-level load failure: clear non-destructive message, no fabricated/partial records presented as editable, safe back route. Retry mechanics are not specified.
- Preserve profile scroll context when returning from canonical records where supported.

**Scope boundary:** Customer information remains FROZEN. No new role taxonomy, identity merge, automatic ownership/participation inference, messenger verification automation, communication sending, task workflow, note permissions/editor, audit schema, backend/data/API changes or implementation authorization.


## 2026-12-16 — Property Experience implementation status (implementation note, not a new design approval)

The owner authorized implementation of the first usable property-management increment. The previously approved property hero/gallery visual baseline remains unchanged in character.

Implemented in the Flutter prototype:
- Existing large rounded property hero, restrained dark-gradient overlay and information hierarchy retained; factual property status added as a quiet hero label.
- Horizontal photo paging inside the hero; tap opens full-screen gallery with horizontal paging, visible count, close control, pinch zoom and downward dismissal.
- Media thumbnails open the gallery at the selected image. Media section is collapsed by default and supports adding photos, selecting a cover and removing photos.
- Owner, validity/review, offer, type-specific facts, notes and property-history sections are collapsed by default.
- Offer cards retain independent sale/rent records and expose each offer's own factual activity history.
- A compact linked-work section displays only exact incoming/task relationships and canonical person/offer context.

This note records implementation status only. It does not change the protected hero/gallery design decisions or approve a new interaction outside the existing property workflow.

Known gaps remain: durable media/storage, video, customer portal intake, live matching, dedicated offer detail route, map/3D/LiDAR/floor-plan features, device validation and production backend/security.


## HOSSEINI AI avatar motion language — owner-approved direction (2026-12-20)

- The five behavioral states are **idle/ready, listening, thinking, speaking and success**. This five-state model is authoritative; older four-state shorthand such as “ready, listening, processing, speaking” is superseded by the five-state model in the UX Decisions Log.
- Owner-approved motion character: soft, subtle, smooth, warm and pleasant. Animation must be restrained and purposeful, never flashy, noisy, childish, distracting or a cause of delay.
- Use small natural eye/blink/brow/mouth reactions, gentle easing, short quiet transitions and restrained internal light/edge highlights. Keep the original smiling 3D head identity unchanged across all states.
- Avoid sharp jumps, rapid repeated motion, strong pulsing, excessive glow, exaggerated expressions and continuous idle animation.
- Runtime truth is mandatory: show listening only while capture is active, thinking only while work is actually processing, speaking only while speech output is active, and success only after confirmed success. Never imply an operation succeeded based only on an animation.
- Respect OS reduced-motion preferences; reduced-motion mode must retain clear state communication without relying on animation. Keep the effect lightweight.
- **Still OPEN:** exact facial poses, duration/curves, transition matrix, success hold/fade, error/cancel indication, speech synchronization, component dimensions and implementation technique. These need a separate design review.
- This visual direction does not authorize image/asset generation, Figma work, code, tests, builds, merge, release or deployment.

## Launch screen — owner-approved delayed-load logo breathing (2026-12-20)

Preserve the current HOSSEINI logo asset and the simple launch-screen composition. When actual app startup remains pending beyond approximately 2 seconds, the logo may gently breathe through a restrained brightness/opacity variation (target range 90%–100%, approximately 2.8 seconds per cycle). It must never disappear, blink fully off, flash rapidly, or look like an error indicator. An occasional low-intensity light sweep may pass over the logo approximately every 6 seconds while the delayed-load effect is active.

The breathing effect is conditional on real startup work still being pending. It stops as soon as startup and logo precaching are complete, and the app transitions to Home without a fixed minimum display duration. Respect both system reduced-motion and accessible-navigation preferences by disabling the breathing effect. Keep the existing logo pre-cache behavior. Do not add a spinner, progress indicator, text, frame/border, or dependency.

The launch screen supports an optional local startup-initialization future. The current prototype does not yet have a substantial asynchronous startup task connected by default; do not invent artificial work to force the animation to appear. Wire real local initialization into this hook when such work exists.

**Implementation status:** Implemented on the dedicated launch-screen branch with widget tests. Device-level Android/iOS cold-start validation remains outstanding. This does not authorize APK/IPA builds, merge, release, deployment, or backend/data changes.


## Create (+) — Canva menu and form transition (Owner-approved 2026-12-25)

Preserve the menu and form-opening interaction from the Owner-supplied Canva-generated code. Treat this as a visual and interaction contract; do not replace existing HOSSEINI domain or form logic with prototype Canva data behavior.

1. **Open menu:** the compact Create (+) registration menu rises from the bottom with a smooth upward movement and coordinated fade-in.
2. **Backdrop:** simultaneously show a dark translucent scrim behind the menu. It dims the current page and blocks all interaction with the underlying content while the menu is open.
3. **Choose action:** when an action is selected, dismiss the menu state before presenting the selected form. Do not leave the menu visible behind or on top of the form.
4. **Open form:** the selected form enters from the bottom using the same smooth movement-and-fade language. Keep the transition continuous and visually consistent with the menu opening.
5. **Back/close:** closing the form returns to the registration menu; closing the menu returns to the exact originating screen/state. Preserve entered values while navigating within the flow unless the user explicitly discards them.
6. **Action inventory:** the currently approved Create menu contains only **ثبت ملک، ثبت مشتری، ثبت بازدید**. Older candidate inventories containing follow-up and quick-note actions are superseded. Follow-up work remains accessible from the Follow-ups workflow/calendar.
7. **Responsive behavior:** retain the approved menu height of approximately one-third and form height of approximately 70% of usable viewport height, adapting to safe areas and keyboard appearance. Keep the focused field visible and the primary action reachable.
8. **Accessibility:** respect reduced-motion preferences. When motion is reduced, preserve the same state order, modal scrim, interaction blocking, and clear transition feedback without relying on animation.

The exact motion duration, easing, opacity values, blur and scrim strength are not numerically frozen here. Do not invent values; inspect and preserve the source behavior where available, then validate on Android and iOS. This specification does not authorize changes to form fields, validation, domain logic, backend, API, database, migrations, or production data.
