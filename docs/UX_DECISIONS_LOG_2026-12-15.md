# HOSSEINI REAL ESTATE — UX Decisions Log (2026-12-15)

Status: owner-approved UX decisions captured during product-design discussion. This document records design intent; it does not claim that the described behavior is implemented.

## How to interpret this document

- "Approved" means the owner explicitly accepted the behavior in the design discussion.
- "Proposed / pending" means it was suggested but has not received explicit approval.
- This log captures the latest detailed UX decisions and supplements the broader product and UI documents.
- Where this log conflicts with older prototype documentation or implementation, do not silently assume either side is correct. Reconcile the domain taxonomy and implementation mapping with the owner before changing code.
- No backend, database, migration, production data, or application code change is authorized by this UX log.


## Main navigation — owner-approved decision (2026-12-15)

The Home screen's bottom navigation has five positions, in this order:
1. خانه (Home)
2. فایل‌ها (Files)
3. ثبت (+ / Create)
4. مشتری‌ها (Customers)
5. پیگیری‌ها (Follow-ups)

- "پیگیری‌ها" is an independent bottom-navigation destination, not merely a dashboard card or a submenu under Customers.
- The owner explicitly added Follow-ups as the fifth destination. Its detailed content, workflows, and screen design are intentionally deferred for a later design discussion; do not assume or finalize those details yet.
- The Create (+) action remains the central registration/creation entry point.

## 1. Files workspace

### Main Files screen — approved

- The Files landing screen must not be empty.
- Show a compact overview of active files across categories, newest first.
- The overview uses compact horizontal rows with a small property image and key details; do not use the large image cards here.
- Show a search field and an advanced-filter control.
- Show seven category tiles in a three-column arrangement:
  - اداری
  - تجاری
  - مسکونی
  - کلنگی
  - مستغلات
  - ویلایی
  - زمین
- "مستغلات" and "ویلایی" are separate, independent property categories. Do not merge villas into مستغلات or treat either as an alias for the other.
- Use the correct Persian spelling "مستغلات" (not "مستقلات") for the income-producing/investment-property category.
- Category tiles use a restrained icy/glass visual treatment, consistent line icons, rounded corners, subtle shadow, and small active-file counts where appropriate.
- Large image-led cards belong inside an individual category list, not on the mixed overview.

### Category list cards — approved

- Use a single-column vertical list.
- Each card has a large property photo with rounded corners.
- A separate white/icy rounded information plaque overlaps the lower edge of the photo.
- Price and property information appear below the plaque, not inside it.
- A thin divider at the bottom separates one property card from the next.
- Keep the card concise: property title/type, neighborhood, area, and status.
- The exact image aspect ratio remains open; 4:3 was discussed but not explicitly approved.

### Category archive — approved

- Each category has its own two distinct areas: active files and that category's archive.
- Sold, rented, and temporarily paused/stopped files move to the archive of their own category with distinct status labels.
- Archiving is not deletion. Preserve property data, photos, negotiations, and history.
- A file can be returned from archive to active only through an explicit owner action.
- Do not mix "فروخته شد", "اجاره شد", and paused/stopped states into one indistinguishable status.

### Search and filters — approved

- Search updates as the user types; no separate search-submit button is required.
- Search across relevant structured property and owner fields, not just the file title.
- Searchable examples include neighborhood, street, alley, district, owner name, property type, area, price, transaction type, floor, room count, and frontage.
- Normalize Persian/Arabic character variants and whitespace carefully (including ي/ی and ك/ک); do not normalize so aggressively that distinct values become false matches.
- Search works across categories.
- Advanced filters open in a bottom sheet and combine with the text query.
- General filter dimensions include category, location, area range, price range, transaction type, file status, and information-validity status.
- Category-specific filters appear only when their category is selected. مستغلات and ویلایی have separate category-specific filter definitions; do not share one combined "مستقلات/ویلا" category filter group.
- Show active filters as removable chips and show the result count.
- Support saved searches and sorting by newest, price, and area.
- Archived files stay out of ordinary results unless the user explicitly searches the archive.
- Unknown values must remain unknown; never treat missing numeric data as zero or as a confirmed match.
- Exact result-screen presentation (including final chip placement and count layout) is not yet fully approved.

### Category taxonomy — owner decision confirmed 2026-12-15

The owner explicitly confirmed seven separate property categories:
1. اداری
2. تجاری
3. مسکونی
4. کلنگی
5. مستغلات
6. ویلایی
7. زمین

"مستغلات" and "ویلایی" are distinct categories and must remain separate in the UI, domain model, filters, and records. The correct spelling for the income-producing property category is "مستغلات"; the earlier six-tile draft used "مستقلات" in error. Do not retain "مستقلات" as a separate category or as an alias unless a future explicit domain decision requires it. This decision resolves the previously open six-versus-seven category question. Existing records and filters must be mapped to the correct category during any future migration; do not silently merge or discard records.

## 2. Property detail screen

### Layout — approved

- Use expandable/collapsible information sections rather than a tabbed detail page.
- The top hero uses a large property image with rounded corners and a restrained dark gradient for title, location, price/offer, and status.
- Below the hero, organize information into clear cards/sections; avoid one very long undifferentiated block.
- The property detail screen includes sections for:
  - Property specifications and amenities
  - Owner and contact information
  - Photos and media
  - Negotiations and offers
  - History and activity
- Keep the HOSSEINI AI floating entry point available on the page.
- Add the building guard/caretaker phone number to property information.
- Add viewing/visit conditions to property information, including relevant schedule and prior-coordination notes.
- Guard phone and viewing conditions must be editable as part of the property record.

### Hero photo and gallery gestures — approved

- Swiping left/right within the hero-photo area changes photos for the current property.
- Tapping the hero photo opens the full photo album/gallery.
- The album supports browsing the property's photos; detailed gallery editing and media-retention behavior remain subject to the existing media/security roadmap.
- In the property detail screen, horizontal swipes outside the hero-photo region navigate to the previous/next property in the current list context.
- The list context must preserve the active category/search/filter/sort context when moving between properties.
- Do not use vertical swipes on the detail page as navigation commands; vertical movement on the detail page remains normal content scrolling.

### Full-screen photo viewer — approved

- Horizontal swipe changes to the previous/next photo.
- A downward swipe dismisses the full-screen photo viewer and returns to the property detail screen.
- The operating-system/back-edge gesture may also return, subject to native iOS/Android gesture conventions.
- Keep a visible, reliable back control; an edge gesture must not be the only way to exit.
- Avoid gesture conflicts between photo paging, property paging, vertical dismissal, and system navigation.

### Property navigation gestures — approved with interaction constraints

- On the property detail screen, horizontal navigation to adjacent properties is active only outside the hero-photo interaction region.
- The hero-photo region is reserved for photo paging and opening the album.
- Vertical movement on the detail page is scrolling, not a "back two screens" action.
- The previously discussed upward-swipe shortcut to jump back two screens was explicitly abandoned and must not be implemented.

## 3. New property registration flow

### Wizard structure — approved direction

Use a guided multi-step flow with category-specific fields. Selecting the property category determines which fields appear in the property-specification step.

Proposed six-step sequence accepted as the design direction:
1. Property category and transaction type.
2. Location.
3. Category-specific property specifications.
4. Price and financial terms.
5. Owner(s), contacts, guard contact, and viewing conditions.
6. Photos, additional description, review, and save.

The sequence is a UX structure, not a requirement that every step be completed before a draft can be saved.

### Draft behavior — approved

- Allow an initial/incomplete property record to be saved as a draft and completed later.
- Preserve entered values when moving backward between steps.
- Provide draft recovery if the user leaves the flow or the app is closed; the persistence mechanism must be designed safely and is not defined by this UX log.
- The exact minimum required fields for creating a draft have not been fully specified. The owner gave examples of initial information such as property type, neighborhood, and owner's phone number; do not hard-code a final mandatory-field list without confirming it.

### Field input principles — approved

- Use selectable controls when the answer comes from a known, limited set (e.g. elevator yes/no, storage yes/no, document/use type, floor, building age).
- Use free-text fields for open-ended identity and contact information such as names, addresses, phone numbers, and descriptive notes.
- For binary or bounded fields, provide an explicit "نامشخص" option where absence of information must not be confused with "ندارد".
- Use searchable selection lists for long option sets such as neighborhoods.
- Present options vertically, one option per row, rather than in a multi-column grid/table.
- This vertical-options decision does **not** mean every form field itself must be laid out in one vertical column; the owner clarified that the requirement concerned the option list presentation.
- Keep the form usable on mobile with comfortable touch targets and clear labels.

### Floor selector — approved

- Use a compact Wheel Picker (not a full-screen list and not a multi-column grid).
- The selected floor sits in the center and is visually emphasized.
- Nearby values appear above and below with a fading effect.
- The user scrolls/rotates the picker with a finger to reach other values.
- Floors from منفی یک through همکف and 1 to 9 are selectable in the wheel.
- Floors above 9 are entered manually.
- Other basement levels below منفی یک can be entered manually.
- Include an explicit unknown state where appropriate.
- Store the floor as a typed numeric/structured value, not as arbitrary display text, so filtering and sorting remain reliable.

### Building-age selector — approved direction

- Building age should be selected from a bounded set rather than typed as free text for ordinary cases.
- The discussed options are: نوساز, ۱ تا ۵ سال, ۶ تا ۱۰ سال, ۱۱ تا ۱۵ سال, ۱۶ تا ۲۰ سال, ۲۱ تا ۲۵ سال, ۲۶ تا ۳۰ سال, بیش از ۳۰ سال, and نامشخص.
- The exact underlying representation (age band vs. numeric age plus display band) must be decided in domain design before implementation.

### Other example fields

- Administrative properties may have selectable document/use classifications such as اداری and موقعیت اداری.
- Elevator and storage should use clear selectable states (دارد / ندارد / نامشخص).
- The category-specific schema must be reviewed per category; examples in this log are not a complete field inventory.

## 4. General UX quality rules

- Prefer structured data and consistent selection controls when the domain has a finite set of values.
- Do not force users to invent wording for standardized attributes.
- Never equate unknown with false, zero, or absent.
- Use free text where the value is inherently personal, descriptive, or unbounded.
- Keep interactive controls compact; do not open a full-screen selector for a short or numeric list when a small picker is more efficient.
- All gestures must have clear ownership by screen region and must not conflict with normal scrolling or native OS navigation.
- Android and iOS must receive equivalent, predictable behavior, while respecting platform navigation conventions.

## 5. People directory and owner relationships — owner-approved decisions (2026-12-15)

### One shared person record with multiple roles — approved

- The app has one canonical person record per real-world person. Role-specific lists (owners, customers, guards/caretakers, representatives/contacts, and other people) are views over that shared people directory, not separate duplicate address books.
- A person may hold multiple roles at the same time. For example, the same person can appear in both the Owners list and the Customers list; selecting either entry opens the same underlying person record.
- Shared identity and contact details live on the person record. Relationships, notes, negotiations, and activity that belong to a particular property or transaction remain attached to that relevant property/transaction context; person-specific contact history remains on the person timeline.
- Do not create a second person record merely because the person is being added under another role.

### Owner entry in property registration — approved

- The owner section starts with one default owner card. The user can add another owner/partner through an explicit "افزودن مالک دیگر" action when needed.
- The owner can be selected from existing people records. If no suitable record exists, the user can create a new person record in the same flow and then attach that person as an owner. The final choice of the person-first flow is approved.
- Name and phone entry should support bidirectional suggestions: entering a name suggests matching people and their known phone numbers; entering a phone number suggests the associated person. Suggestions must provide enough distinguishing information (such as masked/known phone and relevant relationship context) to prevent mistaken selection.
- Matching suggestions are not automatic identity merges. If there are multiple possible matches, require explicit user selection. If a phone number is already associated with another person, warn and let the user resolve it; never silently merge or overwrite records.
- A person may have multiple phone numbers. Preserve phone-number history and statuses; changing a primary number must be an explicit action and must not erase the previous number or its history.
- An unfinished property draft must not silently publish an incomplete person into the confirmed shared directory. Keep draft-created person details in a draft/pending state until the appropriate save/confirmation step; the exact persistence mechanics remain a technical design task.

### Multiple owners and ownership shares — approved domain rules

- Support multiple owners for a property. A default single owner card is shown initially; additional owners are optional and explicitly added.
- Ownership share is optional and may be entered only when known/confirmed. Never infer, auto-divide, normalize, or silently adjust shares.
- If shares are supplied, a total of exactly 100% represents a complete allocation; a total below 100% is incomplete and requires clear indication; a total above 100% is invalid. Do not silently repair any total.
- Prevent the same person from being attached as an owner more than once to the same property.
- A person without the Owner role must not appear in the property's owner list merely because their contact details were entered elsewhere.
- Representatives/agents/contacts are separate people and must not be mistaken for owners. Their representative relationship/authority must be explicitly recorded.
- Allow one owner to be designated as the primary contact for the property while retaining all other owners. Preserve the history of changes to the primary contact.
- Participation intent is independent from ownership: multiple owners or a redevelopment/old property do not imply willingness to participate in a construction partnership.

### Role-specific people lists — approved

- Add an "مالکین" view under the people/customers area. It is populated from people who have the Owner role through their property relationships.
- Provide corresponding role-based views for Customers and Guards/Caretakers, with a general "سایر اشخاص" view for people such as representatives and contacts where appropriate.
- The role lists are not independent contact databases. The same canonical person may appear in multiple lists and opens the same person record from each.
- When a new owner, customer, or guard is added through a property/customer workflow, associate the role with the shared person record rather than copying the identity into a separate directory.
- The owner/person data should be reusable in future forms: typing a name or phone should suggest existing records, while still allowing an explicitly confirmed new record.

### Not yet designed or not yet approved

- Exact screen layout and interaction details for the shared people directory and its role-based lists.
- Final minimum required fields and confirmation timing for creating a person from an unfinished property draft.
- Exact duplicate-resolution workflow for ambiguous names, shared family phone numbers, recycled numbers, or multiple people using one contact number.
- Exact representative-authority types and supporting evidence fields.
- Exact design of owner-share entry and validation messages, beyond the approved domain rules above.
- Final mandatory fields and validation rules for each property-registration step.
- Exact category-specific fields and option dictionaries for every property category, including separate definitions for مستغلات and ویلایی.
- Final result-screen layout for search and filters.
- Exact gallery editing, persistent media storage, video, and sharing behavior.
- Exact visual dimensions, spacing, and final interaction prototypes for all controls.
- Reconciliation of the six latest visible category tiles with the older seven-category prototype/domain taxonomy.
- Final mandatory fields and validation rules for each registration step.
- Exact category-specific fields and option dictionaries for every property category, including separate definitions for مستغلات and ویلایی.
- Final result-screen layout for search and filters.
- Exact gallery editing, persistent media storage, video, and sharing behavior.
- Exact visual dimensions, spacing, and final interaction prototypes for all controls.
- Reconciliation of the six latest visible category tiles with the older seven-category prototype/domain taxonomy.


## 6. Person profile and communication shortcuts — owner-approved (2026-12-15)

- A person may have an optional profile photo. If no photo is available, show a neutral default avatar; do not require a photo to create or use a person record.
- The shared person profile should include relevant communication details, including phone numbers and WhatsApp/Telegram contact information when available.
- Provide direct communication shortcuts in the person profile for:
  - Phone call
  - SMS/text message
  - WhatsApp
  - Telegram
