# HOSSEINI REAL ESTATE — UI Foundation

## Current UI increment
- Flutter Android/iOS app shell with Persian RTL and Material 3 themes.
- A short, text-free launch screen using the original HOSSEINI head artwork inside a restrained glass orb.
- The original head identity is reused for the floating assistant entry point and the app launcher icon configuration.
- Five-position bottom navigation: Home, Files, centered Create (+), Customers, Follow-ups.
- Calendar is part of Follow-ups, not a separate bottom-navigation destination.
- Home uses Tehran business date conversion to Jalali, a quiet daily-plan empty state, and compact operational sections without fabricated KPIs or sample records.
- App-wide page transitions use a consistent iOS-inspired motion treatment on Android and iOS.
- Create sheet lists the five approved quick actions. Property and customer forms are connected; visit, follow-up, and note actions are visibly present but are not yet operational.
- Files workspace now includes global search, sale/rent transaction filters, all seven always-visible category tiles and counts, selectable category filters, active-filter chips, a separate advanced-filter sheet, sort controls, card/list presentation, and an empty state.
- Customers navigation now opens a dedicated customer workflow over the existing shared PersonRecord identity. It supports multiple independent needs per customer, separate stage and priority, stage filters, and explicit interaction/activity entries displayed with Tehran business time and Jalali dates. The timeline is process-memory-only; person edits, phone-number history, secure customer-link events, and durable persistence are not yet connected.
- Property and offer records are now separate in-memory models. A property can own multiple sale/rent offers; the Files filter selects properties by linked offers without duplicating the physical property. Property status and each offer status are independent.
- Property detail shows linked offers and supports adding/editing each offer through a dedicated flow. Property editing no longer edits offer terms.
- Property detail uses a shared-element Hero transition from the property card artwork into a larger detail hero. The hero overlays property title, neighborhood, area, category, and the primary linked offer terms.
- Property Detail presents a single photo hero with horizontal paging; tapping opens the full-screen album. The separate lower gallery is removed. Add/remove/select-cover controls are in the Property Edit form under «مدیریت رسانه‌های ملک». The selected cover is reused in the hero and Files cards. Photos still use process-memory local paths; durable storage, upload, encryption, and video playback remain unavailable.
- Property detail includes an owner/share section: multiple registered owner contacts can be linked with integer percentages; duplicate owners, non-owner contacts, invalid percentages, and totals above 100% are rejected. Totals below 100% are explicitly marked incomplete; no automatic normalization or inferred remainder is applied.
- Property detail includes an append-only, in-memory activity timeline for property creation/edits, owner-share changes, and offer creation/edits. Event timestamps are stored as UTC and displayed using the Tehran business-time offset and Jalali date.
- Property detail includes explicit information-validity states (`تأییدشده`, `اظهار مالک`, `تأییدنشده`, `نیازمند به‌روزرسانی`) plus independent last-reviewed and last-visited timestamps. Changing validity, recording a review, and recording a visit are separate owner actions and create local activity events; none is inferred from another.
- Category file cards use a larger photo with an overlapping icy information plaque. Each category exposes separate active and archive views; sold, rented, paused and archived property statuses are excluded from ordinary active results. Restoration changes only the property status and never silently reopens a closed offer.
- File cards use the selected property cover when available and retain a restrained placeholder when no cover exists or a local path is unavailable.

## Theme implementation — 2026-12-17

The owner-approved light theme is now implemented in the Flutter UI.

- Central palette tokens: `#78C6FF`, `#9DD7FF`, `#BCE7FF`, `#D6F0FF`, `#EAF7FF`, and `#F5FBFF`; readable neutral foregrounds remain separate from the palette.
- `HosseiniTheme.light` centralizes the scaffold canvas, shared surfaces, AppBar, cards, form fields, chips, dividers, buttons, floating action button, navigation, text and snack-bar styling.
- The application explicitly uses `ThemeMode.light`; no dark theme is exposed or inferred from the device setting. A dark palette remains unimplemented pending owner input.
- The bottom navigation is a floating frosted-glass dock with controlled translucency, backdrop blur, fine border/reflection and soft shadow. The quick-create sheet and HOSSEINI AI orb use the same icy glass language.
- Launch background, dashboard accents, property-directory placeholders, section accents and adaptive launcher-icon background are aligned with the approved palette.
- The protected Property Detail photographic hero and its restrained dark gradient are intentionally preserved.
- Semantic status colors and final typography/spacing tokens remain open for owner review; legacy teal/gold aliases are neutral readable foregrounds, not approved semantic colors.