- Tapping a shortcut should open the corresponding native app/action for the selected, explicitly associated contact detail. Do not silently guess which number or account to use when multiple options exist.
- A phone number alone is not proof that a WhatsApp or Telegram account belongs to that person. Messenger account/link/username association must be explicitly supplied or otherwise verified before it is treated as that person's confirmed contact.
- Keep the existing phone-number history and explicit-primary-number rules. Messenger contact details must not overwrite or replace the person's phone history.

### Still open
- Exact profile layout and ordering of profile sections.
- Whether WhatsApp/Telegram details are stored as phone number, username, profile link, or a combination; support should be based on the verified contact method available.
- Exact verification method/status labels for messenger accounts.
- Behavior when the target app is not installed, the number is invalid, or several numbers/accounts are available.


## 7. Person profile header — owner-approved (2026-12-15)

- The person profile opens with a compact header: back control, person photo/avatar, full name, role labels, and a concise secondary detail such as location when available.
- The person photo is optional; show a neutral default avatar when absent.
- Include an edit affordance in the header.
- Place four quick communication actions directly below the identity row: call, SMS, WhatsApp, and Telegram.
- The header should make identity and communication immediately accessible without consuming excessive vertical space.
- The exact secondary detail displayed beside/below the name remains context-dependent and must not show fabricated or unavailable data.


## 8. Person profile content layout — owner-approved direction (2026-12-15)

- Below the compact identity/communication header, organize the person profile as one vertically scrollable page with concise expandable/collapsible sections rather than separate tabs for each topic.
- Show upcoming appointments and near-term actions prominently near the top of the profile content.
- Show role-specific sections only when relevant to the person's roles:
  - Customer: property links sent, properties/visits arranged or completed, customer requests/interests, negotiations, and follow-up history.
  - Owner: properties owned (with an action to view the full property list), completed transactions, concise transaction summaries, property-related negotiations/offers, and upcoming appointments.
  - Multi-role person: show the relevant sections for each applicable role within the same canonical profile.
- Shared sections may include notes, contact/communication history, and activity/audit history.
- Transaction summaries should be concise and factual; where available, show the property, transaction type, amount, date, and status. Do not invent missing values.
- The profile's visual language, spacing, typography, cards, and interactions must remain consistent with the approved HOSSEINI app design system; do not design this screen as a visually separate product.
- This is an approved initial design direction, not a claim that the final layout is immutable. Review the profile after real use and allow future owner-proposed refinements without treating them as current approval.
- Detailed ordering within each role section, exact fields, empty states, and navigation destinations remain open for later design.

## 9. Person profile section order and in-app call logging — owner-approved (2026-12-15)

- Keep the initial person-profile scope intentionally focused; do not expand it into an unnecessarily complex CRM screen before real use.
- Within the single vertically scrollable profile, use this initial section order:
  1. Upcoming appointments and near-term actions.
  2. Role-specific information (customer/owner sections as applicable).
  3. Communication and follow-up history.
  4. Internal notes.
  5. Important profile activity/history.
- This is the initial practical order and may be refined after real use through a separate owner-approved design decision.
- When the user initiates an outgoing call from the app's person-profile call action and the app hands the selected number to the native phone/dialer flow, record a call-attempt event on that person's history.
- Record at least the event date/time and destination phone number, linked to the relevant person. Preserve which number was used if the person has multiple numbers.
- Distinguish "call initiated / handed off to phone app" from "call connected/completed". Opening the dialer or handing off a number does not prove that a call was placed or answered.
- Only record a connected/completed outcome if the platform provides a reliable, permitted signal. Otherwise retain the event as an initiated call attempt with no invented outcome.
- This approved scope covers calls initiated through the app; it does not imply access to or automatic logging of calls made outside the app.
- Platform/API feasibility, permissions, and exact event statuses must be validated during technical design for both Android and iOS. Do not promise call-duration or answer-status detection unless supported by the platform and permissions.

## 10. People list ordering — owner-approved (2026-12-15)

- Show all people in one continuous, phonebook-style list. Do not split newly created people and active customers into separate sections.
- Default ordering is by the person's most recent meaningful activity/update, newest first. A newly created person therefore appears near the top; when the user later updates that person's information or records a meaningful interaction such as arranging a property visit, that person moves up according to the new activity timestamp.
- The list should remain simple and predictable. Show concise supporting context (such as role and latest activity) where useful, without turning each row into a large card.
- Role filters are Customers, Owners, Guards/Caretakers, and Other people; there is no All people filter. Customers is the default selected view when the People screen opens. Search remains available across the currently selected role view; filtering must not create duplicate person records.
- Do not use this list as the full follow-up or matching workspace. Dedicated Follow-ups and customer/property matching areas handle those workflows; the people list is primarily the unified directory and quick entry point to person profiles.
- Define which events count as meaningful activity during implementation/design refinement. Do not let incidental background reads or passive screen opens reorder the list.

## 11. Quick customer creation from Home — owner-approved (2026-12-15)

- The quick customer-registration flow is launched from the existing Home-screen Create (+) action.
- The initial customer form contains: name, phone number, budget, desired area range (متراژ), preferred location/area (محدوده), and company or occupation (شرکت یا شغل).
- Name and phone number are the only required fields for initial creation.
- Budget, desired area range, preferred location, and company/occupation are optional. Missing optional information must never block saving the customer.
- A customer can be saved with only name and phone number, then enriched later from the shared person profile.
- This quick-create flow must attach to the shared canonical person directory. Before creating a new identity, show relevant existing-person/phone matches where applicable; require explicit selection and never silently merge or overwrite a person based on name or phone alone.
- Detailed validation and data representation for budget, area range, and preferred location remain to be refined; do not invent mandatory subfields that contradict the approved optional nature of these fields.

## 12. Quick customer save destinations and profile editing — owner-approved (2026-12-16)

- After a successful quick customer save from Home, offer two explicit next actions:
  1. **ذخیره و بازگشت** — return to the Home screen.
  2. **ذخیره و تکمیل پروفایل** — open the newly saved person's canonical profile directly so the user can complete additional information.
- The same person profile must also be reachable and editable from the Customers section. The user is not required to complete the profile immediately after quick creation.
- Editing from either entry point updates the same canonical person record; do not create a second customer/person record or a separate profile.
- Existing identity-matching safeguards remain in force: no automatic merge or overwrite based only on name or phone number.

## 13. Quick customer form structure — owner-approved (2026-12-16)

- The quick customer form is a standalone, single-page form, not a small modal or bottom sheet.
- Keep the two required identity fields (full name and phone number) first, under a clearly identified essential-information section.
- Place budget, desired property-area range, preferred location/area, and company/occupation below in a clearly identified optional-information section.
- Keep the form short and direct: no multi-step flow for quick creation, and no optional field may block saving.
- Keep the primary save action readily accessible. After successful save, present the already-approved explicit destinations: return Home or open the person's profile to complete it.
- This approval covers functional structure and information hierarchy only. Visual styling, colors, effects, icons, animation, and detailed visual treatment are intentionally deferred until the Home-screen Create (+) flow is designed, so the form can be styled consistently with the overall app.

## 14. Duplicate phone handling during quick customer creation — owner-approved (2026-12-16)

- Name and phone number are the primary identity/validation fields for quick customer creation; optional property-interest fields must not distract from these checks.
- If the entered phone number already belongs to an existing person record, stop creation of a new person and clearly show the existing matching profile.
- Offer a direct action to view/open the existing profile, plus a way to return to the form and correct the phone number.
- Do not silently merge, overwrite, or create a second person record for the same matched phone number. The user must review the existing record and make an explicit choice.
- Detailed name normalization, phone formatting, international-number support, and any exceptional shared-number workflow remain to be specified; this approval does not define those rules.

## 15. Name validation and similar-name suggestions — owner-approved (2026-12-16)

- Full name is required for quick customer creation and must contain meaningful name text; an empty or whitespace-only value is invalid.
- Trim leading/trailing whitespace and normalize repeated spacing for comparison/display where appropriate; do not silently alter the person's actual name beyond safe whitespace cleanup.
- A value consisting only of digits is not accepted as a person's name.
- When similar existing names are found, suggest the matching people and their relevant identifying context so the user can review them.
- Similar-name matches are advisory only: they must not block creation by themselves, and must never trigger automatic merge or overwrite. Distinct people may legitimately share the same name.
- Exact name similarity algorithm, Persian character normalization, and handling of punctuation or compound names remain to be specified.

## 16. Mobile number only for quick customer registration — owner-approved (2026-12-16)

- The quick customer form accepts mobile phone numbers only; landline telephone numbers are out of scope and must not be accepted in this field.
- Validate against supported Iranian mobile-number formats. The proposed default domestic form is the Iranian mobile format beginning with 09; exact accepted normalized formats and any international mobile-number support must be defined before implementation.
- Normalize equivalent presentation variants for matching, including Persian/Arabic versus Latin digits and harmless spaces or hyphens, so formatting differences do not bypass duplicate detection.
- Normalization is for canonical comparison/storage only; it must not turn an actually invalid number into a valid one.
- Existing duplicate-phone behavior remains: stop new-person creation, show the existing profile, and allow opening it or returning to correct the number.

## 17. Desired property-area range in quick customer form — owner-approved (2026-12-16)

- Capture the customer's desired property area as an optional minimum/maximum range.
- Both bounds are optional; the user may enter only a minimum, only a maximum, both, or neither.
- If both bounds are supplied, the minimum must not exceed the maximum; show a clear validation message otherwise.
- An empty area range must never block saving the customer.

## 18. Customer preferred locations — owner-approved (2026-12-16)

- Preferred location/area is optional and supports selecting multiple areas for one customer.
- Provide a searchable selection experience so the user can choose more than one known area (for example, Vanak, Jordan, and Elahiyeh).
- Allow the user to enter a location/area that is not present in the predefined options; do not force an inaccurate nearby choice.
- Leaving preferred location empty must never block saving the customer.
- The authoritative area taxonomy, hierarchy, spelling/alias normalization, and treatment of custom entries in later property matching remain to be defined.

## 19. Customer company or occupation field — owner-approved (2026-12-16)

- Company or occupation is a single optional free-text field in the quick customer form.
- Do not require selection from a predefined occupation/company list in the first version.
- The user may enter a company name or an occupation/title; leaving the field empty must not block customer creation.
- Keep this field simple for the first version; do not introduce employer directories or complex employment structures as part of quick registration.

## 20. End-to-end quick customer creation — reconciled owner-approved specification (2026-12-16)

This section consolidates the approved quick-customer decisions above. If an earlier summary is less specific, use this consolidated flow as the current UX reference; it does not authorize implementation.

### Entry, form, and save
- Entry point: Home screen → central Create (+) → add customer.
- Open a standalone, single-page form, not a modal or bottom sheet. Visual styling is intentionally deferred until the Home/Create flow is designed.
- Present **اطلاعات ضروری** first: full name and mobile number. Present **اطلاعات تکمیلی** second: budget range, desired property-area range, preferred locations, and company/occupation. Clearly mark all additional fields optional.
- Only a valid full name and a valid mobile number are required for a new customer record. The customer may be saved with only these two values.
- After a successful save, offer **ذخیره و بازگشت** (Home) and **ذخیره و تکمیل پروفایل** (open the same person's canonical profile). The profile is also editable later from Customers; both routes edit the same person record.

### Identity and validation
- Full name must not be empty/whitespace-only or consist only of digits. Safely trim outer whitespace and normalize repeated spaces for comparison/display. Similar existing names are suggestions only and do not block creation or cause automatic merging.
- The phone field accepts mobile numbers only; landlines are rejected. Validate supported Iranian domestic mobile formats (the proposed domestic pattern begins with 09). Normalize Persian/Arabic and Latin digits and harmless spaces/hyphens for canonical comparison so equivalent representations match. Formatting cleanup must not make an invalid number valid.
- Before creating a new person, check the normalized mobile number against the shared canonical people directory. If it already exists, stop new-person creation and show the existing person's matching profile. Offer opening/viewing that profile or returning to correct the number. Do not silently merge, overwrite, or create a second person record for the same matched number.
- Similar names alone never establish identity. The exact name-similarity algorithm and Persian character/punctuation normalization remain open. Exceptional shared-mobile-number handling and international mobile-number support remain open; do not invent behavior for these cases.

### Optional customer-interest fields
- **Budget:** optional minimum/maximum budget range. Either bound may be entered independently, both may be entered, or both may remain empty. Budget must use the app's approved Toman currency convention. Exact validation for a reversed range remains to be finalized; do not silently swap or correct values.
- **Desired property area:** optional minimum/maximum range in square metres. Either bound may be entered independently, both may be entered, or both may remain empty. If both are present, minimum must not exceed maximum; otherwise show a clear validation message. Empty area values never block saving.
- **Preferred locations:** optional multi-select from searchable known areas, with support for entering a custom area not present in the list. Do not force a nearby substitute. Empty location values never block saving. Canonical area taxonomy, aliases, and downstream matching of custom entries remain open.
- **Company/occupation:** one optional free-text field for company name or job title. No mandatory picker or employer directory in v1. Empty value never blocks saving.

### Scope boundary
- This is a quick customer-intake flow, not a full customer-profile editor or a multi-step CRM workflow. Additional profile details can be completed later from the canonical person profile.
- This specification records approved UX behavior only. It does not authorize code, database, API, migration, or deployment changes.

## Quick customer creation — owner clarifications and superseding decisions (2026-12-16)

The following owner clarifications are the latest authority for the quick-customer flow. Where earlier sections (including sections 14, 16, and 20) conflict with this addendum, this addendum supersedes them.

### Offline-first save and later synchronization — approved
- A customer must be savable when the device has no internet connection.
- Save the new customer locally on the device using the app's approved encrypted local-storage approach.
- Mark the record as pending synchronization and automatically queue it for synchronization with the server when connectivity returns.
- Loss of connectivity must not discard the locally saved customer or block the user from completing registration.
- Synchronization must respect the existing source-of-truth and conflict rules: do not silently overwrite data; record conflicts and leave decisions requiring owner input for explicit resolution.
- The exact sync indicators, retry/backoff behavior, and conflict-resolution UI remain technical/design details for later; this approval does not authorize implementation.

### International mobile numbers and shared numbers — approved
- Iranian mobile-number formats are the default/preferred entry experience.
- Valid international mobile numbers must also be accepted; the form must not be restricted to numbers beginning with 09.
- Landline numbers remain outside the quick-customer mobile field.
- A single phone number may legitimately be associated with multiple distinct people (for example, spouses or family members).
- A phone-number match must therefore be treated as a possible shared contact, not definitive proof that the person already exists. Show a clear warning/context and let the user explicitly continue associating the number with a new person when appropriate.
- Preserve separate canonical person records. Never merge people, overwrite one person's identity, or reject a distinct person solely because their phone number is already associated with someone else.
- The exact international validation/formatting rules and the detailed shared-number warning/confirmation interaction remain to be specified before implementation.

### Visual treatment — approved constraint
- The quick-customer form must follow the established HOSSEINI visual system and feel consistent with the rest of the app.
- Do not spend disproportionate design time on bespoke visual effects or polish for this form at the current stage. Prioritize clarity, speed, readability, and consistency; detailed visual refinement can follow with the Home/Create (+) flow.

## Global Create (+) entry and form-sheet behavior — owner-approved (2026-12-16)

### Entry panel
- Tapping the central Create (+) item in the five-item bottom navigation opens a compact panel from the bottom, approximately one-third of the usable screen height.
- The panel presents compact, recognizable icons for the available creation actions rather than a tall text-heavy menu. The exact final icon set, ordering, labels, and whether every proposed action is included remain to be confirmed.
- The current candidate actions are: register property, register customer, record a visit, create a follow-up, and add a quick note. Listing these as candidates does not independently approve the detailed workflows for visits, follow-ups, or notes.
- Keep the panel visually consistent with the HOSSEINI restrained glass/minimal design language and make touch targets comfortably usable.

### Selected form sheet
- Selecting an action dismisses the icon-selection panel and brings up the corresponding form as a bottom sheet rising from the bottom, covering approximately 70% of the usable screen height.
- The icon panel and selected form must not remain stacked or visible simultaneously; treat this as a clear transition from action selection to the selected form.
- Use one consistent interaction pattern across creation actions, while allowing each action to present its own form content and workflow.
- The selected form should have a clear title, close affordance, scrollable content when needed, and an accessible primary save action.
- Closing the form returns to the compact action-selection panel; closing the action-selection panel returns to the screen from which Create (+) was opened.
- Preserve entered form data when navigating within the flow or returning from the form to the action panel, unless the user explicitly discards it.
- The approximately one-third and 70% heights are responsive proportions of the usable screen area, not fixed pixel heights. Adapt to device dimensions, safe areas, orientation, and available viewport.

### Keyboard and focus behavior — approved requirement
- When the software keyboard opens, the form must adapt to the reduced available viewport rather than allowing the keyboard to cover the active field or primary save action.
- Keep the focused field visible and scroll it into view as needed.
- Keep the primary save action reachable above the keyboard, or otherwise provide a predictable layout that makes it accessible without hiding entered content.
- Avoid abrupt resizing, clipped fields, trapped scroll regions, or competing gestures between the sheet and the keyboard.
- Validate the behavior on both Android and iOS, including different screen sizes and keyboard configurations.

### Scope boundary
- This decision approves the overall Create (+) interaction pattern and keyboard-usability requirement. It does not finalize the exact icon artwork/order, the complete action inventory, detailed form fields for visits/follow-ups/notes, or implementation mechanics.
- No application code, database, backend, API, migration, or deployment change is authorized by this UX decision.


### Create (+) action-panel visual arrangement — approved 2026-12-16
- Arrange the action choices in a two-row, three-column grid.
- Use simple, consistent line icons, with a short label centered below each icon.
- The current illustrative five actions are Property, Customer, Visit, Follow-up, and Note; leave the sixth grid position empty for now.
- The five-action list is still provisional, not a finalized action inventory. The empty sixth position is intentional and must not be filled with an invented action.
- This confirms the grid arrangement and icon/label treatment only; exact icon artwork, ordering, and final action inventory remain open.
- No application code, database, backend, API, migration, or deployment change is authorized.

## Home visual direction — owner-approved preliminary theme (2026-12-16)

This addendum records the current visual direction reached through dashboard mockup review. It is an approved preliminary theme and layout direction, not a final pixel-perfect specification. It may be refined in later design reviews. The owner intends to provide a separate dark-mode palette later; do not infer or finalize dark-mode colors now.

### Overall visual language
- Use a light, airy HOSSEINI visual theme based on the owner's icy-blue and white palette.
- The main material reference is the floating iPhone Liquid Glass Dock: it should feel like a real, softly dimensional glass object layered above the screen, not merely a white rounded rectangle.
- Compared with a highly transparent glass treatment, make the glass moderately more opaque/frosted so the surface and its content remain readable while the background is still subtly perceptible.
- Preserve restrained depth, soft edge reflections, gentle blur, and subtle shadows. Avoid excessive glow, harsh outlines, heavy shadows, or overly transparent surfaces.
- This is the current light-theme direction. The dark-mode palette and its corresponding material treatment are intentionally pending the owner's later input.

### Home-screen content direction
- Place a short motivational line above the main daily-plan area.
- The main image-backed/visual panel area is intended for the daily agenda/plan, not for a dashboard KPI card presenting "today's visits" and "active properties" as the main hero content.
- The glass surface associated with the daily-plan area should align with the dimensions of its supporting visual/background area; reduce transparency somewhat compared with the earlier mockup and position this section slightly lower on the screen.
- Replace the earlier "دسترسی سریع" (Quick Access) block with a compact notifications-and-messages area where notifications and incoming messages can be seen.
- Replace the earlier "املاک اخیر" (Recent Properties) section with "آگهی‌های فعال" (Active Listings), using the same general image-led property-card presentation as the reviewed mockup.
- Exact copy, data density, card dimensions, image treatment, and interaction details remain open for subsequent design review.

### Bottom navigation material and icon treatment
- Use a floating, unified, rounded glass dock inspired by the iPhone Liquid Glass Dock reference supplied by the owner.
- The dock should have a moderately frosted/less transparent glass appearance while retaining visible depth and subtle background transmission.
- Navigation icons should appear very slightly raised above the glass surface, as if separated from it by a tiny gap, with a very soft contact shadow on the glass. The effect must remain extremely subtle.
- The central Create (+) control should remain perfectly circular. Avoid a broad white halo or surrounding treatment that distorts its circular silhouette.
- In its resting/unselected state, the + control should sit nearly flush with the dock or protrude only minimally. A slightly greater lift/protrusion may be used for its selected/active state, provided the control remains circular and visually balanced.
- Exact dimensions, active-state animation, blur/material parameters, and platform-specific implementation remain open for later design and technical validation.

This entry records design direction only. It does not authorize implementation, code, database, backend, migration, merge, or deployment changes.


## Quick-customer presentation — owner superseding decision (2026-12-16)

This explicit owner decision supersedes every earlier statement in this log that quick-customer creation uses a standalone single-page form or is an exception to the general Create (+) form-sheet pattern.

- Entry: Home → central Create (+) → Customer.
- The Create (+) action-selection panel closes as the customer form opens; the two surfaces must not stack.
- Quick-customer creation uses the same selected-action bottom-sheet presentation as the general Create (+) pattern, covering approximately 70% of the usable viewport height (responsive, not fixed pixels).
- Retain the already approved quick-customer content hierarchy and behavior: one direct single-page form; required full name and mobile; optional budget, desired area range, preferred locations, and company/occupation; no multi-step intake flow.
- Preserve entered values when moving back to the action panel unless the owner explicitly discards them. Respect safe areas and keyboard/focus behavior; keep the focused field and primary save action reachable.
- After save, retain the approved choices **ذخیره و بازگشت** and **ذخیره و تکمیل پروفایل**, both connected to the same canonical person record.
- This decision resolves only the presentation conflict. It does not finalize remaining field-validation details, the complete Create action inventory, visual polish, or implementation mechanics, and it does not authorize code/backend/database changes.


## People directory filters — owner-approved decision (2026-12-16)

The owner approved a simplified role-filter structure for the shared people directory:

- Remove the **All people / همه** filter; it is unnecessary for the primary workflow.
- Show exactly four role filters: **مشتری‌ها** (Customers), **مالکین** (Owners), **نگهبان‌ها** (Guards/Caretakers), and **سایر اشخاص** (Other people).
- Open the People screen with **مشتری‌ها** selected by default.
- Keep search at the top of the list.
- **سایر اشخاص** is intentionally a general-purpose catch-all role view for people associated with real-estate work who do not belong in the other three views. Do not invent predefined subcategories or a nested role taxonomy for it at this stage.
- Preserve the canonical shared-person model: a person with multiple roles may appear in each applicable filtered view, but every entry opens the same person profile; never create duplicate person records to populate role views.
- This is a functional information-architecture decision, not a visual styling approval or implementation authorization. Detailed event taxonomy for meaningful-activity sorting remains open.


## 10. Role-specific person-profile sections — owner-approved (2026-12-16)

- Keep exactly one canonical person profile even when the person has multiple roles.
- Within the existing **اطلاعات اختصاصی نقش‌ها** area, show a separate expandable/collapsible section for each role that actually applies to that person (for example, **اطلاعات مشتری** and **اطلاعات مالک**).
- Each role section can be opened or closed independently. Do not create a separate profile or duplicate the person's identity for another role.
- Show only the role-specific information relevant to the person's assigned roles. Do not display empty sections for roles the person does not have.
- Keep the already approved overall profile section order unchanged: appointments/actions; role-specific information; communication/follow-ups; notes; activity history.
- The exact fields, empty states, initial open/closed state, and detailed content of roles beyond customer and owner remain open. This approval defines the information architecture and accordion behavior only; it does not authorize implementation or changes to code, data, backend, or APIs.


## 11. Default state of role-specific person-profile sections — owner-approved (2026-12-16)

- Each role-specific accordion (for example, **اطلاعات مشتری** and **اطلاعات مالک**) is **collapsed by default** when the person profile is first opened.
- The user can expand or collapse each applicable role section independently.
- This default applies specifically to the role-specific information sections. It does not decide the initial state of the other profile sections (appointments/actions, communication/follow-ups, notes, or activity history).
- Keep one canonical person profile and show only sections for roles the person actually has.


## WhatsApp and Telegram contact verification — owner-approved (2026-12-16)

- A phone number by itself never proves that a WhatsApp or Telegram account belongs to the person in the HOSSEINI person record.
- The app may open or hand off to the relevant messenger so the owner can inspect the destination/contact. Opening the messenger, attempting to start a conversation, or finding an account does **not** by itself mark the contact as verified.
- The owner may manually mark a specific WhatsApp or Telegram contact as verified only after personally satisfying themselves that the account belongs to the correct person. This is an owner confirmation, not an automated platform verification claim.
- Automatic verification is permitted only if a reliable, technically supported, and permitted verification method is actually available. Do not simulate verification or infer it from a phone-number match, app launch, profile lookup, or message handoff.
- Keep the contact's verification state explicit. At minimum distinguish **تأییدنشده** (not verified), **تأییدشده توسط مالک** (manually confirmed by owner), and **نامشخص / قابل احراز نیست** (cannot currently be established). Do not present an unknown/unavailable state as verified.
- Verification belongs to the exact messenger contact detail and person association that the owner checked. It is not a blanket verification of every number or account associated with that person.
- If a phone number changes, the previous WhatsApp/Telegram verification must not transfer to the new number. The new contact detail remains unverified until separately checked and confirmed.
- Keep the person's ordinary phone-number history separate from messenger contact/verification metadata; do not overwrite or rewrite phone history when messenger details are added or verified.

### Still open
- Exact data model for messenger contact identifiers (phone number, username, profile link, or supported combination).
- Exact screen placement, confirmation affordance, audit/history details, and wording for owner confirmation.
- Detailed fallback when WhatsApp/Telegram is not installed, the destination cannot be opened, or the messenger does not expose a reliable way to inspect the intended account. In all such cases, do not claim verification; retain an unverified/unknown state.
- Whether an unverified contact can still be opened as an explicitly unverified attempt, and the precise warning/confirmation shown before doing so.

This decision defines the verification principle and owner authority only. It does not authorize implementation, integration with messenger APIs, or any code/backend/database changes.


## Follow-ups — incoming opportunities and customer requests (owner-approved, 2026-12-16)

### Follow-ups workspace structure
- Add a distinct **ورودی‌های جدید** (New incoming items) section at the top of the Follow-ups screen, separate from the ordinary open-task queues (today, overdue, and upcoming) and completed/history items.
- The purpose of this section is to surface new actionable events that arrive from system matching or customer activity, so they are not buried among manually created tasks.

### System-generated property/customer match suggestions
- When the matching system identifies a property file as meeting a customer's recorded requirements, create a reviewable incoming item in **ورودی‌های جدید**.
- Show enough context to assess the suggestion, including the customer, property/file, and the supported match explanation. Do not invent a match score, rank, or certainty; incomplete/unknown data must remain explicit and the existing matching safeguards continue to apply.
- The item proposes an owner action: review the match and decide whether to share/recommend the file to the customer.
- Never automatically send a property link or recommendation solely because a match was found. The owner must explicitly choose to share it, dismiss/reject it, or defer it.
- A match suggestion is an actionable opportunity, not proof that the customer is interested and not a completed communication.

### Customer requests received through shared property links
- When a customer explicitly submits a viewing request through a shared customer link, create a new incoming item in **ورودی‌های جدید** and raise an important notification for the owner.
- Preserve the source link, customer, property, submission time, and any requested/preferred visit time or message actually supplied by the customer. Do not fabricate missing details.
- Treat the request as **در انتظار هماهنگی** (awaiting coordination), not as a confirmed visit. The owner must review and coordinate/confirm the appointment; if no time was supplied, show that it was not specified.
- The notification informs the owner; the actionable request also remains in Follow-ups until it is resolved or converted into the appropriate scheduled visit/follow-up. Notification delivery alone must not close or complete the item.

### Shared lifecycle principles
- New incoming items can be reviewed and then explicitly converted into an ordinary follow-up/task, scheduled visit, shared property action, deferred item, or dismissed/rejected item as appropriate.
- Keep customer stage, follow-up urgency, property status, match result, and visit-confirmation state as distinct concepts; never collapse them into one status.
- Exact status vocabulary and transitions, notification controls/deduplication, match explanation content, and handling of repeated customer requests remain open for later specification.
- This is a UX/workflow approval only. It does not authorize implementation, automatic customer messaging, matching-algorithm changes, notification-service integration, API/database changes, or deployment.


### Owner-approved clarification — device push notification for customer viewing requests (2026-12-16)
- When a customer opens a property through their shared customer link and explicitly submits **درخواست بازدید**, the owner must receive a real **device-level push notification** on their registered/authorized phone (Android and iOS), not merely an in-app notification or an item visible only after opening HOSSEINI.
- The push notification must be delivered even when the HOSSEINI app is in the background or not currently open, subject to OS notification permission, device connectivity, and platform delivery behavior. Do not promise delivery when the owner has disabled notifications or the device is offline.
- Tapping the notification should open HOSSEINI and navigate to the exact viewing-request record in Follow-ups / **ورودی‌های جدید**, with the request still in **در انتظار هماهنگی** until the owner coordinates and confirms it.
- The server must persist the customer request and initiate push delivery; the push is an alert, not the source of truth. The request remains available in Follow-ups if a push is delayed, missed, or dismissed.
- This approval establishes the required user experience and delivery target only. It does not select a push provider or authorize implementation, credentials, API/backend/database changes, or deployment. OS permission UX, notification content/privacy on lock screen, delivery retries/deduplication, multiple-device behavior, and provider choice remain open.


## Follow-ups — distinct terminal outcomes (owner-approved, 2026-12-16)

- The owner approved keeping **انجام‌شده** (completed) and **ردشده / لغوشده** (rejected/cancelled) as two distinct terminal outcomes for a follow-up item.
- **انجام‌شده** means the intended action/work was carried out. **ردشده / لغوشده** means the item will not proceed and is being closed without being completed.
- Do not collapse these outcomes into one generic closed/done state; preserve their different meanings in history and reporting.
- This approval establishes only the distinction between the two terminal outcomes. It does **not** approve the previously proposed full status list (new, awaiting review, in progress, waiting for response, deferred, etc.), exact labels, allowed transitions, reopening rules, or status behavior for incoming requests and visits. Those remain open for further design.
- This is a UX/workflow decision only. It does not authorize implementation, code, database/API changes, migrations, or deployment.


## Follow-ups — ordinary lifecycle, repeatable response cycle, and mandatory deferral reminder (owner-approved, 2026-12-16)

### Incoming-item review state
- **در انتظار بررسی** is reserved for items in the **ورودی‌های جدید** incoming-items section. It is not a status for ordinary follow-ups.
- After an incoming item is reviewed, the owner explicitly converts it to the appropriate ordinary follow-up/task, scheduled visit, sharing action, deferred item, or rejected/cancelled outcome. The incoming-review state must not be used as a general waiting state for ordinary work.

### Ordinary follow-up response cycle
- An ordinary follow-up may move repeatedly between **در حال پیگیری** and **منتظر پاسخ** as the interaction develops.
- Example: the owner contacts the customer (**در حال پیگیری**), then waits for the customer's response (**منتظر پاسخ**); after the response arrives and another action is needed, the item returns to **در حال پیگیری**. The cycle may repeat.
- Each status transition must be recorded as a separate history/activity event. Do not overwrite or erase earlier transitions.

### Deferring an ordinary follow-up
- Moving a follow-up to **به تعویق افتاده** requires both a reminder date and a reminder time. Saving a deferred state without both values is not allowed.
- When the reminder time arrives, the item becomes due/eligible for the due follow-up queue and an appropriate reminder may be surfaced under the app's notification rules.
- Reaching the reminder time must **not** automatically change the follow-up's status to **در حال پیگیری**. The owner remains responsible for taking or recording the next action.
- Exact reminder notification channels, delivery/deduplication, snooze behavior, time-zone edge cases, and calendar presentation remain open for later specification.

### Scope and status
- These approvals specify the incoming-review boundary, repeatable ordinary status cycle, and required date/time for deferral. They do not approve a complete exhaustive status model or every transition.
- This is UX/workflow approval only. It does not authorize implementation, scheduling services, push/local notification integration, API/database changes, migrations, tests, builds, or deployment.

## Follow-ups — simple dated task reminders and calendar (owner-approved, 2026-12-16)

- Provide a simple calendar/task-reminder experience inside **Follow-ups**, using Google Tasks as a reference for simplicity rather than copying its full feature set.
- The owner can create a reminder by entering a task title and selecting a future date. The reminder does not need to be linked to a customer, owner, property, or any other record.
- The purpose is to remember a future action (for example, making a call or doing a task) and receive a notification when it is due.
- On its due date, the reminder must also appear in the Home screen's **برنامه روزانه** area.
- Keep this distinct from a confirmed appointment/visit: a reminder to call someone is a planned task, not a scheduled meeting or visit.
- Keep the interaction lightweight; no mandatory CRM relationship or elaborate workflow is required for a simple reminder.
- Exact time-of-day support, notification channel/delivery, repeat behavior, overdue handling, completion/rescheduling controls, and calendar visual presentation remain open unless separately approved.
- This is a UX/workflow decision only. It does not authorize implementation, local/push notification integration, scheduling services, API/database changes, migrations, builds, or deployment.

## Follow-ups — distinct reminder timing and completion behavior (owner-approved, 2026-12-16)

### Standalone scheduled tasks
- For a simple task/reminder (Google Tasks-like in simplicity), the owner can set both the calendar date and the exact time at which the task is planned.
- The owner receives a reminder notification at that scheduled date/time.
- The task can remain standalone; linking it to a customer, owner, property, or other CRM record is not required.
- A scheduled task is not automatically a confirmed appointment, meeting, or property visit.

### Ordinary customer follow-ups and office actions
- Ordinary customer follow-ups and similar ongoing office actions surface a reminder at the **start of the day** on which they are due, rather than waiting for a manually assigned exact task time.
- The item remains visible in the open follow-up/work list until the owner explicitly marks it **انجام‌شده**.
- When the owner marks it **انجام‌شده**, remove it from the open list and move it to the separate **کارهای انجام‌شده** list/history.
- Merely displaying or delivering the reminder does not complete the item; completion requires the owner's explicit action.
- Preserve the existing distinction between **انجام‌شده** and **ردشده / لغوشده**; do not treat rejection/cancellation as completion.

### Still open
- **Recurrence:** recurring/repeating reminders are outside the initial approved scope. Each standalone scheduled task and ordinary follow-up is a one-time item; revisit recurrence only if real use demonstrates a need.
- **Notification implementation details remain open:** exact delivery channel(s) (for example, local/device push versus in-app), delivery guarantees, deduplication, quiet hours, and OS permission behavior. The user-facing timing is fixed: standalone tasks notify at their selected date/time; ordinary customer follow-ups notify at the start of their due day.
- **Overdue behavior:** an ordinary follow-up that is not explicitly completed remains in the open list after its due day and is treated/displayed as overdue until completed or otherwise explicitly resolved. Showing/delivering a reminder never completes it. Do not invent repeated daily notifications; reminder frequency beyond the initial due-time alert is not approved.
- Detailed calendar/list visual presentation remains open for later refinement.
- This is a UX/workflow decision only. It does not authorize implementation, scheduling services, local/push notification integration, API/database changes, migrations, tests, builds, or deployment.


## External real-estate CRM and UX benchmark review — reference only (2026-12-16)

This review was requested as research to inform future owner decisions. It is **not an owner-approved design change**, implementation instruction, or authorization to copy a product or codebase.

### Shortlist and evidence
- **EstBook (mobile UX portfolio case study):** https://contra.com/p/Y3UYmXcP-est-book-real-estate-crm-mobile-app-for-i-os-and-android — the designer describes a launched iOS/Android real-estate CRM connecting properties, clients, and tasks; the case study reports 150+ screens/states, list and Kanban pipelines, and a task calendar. Strongest visual/interaction reference for a mobile-first agent workflow. The portfolio claims were reviewed; independent usability testing or production metrics were not verified.
- **Full Broker (product-design case study):** https://www.numaux.com/en/projects/full-broker — useful information architecture for properties, clients, calendar, and sales follow-up; the case study emphasizes readable operational lists, clear statuses, next steps, and responsive mobile views. Treat as a design case study, not verified evidence of a deployed production CRM.
- **Realty CRM (GitHub):** https://github.com/nurpeisovnurbolofficial/realty-crm — useful task buckets (overdue/today/upcoming/done), deal history, task/note/activity relationship, validation, and a live demo. README reports tests and CI, but repository currently shows 0 stars and 0 forks; community adoption is not established. Treat as a learning/reference implementation, not a proven product benchmark.
- **Melk-o-Memar CRM (GitHub, Persian RTL):** https://github.com/Erfaani/real-estate-crm — closest language/domain reference found: Persian/RTL, property files, attached customers, contact reports, quick/advanced search. Repository currently shows 0 stars, 0 forks, and 3 commits; its feature description is useful, but quality, security, and usability are not independently validated. Do not treat it as a production-quality baseline.
- **InsulaCRM (GitHub):** https://github.com/InsulaCRM/InsulaCRM — broader open-source CRM with activity timeline, calendar, global search, Kanban, quick contact actions, and lead/property/deal modules. It is oriented substantially toward wholesaling and exposes 14 lead statuses plus extensive automation. Useful isolated patterns only; its breadth/status complexity is not a suitable default for HOSSEINI v1.
- **Follow Up Boss (commercial product benchmark):** https://www.followupboss.com/ — a mature lead-response/call-centric reference. A third-party 2026 comparison highlights mobile access, calling, lead-source integration and broad integrations, while noting onboarding complexity. This is a product-function benchmark, not an open-source design/code reference.
- **Dribbble real-estate CRM search:** https://dribbble.com/tags/real-estate-crm — useful for visual exploration only. Screenshots do not establish workflow quality, accessibility, or real product behavior.

### Preliminary synthesis (not approved requirements)
1. Keep the primary daily workflow mobile-first and centered on three connected objects: person, property, and next action.
2. In work queues, make due state and next action immediately scannable; keep overdue/today/upcoming/completed distinctions simple and consistent with existing owner-approved rules.
3. Keep a chronological activity/history trail for meaningful contact and status changes; do not overwrite prior events.
4. Provide fast contextual actions (call/message/open linked property) without turning every task into a mandatory CRM form.
5. Prefer a compact list with clear status and next-step information over a crowded dashboard or a large number of Kanban columns.
6. Use Persian RTL examples as a domain-language reference, but do not inherit unverified implementation or security decisions from a small repository.
7. Do not copy the 14-status pipeline, wholesale-specific scoring, drip campaigns, team routing, or analytics breadth into the first version without a demonstrated owner need.

### Implications for the remaining Follow-ups design
- The existing owner-approved separation between incoming items, ordinary open work, and completed history remains intact.
- A priority/urgency model should be small and should not duplicate status or due-date semantics.
- Calendar should support quick access to due work, not become a second complex task-management system.
- These are research observations only. Priority labels, calendar presentation, notification behavior, and remaining status transitions are still OPEN until explicitly approved by the owner.

### Scope and limitations
This was desk research based on public portfolio pages, repository READMEs, and a third-party product comparison. No source code was cloned, executed, audited, or imported. No product was usability-tested directly. Claims made by project authors/review sites are attributed as such, not independently certified. No app code, data, backend, API, database, migration, tests, build, merge, or deployment was changed or run.


## Connected workflow review — person profile, property file, and Follow-ups (proposal only, 2026-12-16)

This review treats the three screens as one operational journey. It is a design recommendation informed by the public references listed above, not an owner-approved UX decision and not implementation authorization.

### Recommended responsibility boundaries
- **Person profile = relationship hub.** Keep one canonical person identity and role-based details. For a customer, this is where the recorded needs/preferences, communication context, and person-level history are understood. The already approved profile section order and role-specific accordion behavior remain unchanged.
- **Property file = asset/opportunity hub.** Keep the physical property, its independent offers, ownership, availability/status, property-specific history, and property-related customer interest in the property context. Do not copy the full customer profile into the property file.
- **Follow-ups = action hub.** Keep incoming items, ordinary open work, reminders, visits requiring coordination, and completed/rejected history here. A work item may reference a person, a property, an offer, or more than one where relevant; it must remain understandable and actionable from this screen.

### Cross-screen continuity rules to consider
1. A linked person or property should open its canonical record, not a duplicate mini-record.
2. A follow-up should show enough context to identify who/what it concerns, why action is needed, and when it is due; opening it should provide direct access to the relevant person/property/offer.
3. Person-level communication events belong to the person history. Property/offer negotiations and property-specific events belong to the relevant property/offer context. A single real-world event may be referenced from more than one relevant timeline, but must not be independently re-entered or counted as multiple events.
4. Keep one authoritative follow-up/task record. Home daily-plan surfaces and notifications are views/alerts of that record, not separate tasks and never evidence of completion.
5. Keep customer requirements, property facts, offer terms, match outcome, follow-up urgency, and visit-confirmation state separate. Do not let a change in one silently rewrite another.
6. Match suggestions remain reviewable incoming items with visible evidence and unknown/incomplete fields; no auto-send. A customer viewing request remains **در انتظار هماهنگی** until the owner actually coordinates and confirms it.
7. Preserve the existing separation between the shared canonical person identity and property/transaction-specific context. A customer interested in several properties should not receive duplicate person records; each property relationship can have its own negotiation/visit context.

### Example end-to-end journey
A customer is added or opened in the canonical person profile → the owner reviews the customer's recorded requirements → a suitable property is surfaced as a reviewable match suggestion in Follow-ups, with the supporting facts and unknowns → the owner opens the property file to inspect its current status and offer → the owner creates or updates the relevant follow-up to send the file or coordinate a visit → the resulting communication/visit activity is preserved in the appropriate person and property contexts, while the actionable work remains one item in Follow-ups until explicitly resolved.

### Proposed information cues (not final UI)
- In the person profile, consider a concise "آخرین تعامل" and "اقدام بعدی" summary only if the underlying linked records support it. Avoid duplicating the full Follow-ups list in the profile.
- In the property file, consider a compact "مشتریان مرتبط / درخواست‌های فعال" entry point, with clear distinction between an enquiry, a match suggestion, a requested viewing, and a confirmed visit.
- In Follow-ups, show relationship context (person + property/offer where applicable), due/overdue state, current status, and a clear next action. Do not add a large Kanban pipeline or many priority/status dimensions.
- Search and navigation should preserve the user's current list/filter context when returning from a linked record, where technically practical.

### Questions still open — no assumptions made
- Which exact person/property events count as meaningful activity for sorting and timeline display.
- Whether "آخرین تعامل" and "اقدام بعدی" appear as compact summaries, and their precise placement/content.
- How to display multiple related customers/offers/visits on a property without making the page dense.
- Exact Follow-ups row/card anatomy, calendar presentation, priority/urgency model, and repeated viewing-request handling.
- Whether a single activity can be surfaced in multiple timelines through references and how the audit trail is presented.
- The complete relationship matrix for standalone tasks, customer follow-ups, visits, offers, and incoming match suggestions.

### Scope guardrail
No owner-approved design was changed by this review. No code, data model, API, backend, database, migration, test, build, merge, or deployment work was performed or authorized.


## Three-screen connected workflow — detailed scenario proposal (proposal only, 2026-12-16)

This section expands the earlier connected-screen review into a concrete, testable example. All names, requirements, properties, prices, and dates below are fictional placeholders; they are not real customer/property data and do not establish product defaults. This is a design proposal, not owner approval or implementation authorization.

### Scenario data used to test the flow

**Customer (fictional):** مریم رضایی — one canonical person record, role: مشتری.

**Recorded customer requirements (example only):**
- Transaction: خرید.
- Property category: اداری.
- Location: ونک یا جردن.
- Area: ۱۱۰ تا ۱۳۰ متر.
- Budget ceiling: ۷۵ میلیارد تومان.
- Minimum rooms: ۲.
- Parking: required.
- These criteria are assumed explicitly recorded by the owner/customer; no value is inferred from browsing, link opens, or old behavior.

**Property A (fictional):** دفتر اداری ۱۲۰ متری در ونک؛ دو اتاق؛ پارکینگ دارد؛ پیشنهاد فروش ۷۲ میلیارد تومان؛ فایل و پیشنهاد فعال؛ همه فیلدهای الزامی فوق معلوم و منطبق‌اند. Result: eligible for a reviewable full match.

**Property B (fictional):** دفتر اداری ۱۲۵ متری در جردن؛ دو اتاق؛ پارکینگ دارد؛ پیشنهاد فروش ۷۶ میلیارد تومان؛ فایل و پیشنهاد فعال. Result: not eligible because the known asking price exceeds the recorded budget. Do not soften this failure with a percentage, average score, or inferred negotiation margin.

### Screen 1 — canonical person profile

Preserve the approved compact identity header, communication shortcuts, one-page scroll, approved section order, and independently collapsed role accordions.

1. **Header:** نام و هویت مریم، برچسب «مشتری»، راه‌های تماس معتبر، ویرایش. No duplicate mini-profile.
2. **Appointments and near-term actions:** show the next real open action/appointment only when one exists. If the owner has decided to send Property A, show a compact linked action such as «ارسال فایل دفتر ونک» with due cue and current task state. Tapping the action opens the one authoritative item in Follow-ups.
3. **Role-specific information → اطلاعات مشتری (collapsed on first open):** when expanded, show the recorded requirements in a concise structured block; show their source/validity where available and distinguish unknown fields. Below that, show linked property relationships grouped by meaningful state, for example «ارسال‌شده»، «علاقه‌مندی ثبت‌شده»، «درخواست بازدید»، «بازدید هماهنگ‌شده». Only show a state when its actual event exists. A sent link is not proof of interest.
4. **Communication and follow-up history:** show person-level calls/messages/communications and a concise last-interaction cue only when supported by a real event. Property-specific negotiation details stay in the property/offer context; a referenced event may link there without being counted twice.
5. **Internal notes:** retain owner notes, separate from customer-stated requirements.
6. **Activity/history:** preserve auditable changes to identity, roles, phone history, requirement edits, and other relevant profile events.

**Do not:** duplicate the customer profile under each property; show a full task queue here; turn customer requirements into a customer-stage pipeline; assume a property link was read or liked; expand role accordions by default.

### Screen 2 — canonical property file

Preserve the already approved property hero, core property information, ownership context, expandable sections, and independent offer records.

1. **Hero and identity:** property photo/cover, title, neighborhood, key area/price information as already approved. Clearly identify the physical property, not an offer as if it were a second property.
2. **Property facts and validity:** show category, location, area, rooms, parking, and validity/source indicators. Unknown remains unknown; owner-reported is not silently promoted to verified.
3. **Offers:** separate cards/rows for each active or historical sale/rent offer. Each offer has its own transaction type, price/terms, status, and history. The example uses one sale offer; adding a rent offer later must not create another physical property record.
4. **Owners and contacts:** link to canonical person profiles. Ownership shares and representative authority remain explicit; do not infer them.
5. **Related customers and requests:** provide a compact entry point with distinct factual groupings: match suggestions awaiting owner review; customers to whom this property was actually shared; explicitly recorded interest; viewing requests awaiting coordination; confirmed visits. Show customer name plus the relevant state/date and open the canonical person or exact Follow-ups item. Do not make a single undifferentiated «مشتریان مرتبط» count imply all these states are equivalent.
6. **Property/offer history:** retain negotiations, offer changes, status changes, visits and property-specific events in their proper context. Link to person-level communication where relevant without creating duplicate events.

For the example, Property A may show مریم under «پیشنهاد تطبیق در انتظار بررسی» until the owner reviews it; after an explicit share action it may move to «فایل ارسال‌شده». Property B must not appear as a successful match: its budget failure may be explained in the review context if useful, but must not be presented as eligible.

### Screen 3 — Follow-ups as the action and incoming-work hub

Keep the already approved top-level separation:
- **ورودی‌های جدید** at the top.
- Ordinary open work, including due today, overdue, and upcoming.
- Separate completed history and rejected/cancelled outcomes.
- Calendar remains inside Follow-ups.

**Incoming match suggestion card (Property A):**
- Primary text: «بررسی تطبیق ملک با نیاز مریم رضایی».
- Linked customer and linked property/offer are both visible and open their canonical records.
- Evidence is explicit: اداری؛ ونک؛ ۱۲۰ متر داخل بازه؛ خرید؛ ۷۲ میلیارد زیر سقف ۷۵ میلیارد؛ دو اتاق؛ پارکینگ دارد.
- State the basis and freshness of the underlying property facts when available; expose unknowns rather than filling gaps.
- Owner actions: inspect property/offer; share only after explicit owner action; defer; dismiss. No automatic sending.
- Property B is excluded from positive match results because ۷۶ میلیارد exceeds the ۷۵ میلیارد ceiling. No fuzzy score or assumed discount.

**After owner chooses to share Property A:**
- Create/retain one authoritative, linked follow-up only if an actual next action is needed (for example, «پیگیری نظر مریم درباره فایل ونک»). Link the customer, property, and exact offer.
- Show due date/time according to the already approved reminder rule for the relevant task type. A customer follow-up surfaces at the start of its due day; a standalone scheduled reminder alerts at its exact selected date/time.
- The item remains open until explicit completion or rejection/cancellation. Opening the customer/property, sending a notification, or opening the link never completes it.
- A real communication event is logged in the person context; property/offer-specific negotiation is logged in the property/offer context. Use references between views rather than duplicate event records.

**If the customer submits a viewing request through the shared link:**
- Create a distinct incoming viewing-request item with the submitted details and timestamp.
- Initial state is «در انتظار هماهنگی», never a confirmed appointment.
- The required device push is an alert only; tapping it opens this exact item. The item remains open until the owner coordinates and confirms, converts, defers, or dismisses it under the approved workflow.
- Do not merge this request with an ordinary «پیگیری نظر مشتری» task or with a confirmed visit.

### Cross-screen navigation and interaction rules

- Every customer/property/offer reference opens its canonical record; every task/request reference opens its authoritative Follow-ups item.
- Back navigation should restore the prior list's search, filters, and scroll position where practical.
- Use one shared visual language, concise rows/cards, and clear RTL hierarchy. Avoid desktop-density tables, Kanban as the default, excessive stage badges, duplicate summaries, and decorative KPIs.
- Summary cues are derived from linked authoritative records; never create a second task or activity merely to populate a summary.
- The customer, physical property, offer, task/follow-up, viewing request, and activity event remain distinct concepts. This section specifies screen behavior only; it does not prescribe a database schema.

### Review checklist for the owner

The example should be considered coherent only if a reviewer can answer without ambiguity:
1. Where do I see what the customer needs?
2. Why does Property A qualify, and why does Property B fail?
3. Where do I inspect the exact offer I might share?
4. Where do I see whether a property was merely suggested, actually shared, explicitly liked, or requested for viewing?
5. Where is the one authoritative next action, and what keeps it open?
6. Which timeline owns a communication event versus a property negotiation?
7. Can I move between the customer, property, offer, and task without losing my list context?

### Still open — no implicit approval

Exact component placement, row/card dimensions, visual states, labels for every relationship type, multi-offer/multi-customer density handling, timeline event taxonomy, and edge cases such as repeated viewing requests remain open. The proposal does not supersede any existing owner-approved screen order, accordion default, property hero, navigation, reminder timing, or incoming-request state.


## Owner decision — connected three-screen responsibility model (APPROVED, 2026-12-16)

The owner reviewed the detailed fictional customer/two-property scenario and explicitly accepted the overall three-screen architecture. The following responsibility boundaries and continuity principles are now **APPROVED**:

- **Person profile = relationship hub:** one canonical person record; identity, role-specific customer needs, communication context, and person-level history belong here.
- **Property file = asset/offer hub:** one canonical physical property; ownership, property facts/status, and its independent sale/rent offers belong here.
- **Follow-ups = action/incoming-work hub:** one authoritative record for each actionable follow-up or incoming request; due/open/completed/rejected/cancelled work is managed here.
- Linked customer/property/offer references open canonical records; task/request references open the authoritative Follow-ups item.
- Person communication events and property/offer-specific negotiation events retain their appropriate history context. Cross-screen references must not create duplicate events or duplicate tasks.
- Customer requirements, property facts, offer terms, match eligibility, task urgency, and visit-confirmation state remain distinct.
- Matching must continue to enforce all recorded mandatory criteria. A known mandatory mismatch excludes a property from eligible matches; evidence and unknowns must be explainable. No opaque score may override a failed mandatory criterion.
- A suggested match requires owner review before sharing. A sent file is not proof of interest. A viewing request begins «در انتظار هماهنگی» and is not a confirmed visit.

**Approval boundary:** This approval is for the responsibility model and cross-screen behavior above, including the illustrative pass/fail logic in the fictional scenario. It does **not** approve exact card placement/anatomy, dimensions, typography, all relationship labels, timeline taxonomy, multi-record density behavior, repeated viewing-request edge cases, or implementation. Those remain OPEN and require separate review. Existing approved screen order, accordion defaults, property hero, navigation, and reminder rules are unchanged.


## سه صفحه متصل — پیشنهاد جزئیات بصری و تعاملی (پیشنهاد باز برای بررسی مالک، 2026-12-16)

**وضعیت:** PROPOSAL / OPEN — این بخش پیشنهاد طراحی است؛ با معماری کلی تأییدشده تعارض ندارد، اما هیچ‌یک از جزئیات این بخش هنوز تأیید مالک یا مجوز پیاده‌سازی نیست.

### زبان بصری مشترک پیشنهادی
- پایه‌ی لوکس و مینیمال با پس‌زمینه‌ی سفیدِ یخی/آبی بسیار روشن؛ سطوح شیشه‌ای با کدری متوسط، عمق ظریف، بازتاب محدود و مرزهای کم‌رنگ؛ بدون glow شدید، سایه‌ی سنگین یا شفافیت مخرب خوانایی.
- پالت مرجع موجود مالک (#78C6FF، #9DD7FF، #BCE7FF، #D6F0FF، #EAF7FF، #F5FBFF) حفظ شود. رنگ‌های معنایی وضعیت‌ها جداگانه و با کنتراست کافی تعریف شوند؛ این پیشنهاد توکن نهایی یا تأیید رنگ‌های جدید نیست.
- تایپوگرافی فارسی خوانا با سلسله‌مراتب محدود: عنوان صفحه، عنوان بخش، متن اصلی، متادیتا. اعداد قیمت/متراژ با tabular figures؛ قیمت‌ها با واحد تومان و بدون تبدیل پنهان.
- شبکه‌ی فاصله‌گذاری پیشنهادی 8pt؛ کارت‌ها با شعاع گوشه‌ی یکپارچه و لمس‌پذیر؛ آیکون‌های خطی ظریف. نوار پایین Liquid Glass Dock و دسترسی مستقل دستیار هوشمند حفظ شوند.
- هیچ رنگ یا سطح dark mode در این پیشنهاد تعریف نمی‌شود؛ تا دریافت پالت مالک، dark mode OPEN می‌ماند.

### صفحه ۱ — پروفایل شخص / مرکز رابطه
- هدر فشرده شامل عکس/آواتار، نام، نقش‌های واقعی، شماره‌ی اصلی و منوی اقدامات؛ چهار میان‌بر تماس/پیام‌رسان فقط در صورت وجود اطلاعات مرتبط نمایش داده شوند.
- ترتیب مورد تأیید قبلی بدون تغییر حفظ شود: قرارها و اقدام‌های نزدیک؛ اطلاعات نقش‌ها؛ تاریخچه ارتباط و پیگیری؛ یادداشت داخلی؛ سوابق فعالیت.
- اقدام نزدیک فقط وقتی task/appointment واقعی وجود دارد نمایش داده شود و مستقیماً همان رکورد authoritative در Follow-ups را باز کند؛ هیچ task list دوم یا خلاصه‌ی ساختگی ساخته نشود.
- هر نقش واقعی یک آکاردئون مستقل دارد و همه در اولین ورود بسته‌اند. در نقش مشتری، نیازها با منبع/اعتبار و مقادیر نامعلوم نمایش داده شوند. نقش‌های غیرواقعی یا خالی نمایش داده نشوند.
- تاریخچه‌ی شخص فقط رویدادهای ارتباطی شخص‌محور را نشان دهد؛ جزئیات مذاکره‌ی ملک/offer در پرونده‌ی همان ملک باقی بماند و فقط ارجاع به آن داده شود.
- وضعیت خالی: متن کوتاه و خنثی همراه با اقدام مرتبط، بدون کارت تزئینی. شماره‌ی تغییرکرده و تأیید پیام‌رسان‌ها نباید وضعیت تأیید قبلی را به ارث ببرند.

### صفحه ۲ — پرونده ملک / مرکز دارایی و پیشنهاد
- هدر تصویری مصوب حفظ شود: تصویر اصلی با گرادیان تیره‌ی ملایم، عنوان، موقعیت، وضعیت ملک و قیمت/پیشنهاد منتخب؛ کنترل عکس و وضعیت در دسترس ولی کم‌مزاحمت.
- زیر هدر، مشخصات کلیدی در ردیف/شبکه‌ی فشرده و قابل اسکن نمایش یابد؛ unknown، تأییدنشده و گزارش مالک از مقدار قطعی متمایز باشند.
- بخش‌های جزئیات به‌صورت آکاردئون در یک صفحه‌ی پیمایشی باقی بمانند؛ تب‌های متعدد پیشنهاد نمی‌شوند.
- هر پیشنهاد فروش/اجاره کارت مستقل با نوع معامله، مبلغ/شرایط، وضعیت، تاریخ و سابقه‌ی خودش دارد؛ هیچ‌کدام به‌عنوان ملک فیزیکی جدا نمایش داده نشود.
- ورودی «مشتریان مرتبط و درخواست‌ها» یک بخش جمع‌وجور باشد که با بازشدن، پنج گروه را جدا می‌کند: تطبیق در انتظار بررسی؛ واقعاً ارسال‌شده؛ علاقه‌مندی صریح؛ درخواست بازدید در انتظار هماهنگی؛ بازدید تأییدشده. شمارنده‌ی کلیِ مبهم این حالات را با هم ادغام نکند.
- هر ردیف حداقل نام شخص canonical، وضعیت رابطه، ملک/offer دقیق و زمان معتبر را نشان دهد؛ لمس نام به پروفایل canonical، لمس task/request به همان آیتم Follow-ups می‌رود.
- تطبیق نامعتبر نباید به‌صورت مثبت نمایش داده شود. اگر مورد ردشده در جزئیات قابل مشاهده شد، علت واقعی mismatch ذکر شود؛ امتیاز مبهم جایگزین قانون mandatory نشود.

### صفحه ۳ — پیگیری‌ها / مرکز اقدام و ورودی
- ساختار عمودی پیشنهادی: ورودی‌های جدید در بالا؛ کارهای باز (عقب‌افتاده، امروز، آینده)؛ کارهای انجام‌شده؛ ردشده/لغوشده. تقویم در همین مقصد می‌ماند.
- ورودی جدید کارت برجسته اما کنترل‌شده دارد: نوع ورودی، عنوان اقدام، شخص canonical، ملک و offer دقیق، زمان دریافت، شواهد/unknownها و اقدام بررسی. کارت‌ها نباید با کارت‌های کارهای عادی مخلوط شوند.
- کارت تطبیق، معیارهای الزامی و نتیجه‌ی هرکدام را به‌صورت خوانا نشان دهد؛ معیار نامعلوم را صریحاً نامعلوم نگه دارد. اقدام ارسال فقط پس از تأیید صریح مالک فعال شود.
- درخواست بازدید با وضعیت اولیه «در انتظار هماهنگی» و زمان/جزئیات ثبت‌شده نمایش یابد؛ اعلان push صرفاً مسیر ورود به همین رکورد است و وضعیت را تغییر نمی‌دهد.
- کار عادی عنوان، موعد، وضعیت، شخص/ملک/offer مرتبط و اقدام بعدی را نشان دهد. «انجام‌شده» از «ردشده/لغوشده» متمایز باشد. اعلان یا بازکردن لینک هرگز کار را کامل نکند.
- reminder مستقل با زمان دقیق انتخاب‌شده و follow-up معمول با اعلان ابتدای روز موعد، مطابق تصمیم‌های موجود، در UI نیز از هم قابل تشخیص باشند.

### تعاملات بین صفحات
- تمام لینک‌ها به رکورد canonical می‌روند؛ task/request فقط به همان آیتم authoritative در Follow-ups می‌رود. ایجاد preview یا کارت خلاصه نباید رکورد دوم یا event/task تکراری بسازد.
- بازگشت از جزئیات تا حد امکان جست‌وجو، فیلتر، تب/بخش انتخابی و موقعیت پیمایش قبلی را حفظ کند.
- هیچ‌یک از رویدادهای بازکردن فایل، ارسال فایل، اعلان، تماس ناموفق یا بازکردن پیام‌رسان به‌تنهایی اثبات علاقه، تماس موفق، بازدید تأییدشده یا تکمیل task نیست.
- چیدمان باید برای موبایل RTL طراحی شود؛ تراکم اطلاعات با progressive disclosure کنترل شود، نه با جدول دسکتاپ یا کانبان پیش‌فرض.

### مواردی که برای تصمیم مالک باز می‌مانند
- محل دقیق میان‌برهای ارتباطی و شکل منوی اقدامات پروفایل؛ متن و اجزای empty stateها؛ جزئیات ریز timeline و event taxonomy.
- ترتیب دقیق آکاردئون‌های پرونده ملک، نمایش چند offer و چگالی مشتریان/درخواست‌ها؛ رفتار گروه‌های پرتعداد و درخواست‌های بازدید تکراری.
- آناتومی نهایی کارت‌های ورودی/پیگیری، فیلترها و تقویم؛ توکن‌های دقیق رنگ معنایی، تایپوگرافی، اندازه‌ها و رفتار motion.
- تست دسترس‌پذیری، کنتراست و رفتار کیبورد/اسکرول باید پیش از تثبیت UI انجام شود.

### ثبت مرز تأیید
این پیشنهاد فقط برای بررسی بصری/تعامل مالک ثبت شده است. معماری سه صفحه‌ای قبلاً تأیید شده؛ هیچ جزئیات جدید این بخش Approved محسوب نمی‌شود. هیچ مجوزی برای کد، داده، API، backend، database، migration، test، build، merge، release یا deployment صادر نشده است.


## Owner confirmation — retain the previously approved property-detail visual model (2026-12-16)

The owner approved the overall proposed visual/interaction direction for the three connected screens, with an explicit constraint: the property detail screen must retain the already-agreed visually rich presentation and must not be simplified or visually redesigned as part of this pass.

The existing property-detail visual model remains authoritative:
- Large, high-quality property photo in a rounded hero at the top; title, location, price/offer context and status overlay the image on a restrained dark gradient.
- Bright, clearly separated information cards/sections below the hero; use expandable/collapsible sections rather than topic tabs and avoid a long undifferentiated text block.
- Preserve the approved property-specific photo gestures: horizontal swipe within the hero changes photos; tap opens the full gallery; horizontal swipe outside the hero navigates adjacent properties in the current list context; vertical movement remains normal scrolling. Full-screen viewer retains horizontal photo paging, downward dismissal and visible back control.
- Preserve the established luxury/minimal real-estate presentation reference and quality: high-quality photography, generous spacing, clean Persian typography, restrained dark surfaces and carefully controlled glass/blur. The reference is inspiration, not a screen-for-screen copy.
- Property identity/details remain distinct from sale/rent offer records. The new three-screen proposal may improve relationships and information hierarchy around this visual model but must not flatten, replace or weaken its hero/gallery presentation.

The owner approval applies to the overall three-screen direction and to preservation of this previously approved property visual model. It does not approve unreviewed exact dimensions, final typography/color tokens, new component states or any implementation. No coding, backend, database, API, migration, tests, build, merge, release or deployment is authorized.


## 2026-12-16 — Detailed profile and Follow-ups design refinement (PROPOSAL / OPEN)

**Scope:** Apply the previously researched real-estate CRM patterns to the Person Profile and Follow-ups screens. The approved property-detail visual model is protected; only its information links are refined below. This is a proposal for owner review, not approval or implementation authorization.

### Person Profile — proposed mobile layout and behavior

Preserve the already approved section order: appointments/actions; role-specific information; communication/follow-up history; internal notes; activity history.

1. **Identity header:** one compact header with avatar, full name, actual role chips, primary phone and an overflow menu for edit/other profile actions. Show only roles that are genuinely assigned. Do not duplicate identity blocks for multiple roles.
2. **Communication shortcuts:** compact Call, SMS, WhatsApp and Telegram actions. Show an action only when the corresponding contact detail exists. Keep WhatsApp/Telegram verification visibly separate from the ability to launch the app: states remain «تأییدنشده»، «تأییدشده توسط مالک»، or «نامشخص / قابل احراز نیست». A changed number/contact never inherits prior verification.
3. **Appointments and next actions:** show only real linked appointments or open Follow-ups, ordered by nearest due time. Each row shows a concise title, due cue, and relevant linked person/property/offer context. Tap opens the exact authoritative Follow-ups item. Do not reproduce a second editable task list in the profile. If there is no real upcoming item, omit the section rather than showing a decorative empty card.
4. **Role information:** each applicable role remains an independent accordion, all collapsed on first open. The collapsed header may show a short factual synopsis (for example, customer transaction intent and area) only when those values exist. The expanded Customer section groups requirements into a compact, scannable summary; each value retains its source/validity and unknown state. Internal owner notes must not be mixed into customer-stated requirements. Other role sections show only fields relevant to that role.
5. **Communication history:** use a chronological, compact timeline for person-level calls, messages and other direct interactions. Each row distinguishes direction and factual outcome (for example, تماس برقرار شد versus تماس بی‌پاسخ); an attempted action must not be presented as a successful conversation. Property/offer negotiation details stay in the relevant property/offer history; a factual cross-reference may open that context without duplicating the event.
6. **Internal notes:** visually separate private office notes from customer requirements and communication events. Keep note creation/editing explicit; do not make a note look like a confirmed customer statement.
7. **Profile activity:** a separate, quieter audit-style list for identity/role/contact/requirement changes and other profile edits. Do not repeat every communication event here unless it is a distinct audit event with a clear reason.

**Proposed interaction details:** retain scroll position when returning from a linked record; role accordions expand independently; tapping a communication shortcut performs only the relevant handoff/action and does not create a success event until its outcome is known; edit actions remain explicit. Empty states should be short, neutral and contextual, with one relevant action only where useful.

### Follow-ups — proposed mobile layout and behavior

Keep the approved conceptual separation and order: «ورودی‌های جدید» first; open work grouped as overdue/today/upcoming; completed work separate from rejected/cancelled history. Calendar remains inside this destination.

1. **Top bar:** title «پیگیری‌ها», a compact calendar/list-view control, search/filter entry and a clear «یادآور جدید» action. Avoid decorative KPI tiles and a large Kanban board.
2. **Incoming items:** show «ورودی‌های جدید» as a distinct section at the top, with a count only when nonzero. Each compact card identifies its type, action needed, canonical person, exact property/offer where relevant, and received time. Opening the card reveals evidence, unknowns, supplied customer message/time, and the available review actions. Do not mix incoming items into ordinary due work before owner review.
3. **Match-review card:** state the actual customer requirement and property/offer being evaluated. Show each mandatory criterion as matched, failed or unknown, with its supporting value/source where available. A known mandatory mismatch means the item is not eligible for sharing. Keep «ارسال فایل» unavailable until the owner has reviewed the evidence and explicitly chooses to share. Other explicit actions may include defer or dismiss; no automatic sending.
4. **Viewing-request card:** label the initial state «در انتظار هماهنگی». Show only the customer's supplied preference/message and submission time. Actions may open coordination or create a linked follow-up, but must not silently confirm a visit. A confirmed visit requires an explicit owner action and actual agreed details. Push notification opens this exact item; it does not change its state.
5. **Ordinary open work:** group into «عقب‌افتاده»، «امروز» and «آینده». Each row shows title, due cue, current follow-up state, and compact linked person/property/offer chips where applicable. Keep standalone reminders visually distinct from customer follow-ups; the former notify at the selected exact date/time, while ordinary customer follow-ups surface at the start of their due day. An overdue item remains open until explicit resolution.
6. **Task actions:** use a clear explicit «انجام شد» action for completion, separate from a secondary menu for «به تعویق افتاده»، «رد کردن» or «لغو کردن» as appropriate. Never treat opening, notification delivery or messenger handoff as completion. Preserve the repeatable «در حال پیگیری» / «منتظر پاسخ» cycle and its history.
7. **Completed and rejected/cancelled history:** keep separate destinations/sections or clearly separated expandable groups. Completed means the intended action occurred; rejected/cancelled means it will not proceed. Do not collapse both into one closed state.
8. **Calendar:** provide a lightweight month/date picker within Follow-ups, with restrained markers for dates containing tasks and a simple agenda list for the selected date. Selecting a date filters the same authoritative items; it does not create calendar-only copies. A task reminder is not visually represented as a confirmed meeting or property visit.
9. **Create reminder:** use a short bottom sheet with task title, date and exact time; optional links to a person/property are secondary and never required. Initial scope remains one-time reminders. Do not add recurrence or a mandatory CRM form.
10. **Filtering and search:** keep filters limited to useful dimensions such as incoming/open/completed/rejected, due window, and item type. Preserve the current filter, selected date and scroll position when opening and returning from a record.

### Property Detail — relationship-only addition

Do not change its hero, photography, gallery gestures, information cards, accordion structure or luxury visual character. Retain the compact «مشتریان مرتبط و درخواست‌ها» entry point and the five factual relationship states already proposed. Its rows link to canonical person profiles or exact Follow-ups items; no new summary card should compete with the property hero.

### Visual application of the researched patterns

- Use EstBook/Full Broker's mobile continuity between person, property and task as an information-architecture reference, not as a screen copy.
- Use Realty CRM's overdue/today/upcoming/done clarity for the Follow-ups list, while retaining HOSSEINI's separately approved rejected/cancelled outcome.
- Use Follow Up Boss's action-oriented next-step clarity without importing its lead pipeline or automation breadth.
- Use Melk-o-Memar's Persian/RTL context as a localization reference, not as evidence that its implementation quality is production-proven.
- Preserve the HOSSEINI light icy/glass direction, readable Persian hierarchy, restrained surfaces and touch-friendly spacing. The proposal does not finalize exact colors, dimensions, type scale or motion tokens.

### Open for owner review

Exact placement and size of header actions; exact role-summary synopsis; timeline event taxonomy and labels; whether completed/rejected history is a segmented view or expandable section; calendar month/agenda balance; card density for multiple linked people/properties/offers; repeated viewing-request grouping; empty/loading/error states; and all exact typography, spacing, semantic colors and motion remain OPEN.

**Approval boundary:** Existing architecture and previously approved role accordions, section order, reminder timing, incoming-item separation, completion/rejection distinction and visit-request starting state remain approved. Every new layout and interaction detail in this section remains PROPOSAL / OPEN. No code, data, backend, API, database, migration, test, build, merge, release or deployment is authorized.


## 2026-12-16 — Person Profile structure approved with owner-role visibility constraint

**Owner decision: APPROVED.** The owner explicitly approved the proposed Person Profile structure and its described behavior, subject to the following clarification:

- A person being a customer does not imply that the person is an owner. Customer status must never automatically assign or imply the Owner role.
- Show the «اطلاعات مالک» role section only when the person has at least one actual ownership relationship to a property that is registered in HOSSEINI REAL ESTATE.
- If no registered property ownership relationship exists, omit the Owner section entirely; do not show an empty, disabled, or placeholder Owner accordion.
- Do not infer ownership from a customer relationship, a phone number, a property inquiry, a representative/contact relationship, or an unverified claim. The visibility condition is the recorded property-owner relationship in the system.
- All other proposed Person Profile structure and behavior in the 2026-12-16 detailed refinement is approved: identity header and genuine role chips; conditional communication shortcuts; real linked upcoming actions only; independent role accordions collapsed by default; person-level communication history; distinct internal notes; separate profile activity/audit history; canonical links and no duplicate tasks/events.

**Approval boundary:** This approval covers the Person Profile structure and behavior described above, not exact visual tokens, dimensions, typography, final component states, or implementation. The Follow-ups detailed proposal remains open pending its own explicit review. No coding or implementation authorization is granted.


## 2026-12-16 — Follow-ups incoming-work separation approved

**Owner decision: APPROVED.** The owner explicitly approved keeping «ورودی‌های جدید» as a distinct section at the top of the Follow-ups screen, separate from ordinary day-to-day open work. New requests and items awaiting review/owner decision must not be mixed into overdue/today/upcoming work before they have been reviewed and explicitly triaged. This preserves the previously proposed ordering: incoming items first; then ordinary open work grouped as overdue, today and upcoming; completed and rejected/cancelled outcomes remain distinct; calendar stays within Follow-ups and does not create duplicate tasks.

This approval confirms the conceptual separation and hierarchy only. Exact card anatomy, header/action placement, dimensions, typography, semantic colors, calendar details, empty/loading/error states, and remaining interaction edge cases stay OPEN pending further owner review. No coding or implementation authorization is granted.


## 2026-12-16 — Follow-ups incoming-card progressive disclosure approved

**Owner decision: APPROVED.** The owner explicitly approved a compact, summary-only default presentation for each «ورودی‌های جدید» card. Opening a card reveals the full relevant details, evidence, unknown/missing information, and available owner decision actions. The collapsed card should expose only essential scan-friendly context; it must not become a dense miniature form.

For an expanded incoming item, show as applicable: canonical person profile; exact property/offer record; the customer's original request/message; customer-proposed visit time when supplied; received timestamp; known missing/unknown information; and relevant coordination/review history. Available actions depend on item type and must preserve the already approved domain rules (e.g. a viewing request starts as «در انتظار هماهنگی» and is not confirmed merely by opening or reviewing it).

**Approval boundary:** This approves the summary-collapsed / detail-expanded interaction pattern and the categories of detail to reveal. Exact card dimensions, typography, colors, iconography, animation, exact field ordering, and edge cases remain open. No coding or implementation authorization is granted.


## 2026-12-16 — Incoming-card actions restricted to expanded state

**Owner decision: APPROVED.** The owner explicitly approved that collapsed «ورودی‌های جدید» cards show only their compact summary and status. No decision buttons or direct action controls appear on the collapsed card. All review, decision and action controls are available only after the owner opens the card and sees its details/evidence.

This reduces accidental or premature actions on unreviewed incoming work. It does not change item-specific authorization, evidence requirements, or the underlying state transitions.

**Approval boundary:** This approves the placement/visibility rule for actions. Exact control labels, layout, ordering, confirmation dialogs and item-specific edge cases remain open. No coding or implementation authorization is granted.


## 2026-12-16 — Expanded incoming-item detail hierarchy approved

**Owner decision: APPROVED.** The owner explicitly approved the following order inside an expanded «ورودی‌های جدید» card:
1. **Original request:** What the customer actually sent or asked for.
2. **Information and evidence:** What is known, what is unknown/missing, and what needs verification.
3. **Owner actions:** The decisions/actions currently available for this item.

The sequence is intentional: the owner first understands the incoming request, then inspects its evidence and gaps, and only then sees the available actions. Do not present an action before its supporting context in the expanded detail hierarchy.

**Approval boundary:** This approves the three-part content hierarchy and order, not exact typography, dimensions, visual treatment, action labels, confirmation behavior, or every item-specific field. Those remain open. No coding or implementation authorization is granted.


## 2026-12-16 — Collapsed incoming-card summary fields approved

**Owner decision: APPROVED.** The owner explicitly approved the five-field content set for a collapsed «ورودی‌های جدید» card:
1. Incoming item type.
2. Review/status state.
3. Person name and role (only when known/available; do not infer a role).
4. One-line request summary.
5. Received date/time.

The collapsed card remains compact and contains no decision buttons or direct action controls. Details/evidence and all owner actions remain available only after opening the card, in the previously approved order: original request; information/evidence and unknowns; owner actions.

**Approval boundary:** This approves the five content fields and compact summary intent, not exact typography, dimensions, icons, semantic colors, date formatting, truncation behavior, or every empty/unknown-data edge case. Do not invent missing values; omit or clearly mark unavailable fields without implying facts. No coding or implementation authorization is granted.

### 2026-12-16 — Owner approval: HOSSEINI AI head-avatar visual direction

- **Owner decision:** The owner explicitly approved retaining the existing HOSSEINI smiling 3D head as the single AI-agent identity, with a restrained Liquid Glass treatment.
- **Identity constraints:** Keep the head only (no neck or shoulders); preserve the recognizable face shape, brown hair and smile. Do not replace the identity with a generic orb, robot, unrelated face, or multiple alternate avatars.
- **Material treatment:** Use subtle glass-like edge highlights, controlled reflections and refined depth. Do not make the entire face transparent or glass-like; facial readability and recognizability take priority.
- **Behavioral states:** One consistent character may express five states: idle/ready, listening, thinking, speaking and success. Use restrained, natural facial reactions through eyes, blinking, eyebrows and mouth while preserving the same identity across states.
- **Inspiration boundary:** OpenAI Dots, Meta agent reactions and Grok's expressive conversational character were discussed as broad inspiration only; do not copy their specific designs or interactions.
- **Approval boundary:** This approves the visual direction and five-state character concept, not exact animation curves, timings, facial poses, component dimensions, asset production, or placement. Those details remain to be designed. No image asset, Figma work, code, tests, build, merge, release or deployment is authorized by this decision.


## 2026-12-16 — Owner approval: daily Follow-ups groups and task details

**Owner decision: APPROVED.** The owner approved presenting ordinary day-to-day open work in three independent accordion groups, in this order: «عقب‌افتاده»، «امروز»، «آینده». Show the item count beside each group title. Give the overdue group stronger visual emphasis only when it contains at least one item; do not make an empty overdue group look like an active warning.

Opening a task reveals its full details, including its title/description, canonical linked person/property/offer where applicable, due date/time and due-date change history, notes, and follow-up activity history. Available task actions may include explicit completion, rescheduling, and cancellation/rejection as appropriate. A task is never completed merely by opening it or receiving/dismissing a notification; completion requires an explicit owner action. Completed and rejected/cancelled outcomes remain distinct, and the existing incoming-work section stays separate above these ordinary task groups.

**Approval boundary:** This approves the three-group accordion structure, count placement, conditional overdue emphasis, and the stated task-detail/action principles. Exact row/card anatomy, typography, spacing, colors, icons, interaction animations, confirmation dialogs, and remaining edge cases remain OPEN. No coding or implementation authorization is granted.


## 2026-12-16 — Follow-ups task details open inline in the list approved

**Owner decision: APPROVED.** The owner approved opening a task's details inline within the Follow-ups list when its row is tapped, rather than navigating immediately to a separate task-detail screen. Tapping the same row again collapses the details.

- Keep the user in the current list context, preserving the surrounding overdue/today/upcoming group and position while inspecting a task.
- Show task actions only in the expanded state, consistent with the previously approved rule that task completion or other state changes require an explicit owner action.
- For unusually extensive information or activity history, provide a route from the expanded item to a dedicated full-detail page. This is a secondary deep-detail path, not the default interaction for routine review.
- The inline expansion should remain readable and controlled; do not turn the list into a permanently expanded, dense form. Use restrained motion and preserve normal vertical scrolling.

**Approval boundary:** This approves the default inline expand/collapse interaction and the optional secondary route for extensive details. Exact row/card anatomy, expansion height, animation, scroll behavior when expanding, simultaneous-open policy, exact action placement, and full-detail page contents remain OPEN. This is design approval only; no implementation authorization is granted.


## 2026-12-16 — Person Profile header and contact-action layout approved

**Owner decision: APPROVED.** The owner approved the proposed compact Person Profile header composition:
- One identity row contains the person's photo/default avatar, full name, and only genuine recorded role chips.
- The primary phone number is displayed clearly beneath the identity information when available.
- Secondary/profile operations are placed in a restrained overflow (three-dot) menu.
- Communication shortcuts are displayed as a separate row of independent icon actions (call, SMS, WhatsApp, Telegram), rather than being hidden behind a single generic communication button.
- Each shortcut is rendered only when supported by valid available contact details. Messenger availability or ownership must not be inferred from a phone number; preserve the separately approved messenger-verification rules.

**Approval boundary:** This approves the header information hierarchy and independent communication-shortcut arrangement only. Exact dimensions, avatar size, typography, spacing, icon treatment, overflow-menu contents, responsive behavior and all visual states remain OPEN. It does not approve the rest of the Person Profile visual design and does not authorize image/asset creation, Figma work, code, tests, build, merge, release or deployment.


## 2026-12-16 — Person Profile role accordions may remain open simultaneously

**Owner decision: APPROVED.** The owner approved independent role accordions that can remain expanded simultaneously. Opening one role section must not automatically collapse another. This supports reviewing a person's multiple genuine roles (for example, customer and owner) side by side/in the same scroll context.

- Preserve the existing approved role-section rules: render only roles the person actually has; each role section starts collapsed when the profile is first opened; sections are independently expandable; do not create duplicate person profiles.
- The ownership section remains conditional on an actual ownership relationship to a property registered in the system. Customer status, inquiry, phone number, representative/contact relationship or an unverified claim must never imply ownership.
- Expanded content must remain readable in the normal vertical page flow.

**Approval boundary:** This approves simultaneous-open behavior only. Exact accordion row anatomy, spacing, animation, scroll positioning, persistence of expanded state after navigation/re-entry, and detailed role content remain OPEN. UX approval only; no implementation, tests, build, merge, release or deployment is authorized.


## 2026-12-16 — Person Profile customer-role information groups approved

**Owner decision: APPROVED.** The owner accepted the proposed conceptual grouping of customer-role information into five independent subject areas:
1. Purchase or rental need.
2. Desired property characteristics.
3. Budget and financial conditions.
4. Preferred areas and priorities.
5. Customer notes and constraints.

This is a content-organization decision for the customer role section, intended to avoid one long, undifferentiated form. It does not establish exact field lists, field order within each group, data model, validation rules, editing behavior, or visual/card anatomy. Any information not supplied or verified must remain explicitly unknown/unverified rather than inferred.

**Approval boundary:** Conceptual grouping only. Detailed content, exact labels, accordion behavior within the customer role, dimensions, typography, spacing, visual states and interaction details remain OPEN. No implementation, tests, build, data/backend/API/database/migration, merge, release or deployment is authorized.


## 2026-12-16 — Customer need group: four core fields approved

**Owner decision: APPROVED.** The owner approved four core information areas for the Person Profile's customer-role group «نیاز خرید یا اجاره»:
1. **Transaction type:** purchase, rent/lease, or both.
2. **Need status:** currently active, or inactive/archived.
3. **Transaction purpose:** residential use, investment, office use, commercial use, or another purpose.
4. **Timing:** immediate, within one month, one to three months, more than three months, or unknown.

Keep transaction type distinct from property type: for example, «purchase» describes the transaction while «office» describes the intended property/use category. Do not conflate these dimensions. Unknown timing must remain explicitly unknown, not defaulted or inferred.

**Approval boundary:** This approves the four core information areas and the stated conceptual options only. Exact field controls, whether/how multiple values are supported, detailed labels, validation, edit/history behavior, visual anatomy and edge cases remain OPEN. UX/content approval only; no implementation, tests, build, data/backend/API/database/migration, merge, release or deployment is authorized.


## 2026-12-16 — Property-type-specific customer requirements fields approved

**Owner decision: APPROVED.** In the customer-role «مشخصات ملک موردنظر» group, the fields shown must depend on the selected property type. Show only fields relevant to that property type; do not display irrelevant fields as empty, disabled or placeholder controls.

- Use property-type-specific field sets rather than one universal checklist for all property types.
- A characteristic that is not applicable to a property type must not be presented as a requirement for that type.
- Example: room count must not be mandatory by default for an office property; include it only where relevant and where the customer's actual requirement calls for it.
- This decision is about conditional field visibility and applicability. It does not by itself approve the complete field taxonomy, which fields are mandatory versus preferred, matching weights, or the detailed UI.

**Approval boundary:** Dynamic field relevance by property type is approved. Exact field lists per type, required/preferred/optional rules, validation, multi-value/range behavior, labels, visual anatomy and matching treatment remain OPEN. UX approval only; no implementation, tests, build, data/backend/API/database/migration, merge, release or deployment is authorized.


## 2026-12-16 — Property requirement fields are optional staff-entered information

**Owner decision: APPROVED.** The owner clarified that the proposed property requirement fields in the customer profile are entered by the HOSSEINI team based on information obtained from the customer; they are not mandatory fields that must all be completed. Missing values must be allowed, and an incomplete customer profile must not be blocked merely because one or more property characteristics have not been collected.

The owner also indicated that the current level of definition for the apartment field proposal is sufficient for now; do not continue expanding this field list unless requested.

**Important boundary:** Optional data entry does not mean that a known mandatory customer requirement becomes optional in matching. When a criterion is actually collected and explicitly designated as mandatory, existing strict matching rules continue to apply. Missing/uncollected information must remain unknown, not be interpreted as «doesn't matter», «not required» or a match.

**Approval boundary:** This clarifies data-entry optionality and pauses further field-list elaboration at the current scope. It does not finalize all property-type field catalogs, exact controls, validation or implementation. No implementation, tests, build, data/backend/API/database/migration, merge, release or deployment is authorized.


## 2026-12-16 — Person Profile customer information scope frozen

**Owner decision: APPROVED.** The owner considers the customer information design completed to the current agreed scope and does not want to revisit or expand it during the current design work. Treat the customer-role information section as FROZEN for now. Do not proactively reopen its groups, fields or details. Revisit only if the owner explicitly asks, or if a concrete blocking inconsistency is discovered that makes the current approved design unsafe or internally contradictory; in that case explain the issue before changing anything.

This freeze does not imply that every possible field or edge case has been exhaustively specified, and it does not authorize implementation. Existing approved decisions and constraints remain in force, including staff-entered optional fields, unknown-vs-not-important distinction, property-type-specific relevance, and strict matching semantics.


## 2026-12-16 — Follow-ups: single expanded task at a time

**Owner decision: APPROVED.** Within the Follow-ups list, at most one task row may be expanded at a time.
- Tapping a collapsed task row expands that task inline.
- Tapping the same expanded row again collapses it.
- Tapping a different task row collapses the previously expanded task and expands the newly selected task.
- Preserve the user's list context, including the surrounding group and the user's position in the list; do not navigate away as part of this interaction.
- Task actions remain visible only inside the expanded task state.

This resolves the previously open question about simultaneous task expansion. It does not settle exact row/card anatomy, expansion height, animation, scroll positioning, action placement, or the secondary full-detail page. UX approval only; no implementation, tests, build, data/backend/API/database/migration, merge, release or deployment is authorized.


## 2026-12-16 — Follow-ups collapsed-row decision

The owner approved showing the task title, status, due date/time, and existing canonical links to the related person and property in the collapsed task row. Person and property appear in a separate quiet line below the title with restrained icons. Show each relationship only when the corresponding canonical link exists; never infer or fabricate it. Keep all task actions hidden until the row is expanded. This is a UX-only decision and does not authorize implementation.

**Verification context at decision capture:** branch `work/foundation-hardening`, commit `5e299b78fc1767df8143397c3fdb6801bfa56b61`; PR #1 Open/Draft/unmerged; Flutter CI push run #49801328915 completed successfully for this exact commit.

**Still open:** remaining exact visual anatomy, dimensions, typography, spacing, colors, icon treatment, animation, scroll positioning, action placement, confirmation dialogs, edge cases, and secondary full-detail page content/layout.


## 2026-12-16 — Follow-ups collapsed-row status/date placement and design delegation

The owner approved placing status and due date/time together on a single line above the task title in the collapsed ordinary-task row. In RTL layout, status sits at the line's leading/start side and due date/time at the opposite end. The task title remains the primary text below; the approved quiet person/property relationship line remains below the title; actions remain hidden until expansion.

The owner also delegated minor visual/presentation choices for the remaining Follow-ups row design to the assistant, so each low-impact detail need not be separately submitted for approval. This is narrowly limited to presentation decisions such as spacing, alignment, subtle icon treatment and visual hierarchy, within already approved behavior and product rules. Changes to workflows, data meaning, matching, canonical relationships, permissions, security, destructive actions, or material interaction/behavior still require explicit owner approval. Record decisions made under this delegation. UX/design only; no implementation authorization.


## 2026-12-16 — Follow-ups expanded ordinary-task detail presentation

**Design decision recorded under the owner's bounded visual-design delegation.** The expanded task remains an inline continuation of its row, within the same list and accordion group. Use a clear vertical reading order with restrained section separation; do not turn the expanded area into a dense editable form.

### Expanded content order
1. **Task identity:** retain the task title as the heading and show its description directly beneath it when a description exists. Do not invent a description or show an empty placeholder.
2. **Canonical relationships:** show linked person, property and/or offer as compact, clearly labelled references only when the corresponding canonical relationship exists. Each reference must open its authoritative record. Omit absent relationships; never infer a person, property or offer from text or proximity.
3. **Due information and due-date history:** keep the current due date/time easy to locate. If the due date has been changed, show a compact history of recorded changes, with previous and new values and change time where those values are actually stored. If no change history exists, omit this subsection rather than showing an empty history.
4. **Notes:** show recorded task notes as a distinct section, with their recorded time/author metadata when available. Do not fabricate metadata. This presentation decision does not add a note-creation or editing workflow.
5. **Activity history:** show factual, recorded task events in a compact timeline, newest first. Distinguish event time from due time. Do not treat opening the task, viewing a notification, or dismissing a notification as completion. When the history is too extensive for comfortable inline reading, provide a secondary «مشاهده همه سوابق» route to the dedicated full-detail page; do not navigate there automatically.

### Action area
- Place task actions after the information/history sections, separated visually from the record content.
- Keep «انجام‌شده» as the most prominent action, «تغییر موعد» secondary, and «لغو / رد» visually restrained and clearly distinct from completion.
- Actions remain available only while the task is expanded. They require an explicit owner action; merely opening the row never changes task status.
- This records presentation hierarchy only. It does not define confirmation-dialog copy/behavior, scheduling-sheet mechanics, cancellation reason requirements, or additional status transitions.

### Visual and interaction constraints
- Preserve the approved one-expanded-task-at-a-time behavior, inline expansion, tap-again-to-collapse behavior, and list/group/scroll context.
- Use readable spacing, quiet section labels, subtle dividers, and restrained iconography consistent with the approved light icy-blue/white Liquid Glass direction. Do not invent or finalize the dark palette.
- Keep content in normal vertical flow; avoid a fixed/sticky action bar that consumes list space.
- Omit empty sections and unavailable data rather than rendering empty cards or guessed values.
- The secondary full-detail route is an escape hatch for unusually extensive information/history, not the default task-opening path.

**Still OPEN:** exact typography, dimensions, section spacing, animation/scroll positioning, threshold for offering the full-detail route, confirmation behavior, rescheduling interaction, cancellation/rejection details, and full-detail page composition.

**Approval boundary:** This is a presentation specification made within the owner's limited delegation for minor Follow-ups visual details. It does not authorize implementation, assets, Figma work, tests, builds, data/backend/API/database/migrations, merge, release or deployment. Any material workflow or behavior change still requires explicit owner approval.


## 2026-12-16 — Follow-ups dedicated full-detail page: initial proposal (OPEN)

The dedicated full-detail page is a secondary route for unusually extensive task information/history. Inline expansion inside the Follow-ups list remains the default; ordinary row taps must not navigate to the full page.

**Proposed content order:**
1. Compact page header and back control.
2. Task status, current due date/time, title and recorded description.
3. Existing canonical links to person, property and/or offer, shown only when the authoritative relationship exists.
4. Current due information and recorded due-date-change history.
5. Recorded task notes, with author/time only when available.
6. Complete factual activity history, newest first, with event timestamps clearly distinguished from due date/time.

Returning from the page should restore the originating Follow-ups group and list position. The page should use a calm vertical layout, readable spacing, quiet section labels and subtle separators, consistent with the approved light icy-blue/white Liquid Glass direction. Omit empty sections and missing data. Do not infer relationships or add note editing/creation behavior.

**OPEN owner decision:** Should this page be inspection/history-only, leaving all task actions in the expanded inline item, or should it also repeat the already-approved actions at the bottom? No action placement or behavior is approved here. Either eventual choice must preserve explicit owner action and the distinction between completion and cancellation/rejection.

Other exact visual details and the threshold for offering the secondary route remain open. This is a design proposal only; no implementation, data changes, tests, build, merge, release or deployment is authorized.


## 2026-12-16 — Follow-ups dedicated full-detail task page

**Design specification — secondary route only.** A dedicated «جزئیات کامل پیگیری» page is the secondary destination from «مشاهده همه سوابق» inside the expanded inline task. It is intended for unusually extensive information/history, not as the default way to open a task and not as a second task record.

### Page hierarchy (RTL)
1. Compact top bar with an explicit back control and title.
2. Task identity header: title, recorded description if present, current status and current due date/time. Keep due information distinct from event timestamps.
3. Canonical relationship references to person, property and/or offer only where the authoritative relationship exists; each opens its canonical record. Omit missing links and never infer them.
4. Due-date history showing recorded previous/new values and change time where stored. Omit the section when there are no recorded changes.
5. Recorded task notes as a distinct section; show author/time metadata only when available. No note creation/editing is introduced.
6. Complete factual activity timeline, newest first; show event time and actor only when recorded. Do not manufacture events from viewing the page, notifications or assumptions.

### Presentation and navigation
- Use a readable single-column RTL layout, generous section spacing, quiet labels, subtle separators and restrained icons.
- Follow the approved light icy-blue/white palette and moderate Liquid Glass direction; do not invent the still-unapproved dark palette.
- Long history uses ordinary vertical scrolling; no fixed/sticky action bar.
- Omit empty sections, blank cards and placeholder values.
- Back navigation returns to the originating Follow-ups list and preserves the same task's expanded state, group and scroll context.
- Navigation must not create duplicate tasks, notes or activity events.

### Behavior boundary and unresolved items
This page is specified as a secondary detail/history view. Do not add state-changing controls, note editing, rescheduling, cancellation or completion actions to this page without separate owner approval. Existing actions remain as previously specified in the expanded inline task. Whether this page should expose actions, overflow-menu contents, history filtering/pagination, attachments/media and editing workflows remain OPEN.

**Authorization:** UX/design only. No code, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment authorized.


## 2026-12-16 — Final visual design: dedicated full-detail Follow-ups page

**Status: visual design complete.** The owner asked to complete the page using design judgment while preserving prior decisions and without code or data changes. The following visual choices close the design task; they do not approve new task behavior.

### Final mobile-first RTL anatomy
1. **Top app bar:** compact back control and title «جزئیات کامل پیگیری». No overflow menu in this version. Back returns to the originating Follow-ups list with the same task expanded and group/scroll position preserved.
2. **Task summary:** restrained elevated surface with actual status, prominent title, optional recorded description and a separate due date/time row. No action buttons. Status and due date are separate facts.
3. **Related records:** compact tappable rows for canonical person/property/offer links, each with a quiet icon, explicit relationship label and canonical title. Show only authoritative existing links; omit missing relationships.
4. **Due-date history:** oldest-to-newest change log showing previous → new due value and the recorded change timestamp. Keep change time distinct from due time. Omit if no recorded changes exist.
5. **Notes:** separate readable note surfaces, newest first; body text plus subdued author/time metadata only when recorded. No create/edit/pin/delete controls.
6. **Activity history:** newest first, grouped under quiet date dividers. Each event has a small timeline marker, concise title, optional factual detail, and actor/time metadata only when recorded. Never invent page-view, notification-view or inferred events.

### Visual and responsive rules
- Single-column, mobile-first RTL with consistent page gutters and comfortable text measure; retain the same reading order and a comfortable max-width on wider screens.
- Task title is strongest; section titles medium; metadata and relationship labels quiet. Use the approved Persian typography and established Persian numeral/date conventions.
- Use approved light icy-blue/white palette and moderate Liquid Glass. Blur/glass is restrained, not applied to every row. Dark-mode tokens are not defined here.
- Consistent rounded surfaces; reserve elevation for the task summary and selective grouping. Prefer whitespace and subtle dividers over nested cards.
- Semantic restrained colors only for real task statuses. Due-date history/activity remain neutral; no warning treatment for ordinary historical entries.
- Clear touch targets and canonical-link affordance. No decorative animation; any navigation motion is subtle and state-neutral.
- Normal vertical scrolling for long notes/history; no sticky action footer, filters, pagination or toolbar actions.

### Data/display and state rules
- Omit absent description, actor, timestamp, relationship and history; never guess or fabricate. Omit empty sections/cards.
- If optional sections are all absent, the task summary and valid canonical links remain; do not show empty-state cards for absent optional data.
- Loading may use quiet skeletons matching final geometry; skeletons are not records. On page-level load failure, show a clear non-destructive failure message and preserve a safe route back; retry/recovery interaction is not specified.
- Preserve readability at larger system font sizes; never rely on color alone to convey meaning.

### Explicitly excluded / not approved
No task state-changing actions on this page, note editing/creation/deletion, rescheduling, cancellation/rejection/completion, overflow menu, attachments/media, filtering/search/pagination, event taxonomy changes or canonical relationship changes. Any such behavior requires separate explicit owner approval.

**Authorization:** UX/UI design only. No code, assets, Figma, tests, build, data/backend/API/database/migration, merge, release or deployment authorized.


## 2026-12-16 — Person Profile: completed visual and role-content design

**Status: DESIGN COMPLETE for the current approved scope.** This closes the current Person Profile design pass. The previously frozen customer-information scope is preserved without expansion.

### Final page order
1. Identity/contact header.
2. Appointments and upcoming actions, only when real authoritative items exist.
3. Role-specific information (independent accordions for genuine roles).
4. Person-level communication/follow-up history and contact-number history.
5. Internal notes.
6. Profile activity/audit history.

Use one canonical person record and one continuous RTL vertical page. No role tabs, duplicate profiles or sticky action footer.

### Role content completed
- **Customer:** preserve the existing frozen five-group scope unchanged; do not reopen or expand it.
- **Owner:** registered canonical properties only; show recorded ownership share if present, support multiple owners/properties, indicate incomplete share totals below 100% and invalid totals above 100%, show primary property-contact designation only if recorded, and keep explicit participation intent separate from ownership. No ownership section without a genuine registered ownership relationship.
- **Guard/caretaker:** show only recorded property assignments and role label, current/previous assignment only if stored, canonical property links and available contact details. Never infer employment, authority, ownership or assignment. Preserve shared phone history.
- **Other people:** keep the approved catch-all with no nested taxonomy. Show only explicitly recorded relationship labels and canonical links. Builder/developer, representative, colleague or service-provider relationships appear only if explicitly recorded; no new role is inferred or imposed.

### Contact, communication and history rules
- Preserve the approved identity header and separate call/SMS/WhatsApp/Telegram shortcuts. Messenger verification belongs to the exact contact detail; phone presence or handoff does not verify ownership or prove message delivery/read.
- Current phone numbers appear first with one explicit primary designation; previous numbers remain in a quieter history with status/dates when stored. Replacing a number appends history; it does not erase the old number or transfer messenger verification.
- Person-level communication history contains only actually recorded interactions, newest first. Keep it separate from property/offer negotiation history and task activity. Show direction, channel, summary, time and actor only when known/stored. A shortcut or app handoff is not a communication event.
- Internal notes remain distinct from messages and audit events, newest first, with author/time only if stored. Do not duplicate notes in the activity list.
- Profile activity is a factual audit view of changes/actions on the person record, newest first. Task lifecycle and property/offer negotiation histories remain in their authoritative records. Passive profile viewing does not reorder the People directory or manufacture activity.

### Visual and interaction specification
- Mobile-first Persian RTL, single-column, consistent gutters, comfortable line length and ordinary vertical scrolling.
- Approved light icy-blue/white palette and restrained Liquid Glass; avoid nested glass cards. Use whitespace and subtle dividers.
- Compact identity header; quiet factual role chips; consistent restrained icons; readable title/section/metadata hierarchy.
- All applicable role accordions start collapsed and can remain independently open simultaneously. Use subtle short transitions and preserve normal scroll.
- No sticky action footer. Wider layouts retain the same reading order and comfortable max-width.
- Keep larger text sizes readable and do not rely on color alone for meaning.

### Empty/loading/error states
- Omit inapplicable role sections, missing shortcuts and absent relationships; never use placeholders that imply facts.
- A genuine role with no expected relationship record may show a short factual empty line, not a blank card.
- Loading may use quiet geometry-matched skeletons, never record-like fake content.
- Page-level failure shows a clear non-destructive message, does not expose fabricated/partial records for editing, and preserves a safe back route. Retry mechanics are not specified.
- Preserve profile scroll context when returning from canonical records where supported.

**Scope boundary:** Customer information remains FROZEN. This design adds no role taxonomy, automatic identity/ownership/participation inference, messenger-verification automation, communication-sending flow, task workflow, note permission/editor behavior, audit schema or backend/data changes. UX/UI design only; no implementation authorization.


## 2026-12-16 — Property Experience implementation record

The owner authorized completion of the first usable property-management increment. This is an implementation record, not a new product decision.

- Property directory now supports status filtering in addition to transaction/type filters; search includes explicit owner name/phone, offer data and supported property facts; list view uses the selected cover image.
- Newest and latest-updated sorting use explicit in-memory timestamps. Factual property activity refreshes the updated timestamp.
- The approved photographic hero is preserved. Its image area supports horizontal photo paging; tapping opens the full-screen paged gallery with count, close, zoom and downward dismissal.
- Media, validity/review, ownership, offers, property facts, notes and property history use collapsed-by-default sections.
- Sale/rent offers remain independent canonical records and each maintains its own append-only prototype history.
- Property-level related work shows only incoming items and tasks explicitly linked to that property. Converted incoming records are not duplicated beside their resulting task. Task links open the exact full Follow-up record.
- No interest is inferred from sharing/opening; no duplicate customer, offer or task records are created.

The implementation does not change the approved person/customer/follow-up architecture or the protected property hero design. Data remains in-memory-only; security and persistence remain deferred by explicit owner instruction.


## 2026-12-17 — Property media responsibility split — owner-approved

- Property Detail has one unified photo experience: the hero is the only photo entry point; horizontal paging changes photos of the current property; tapping the hero opens the full-screen album.
- The separate lower gallery/media browsing surface is removed from Property Detail.
- Adding/removing photos and choosing/changing the cover are performed from **ویرایش پرونده ملک** in a dedicated «مدیریت رسانه‌های ملک» section. The selected cover remains the image shown in the Property Detail hero and Files cards.
- The album remains a viewing/browsing surface; it is not a second media-management entry point.
- This decision supersedes the unresolved placement note in the 2026-12-17 Master Handoff audit. It does not authorize insecure persistence, media upload, or real-data use.


## 2026-12-20 — Owner approval: gentle HOSSEINI AI avatar motion language

- **Owner decision: APPROVED.** The five-state HOSSEINI AI head-avatar animation should feel soft, subtle, smooth, warm and pleasant. Motion must support clarity and character, never become flashy, noisy, childish, distracting or slow down the user's work.
- **Identity continuity:** Keep the same original smiling 3D head in all states: idle/ready, listening, thinking, speaking and success. Preserve the recognizable face, brown hair and smile; do not create alternate avatar identities.
- **Motion principles:** Prefer small natural eye, blink, eyebrow and mouth movements; gentle easing; short, quiet transitions; restrained internal light/edge highlights. Avoid sharp jumps, rapid repeated movement, strong pulsing, excessive glow, exaggerated expressions and constant movement when idle.
- **State integrity:** The visual state must reflect the assistant's actual runtime state. Do not show listening before microphone capture is active, thinking when no request is being processed, speaking without active speech output, or success before the relevant operation has actually succeeded. On failure or cancellation, return to the appropriate truthful state; no sixth avatar identity is introduced by this rule.
- **Accessibility/performance:** Respect the operating-system reduced-motion preference. In reduced-motion mode, use static or near-static state changes without essential information being conveyed by motion alone. Keep animation lightweight and avoid unnecessary continuous rendering.
- **Still OPEN / proposed for review:** Exact facial poses, animation durations/curves, transition matrix, success hold/fade behavior, error/cancel indication, audio-mouth synchronization, implementation technique and final component dimensions. These require a separate design pass before implementation.
- **Authorization boundary:** This approves the gentle motion language only. It does not authorize image generation, asset production, Figma edits, Flutter code, tests, builds, merge, release or deployment.

## 2026-12-20 — Owner approval: delayed-load launch-logo breathing

The owner approved a restrained animation for the existing HOSSEINI logo on the Flutter launch screen.

- Preserve the existing `logo.png` artwork, proportions, colors and composition; do not redraw or replace it.
- Do not animate immediately. If startup is still pending after approximately 2 seconds, gently vary logo brightness/opacity in a breathing rhythm (approximately 90%–100%, around a 2.8-second cycle).
- The logo must never blink fully off, disappear, flash rapidly, or imply an error. After the breathing threshold, an occasional low-intensity light sweep may pass over the logo approximately every 6 seconds; it must remain restrained and stop with the breathing effect.
- Stop the breathing immediately when startup work and logo precaching are complete; transition to the home screen without an artificial minimum splash duration.
- Reduced-motion and accessible-navigation preferences disable the breathing animation.
- No spinner, progress bar, new text, new border, or new dependency is introduced.
- The launch screen may wait only for actual startup work and the existing logo precache. Do not insert a fake delay merely to show animation.
- The current prototype has no substantial asynchronous startup task wired by default. The launch screen now exposes an optional local initialization hook; the breathing effect appears only when real startup work is connected and takes longer than the threshold. Do not fabricate loading work to demonstrate it.

**Implementation authorization:** The owner explicitly authorized implementation on the existing dedicated launch-screen branch, including focused tests and documentation. This does not authorize APK/IPA creation, PR merge, release, deployment, backend/API/database/migration changes, new dependencies, or modifications to `main`.

**Validation boundary:** Automated widget tests can verify threshold, pulse range, immediate exit after readiness, precache ordering and reduced-motion behavior. Real cold-start timing and visual quality still require device verification on Android and iOS.


## Owner decision — preserve Canva Create (+) motion and modal behavior (2026-12-25)

**Decision:** Preserve the actual interaction behavior in the Owner-supplied Canva-generated code when implementing the HOSSEINI Create (+) flow. This is not permission to redesign the domain workflow.

- The registration menu enters from the bottom with a coordinated fade-in and smooth upward motion.
- A dark translucent scrim appears simultaneously behind it, dims the source screen, and prevents interaction with the page underneath (including taps and scrolling).
- The scrim and menu are one modal layer. Dismissing it restores the original screen and state.
- Selecting **ثبت ملک** dismisses the menu before the form is shown; the two surfaces must not visibly stack. The property form then rises from the bottom with the same fade-and-move motion language.
- Form close/back returns to the registration menu; menu close returns to the originating screen. Preserve entered form values during navigation within the flow unless explicitly discarded.
- Use the same transition pattern for the other approved Create actions. Current approved action inventory is exactly **ثبت ملک، ثبت مشتری، ثبت بازدید**. This supersedes older provisional five-action inventories that included follow-up and quick note. Follow-ups remain in their own workflow/calendar.
- Keep the already-approved responsive proportions (menu about one-third and form about 70% of usable viewport height), safe-area handling, and keyboard visibility/reachability rules.
- Exact duration, easing, opacity, blur strength and other animation constants remain OPEN; do not guess them. Honor reduced-motion preferences without losing modal state clarity or navigation behavior.

**Authority:** The Canva code is the visual/interaction reference. Existing GitHub domain, form, validation, and business rules remain authoritative for application logic. No backend/API/database/migration, real-data, build, release, or deployment change is included.