**Verification:** GitHub Actions run [#49909429396](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49909429396) on the theme implementation completed successfully with Flutter 3.50.2, static analysis and 65 passing tests. This is CI validation only; Android/iOS device visual review and a new APK/IPA build have not been performed.

## Product boundaries
All active screens still use mock or in-memory UI state. No backend, production authentication, authorization, encrypted offline store, sync, conflict resolution, audit service, customer link service, or AI provider is connected. Do not enter real customer, owner, or property information.

## Existing functionality preserved
- Property/person in-memory create, edit, list, and detail flows.
- Seven approved property categories and explicit sale/rent selection in the current prototype form.
- Explicit category and transaction selection in the property form.
- Conservative matching prototype and regression tests.

## Files workspace limitations
- Category counts are derived from the current in-memory sample records, not production data.
- Search, category, transaction, sort, and layout controls are UI behavior over the current prototype records only.
- The current prototype stores `PropertyRecord`, `OfferRecord`, owner-share links, photo references, validity/review/visit fields, and property activity events in process memory only. Offer validation restricts transaction type, required price/terms, and transaction-specific statuses. Ownership validation enforces unique registered owners, integer shares from 1–100, and a maximum total of 100%; incomplete totals remain explicit. The activity timeline is not a durable audit log: events are lost when the process restarts and there is no server-side actor identity or tamper resistance.
- "Newest" and "recently updated" ordering currently use the prototype record ID as a temporary ordering proxy because the mock model has no creation/update timestamps. Price and area sorting parse the first numeric value from the current display strings; this must be replaced with typed numeric fields in the domain model.
- Photos are selected through `image_picker` and referenced by local paths in the in-memory prototype. Android/iOS native project scaffolding is generated by CI; `tool/configure_platform_scaffolding.py` adds the required iOS photo-library usage description after `flutter create`. Run that helper after generating local iOS scaffolding as well. This does not implement persistent media storage or protect selected files from OS cache cleanup.

## Verification
- GitHub Actions run [49472107475](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/49472107475) completed successfully on the customer-workflow code. Flutter dependency resolution, Android/iOS scaffolding and launcher-icon generation, static analysis, and all 34 regression tests passed. Earlier property-photo and validity increments also passed their recorded CI runs.
- This is CI validation, not a device-tested release. Native iOS build validation, Android/iOS device layout review, reduced-motion verification, and a distributable APK/IPA build remain outstanding.
- The committed dependency lockfile remains a pre-merge requirement.

## Next UI increments
1. Property detail hero, photo selection, cover handling, shared-element transition, and validity/review/visit prototype are implemented; durable media storage, video, and device review remain outstanding.
2. Customer stages, unified timeline, expiring-link activity, and quick customer creation flow.
3. Follow-up records, calendar interactions, reminders, and visit flow.
4. HOSSEINI AI listening/processing/speaking states and owner approval interactions.
5. Replace process-memory Property/Offer models with approved typed persistence and server contracts only after security, audit, and sync design.
6. Review Android and iOS layouts on real target devices and verify reduced-motion behavior.


## Property media and Files archive — 2026-12-17

- Property media management is reached through the Property Edit form, not a second gallery section in Property Detail.
- Category lists now distinguish active files from their archive. Restoration is an explicit owner action and does not change independent offer statuses.
- Category cards use the approved large-photo / overlapping-information-plaque composition.
- Video selection/playback, durable media storage, secure file copying, upload and device verification remain unimplemented.


## Owner-approved navigation and theme design update — 2026-12-17

### Floating navigation dock and assistant

- Preserve the existing five destinations: Home, Files, centered Create (+), Customers, and Follow-ups.
- The bottom navigation remains a floating rounded capsule, but must have more visual height and substance than the narrow concept mockup: comfortable vertical padding, larger icons/touch targets, and clear spacing. Use responsive sizing rather than fixed device-specific dimensions.
- The selected destination receives a distinct restrained frosted-glass surface.
- Keep the HOSSEINI AI control independent of the dock at the lower right. Preserve the original smiling 3D head artwork; subtle illumination is an accent, not a replacement.
- Opening the assistant should use a smooth transition from the floating control into its panel. This is a UI interaction specification only; the actual AI provider and voice/action capabilities remain unconnected.
- Light and dark variants must retain the same navigation geometry and interaction. Ensure readable contrast over changing screen content and respect reduced-motion preferences.

### Appearance settings and brand-color status

- Required appearance choices: Light, Dark, and System. Explicit user selection persists across launches and applies without restarting the app.
- Steel Blue (`#315C78`) is the owner's current preferred brand-color candidate, paired with restrained silver and neutral tones. It is not yet the final approved brand palette.
- Do not silently replace the currently documented light palette or invent a final dark palette. Validate the candidate against the original HOSSEINI head artwork, light and dark screens, app icon, and brand materials before final color approval.
- Exact dock dimensions, dark semantic tokens, final brand palette, and detailed motion curves remain open.

**Implementation status:** These are approved design requirements, not implemented code. The current implementation remains light-only as described above; Dark/System theme selection, persistence, and the revised dock/assistant motion require a later code change and regression/device verification.


## Navigation dock code increment — 2026-12-17

Implemented in Flutter source on `work/foundation-hardening`:
- Increased the floating bottom dock's reserved height from 84 to 98 logical pixels and increased its internal vertical padding.
- Increased the dock corner radius and backdrop blur, with slightly stronger surface opacity to protect readability over content.
- Increased navigation icon size and label size; selected-item background now animates with a restrained 220 ms ease-out transition.
- Preserved the existing five destinations and the separate lower-right HOSSEINI AI orb. The center Create action remains unchanged.

**Validation boundary:** source was updated through GitHub. Flutter formatting, static analysis, widget tests, Android/iOS device layout, and reduced-motion behavior have not yet been run for this increment. Do not treat this as verified or build an APK until the normal CI/test gate is run. The app still has only its previously implemented light theme; Dark/System selection, persistence, and a final dark palette are not implemented by this code increment.


## Standalone floating navigation capsule — 2026-12-17

The bottom navigation has been extracted from `AppShell` into
`lib/app/shell/hosseini_navigation_dock.dart` as `HosseiniNavigationDock`.

- The capsule owns the four page destinations and the central Create (+) action.
- Home, Files, Customers and Follow-ups remain in their approved order; Create remains the fifth position at the center.
- The previous `BottomAppBar` notch and externally docked FloatingActionButton have been removed. The create action is now physically part of the capsule.
- The HOSSEINI AI orb remains a separate control in the screen shell, outside the capsule.
- The component exposes selected destination, destination callback and create callback as explicit inputs; no page navigation or business workflow is embedded in the component.
- The capsule uses a responsive maximum width, full pill radius, frosted surface, restrained border/shadow, selected-state animation and accessible labels/tooltips.
- Reduced-motion preference disables the component's selection animation.
- A dedicated widget test file covers the four destinations, center Create action, callback separation and reduced-motion rendering.

**Validation boundary:** source and widget tests have been added to the working branch. Flutter formatter, analyzer and automated test execution have not yet been run for this increment. No Android/iOS device layout review or APK/IPA build has been performed. The current light-theme tokens are reused; this does not implement Dark/System themes or finalize the brand palette.


## Owner feedback implementation scope — 2026-12-17

The latest owner review and source gap audit are documented in
`docs/OWNER_FEEDBACK_IMPLEMENTATION_PLAN_2026-12-17.md`.

Additional requirements include a global property archive, direct archive action on Property Detail, simpler customer communications with explicitly associated Telegram/Instagram contacts, a standalone Jalali calendar entry, a streamlined Follow-ups screen, free-text task associations, a verified follow-up save path, generated property titles, reusable neighborhood choices, three-state parking/elevator values, transaction-specific pricing, reusable number grouping and Persian amount words, and a Home dashboard with daily quote and swipeable active ads.

The earlier visual direction remains in force: luxury/minimal HOSSEINI styling, a true floating capsule, icon-only navigation, separate assistant orb/transition, Light/Dark/System appearance and reduced-motion support. The latest navigation increment hides visible captions and renames the Customers destination to «مشتری‌ها» while retaining accessible labels and tooltips.

The new owner review supersedes the older per-category archive presentation with one global archive and requests that the visible incoming-items section be removed from the ordinary Follow-ups screen; underlying incoming data/history must remain intact.

**Implementation status:** the new checklist is approved and documented. Only the icon-only navigation / Customers label portion has been implemented in source at this point. Other items remain pending implementation and verification. No backend/database/migration changes or APK/IPA build are authorized.


## Owner-approved Version 3 UI updates — 2026-12-17

The current working branch includes the following UI changes, pending CI verification:
- Home motivation quote is rendered outside a bordered card and includes the owner's requested sample sentence.
- The Home section formerly titled “فایل‌های اخیر” is now “آگهی‌های فعال”, with horizontally scrollable active-property cards.
- Follow-ups has a standalone calendar icon that opens an in-app Jalali month grid; the “ثبت پیگیری” action is positioned below the calendar area.
- Incoming-item review cards are hidden from the ordinary Follow-ups screen. Incoming records and review history remain in the in-memory store and are not deleted.
- Both follow-up composers use free-text person/property references. These strings are stored in the task description; canonical person/property IDs remain null and no master records are created or mutated.
- Both save paths surface errors rather than silently failing.

These changes are not marked VERIFIED until the focused widget tests and GitHub Actions pass. See `docs/V3_IMPLEMENTATION_SCOPE.md` and `docs/OWNER_REVIEW_MINUTES_2026-12-17.md` for the complete approved scope and decision record.


## Version 3 property and contact UI update — 2026-12-17

The working branch now also includes:
- Property titles for new records are derived from property type and transaction type; the manual title input is removed. Existing titles are preserved during edit.
- Neighborhood entry uses a reusable in-session suggestion list and an explicit add-neighborhood action.
- Sale and rent forms have separate transaction-specific financial fields. A shared Persian digit parser, thousands formatter/input formatter, and integer amount-to-words helper are used.
- Applicable parking and elevator fields use the explicit three-state values “دارد / ندارد / نامشخص”.
- Property list cards use a full-photo background with a lower overlapping plaque; price is displayed on the plaque and the separate property-type badge is removed.
- Property detail includes an explicit archive action with confirmation. The shared archive filter includes all categories; sold, rented and stopped statuses are not silently converted back to active.
- Customer contact history is simplified. Telegram/Instagram handles are explicit person fields; corresponding icons appear only when saved. No handle is inferred from a phone number.

**Open verification:** GitHub Actions must pass for these changes. Native phone/SMS/social URL launching still requires confirmation of Android and iOS platform handlers; UI presence alone is not proof that the external app opens.


## Version 3 follow-up — 2026-12-17
- Dashboard appointment and important-follow-up cards have a slightly larger minimum height and more balanced content padding.
- Create-sheet action tiles now constrain labels to one line and use taller cells to avoid vertical overflow on compact phones.
- A completely empty property draft is rejected with a visible message; partial drafts are retained only when at least one meaningful field or attachment exists. Drafts remain in-memory only.
- Person creation still requires a non-empty name and at least one role; phone remains optional by approved design.
- Both follow-up creation paths require a non-empty title and a future due date. Empty submissions must not add a task; free-text person/property references remain optional notes and never link or mutate canonical records.
- These source changes and regression tests are committed to `work/foundation-hardening`. CI has not yet run on the new head; do not mark the changes verified until the checks execute successfully.


## Latest shell and Create-menu corrections — 2026-12-17

- The assistant orb remains a separate entry point and is now positioned within the safe body stack, outside the five-position navigation capsule. This avoids an off-screen hit target caused by the previous Scaffold FAB placement.
- The Create (+) surface remains for non-duplicate creation flows, is titled «ایجاد مورد جدید», and no longer duplicates the Follow-ups screen's «ثبت پیگیری» action.
- The daily dashboard section label follows the owner's latest wording: «برنامه‌های امروز».

These source changes are committed but remain unverified until a fresh GitHub Actions run passes. Dark/System appearance, durable preference persistence, and native device validation remain separate outstanding gates.
