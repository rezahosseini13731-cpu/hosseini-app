# HOSSEINI REAL ESTATE — UX Decisions Log (2026-12-15)

Status: owner-approved UX decisions captured during product-design discussion. This document records design intent; it does not claim that the described behavior is implemented.

## How to interpret this document

- "Approved" means the owner explicitly accepted the behavior in the design discussion.
- "Proposed / pending" means it was suggested but has not received explicit approval.
- This log captures the latest detailed UX decisions and supplements the broader product and UI documents.
- Where this log conflicts with older prototype documentation or implementation, do not silently assume either side is correct. Reconcile the domain taxonomy and implementation mapping with the owner before changing code.
- No backend, database, migration, production data, or application code change is authorized by this UX log.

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

## 5. Not yet designed or not yet approved

- Full details of the owner-registration and multi-owner percentage flow. This is the next planned design topic; the previously discussed domain principle is that ownership shares are explicit and must not be inferred or silently normalized.
- Final mandatory fields and validation rules for each registration step.
- Exact category-specific fields and option dictionaries for every property category, including separate definitions for مستغلات and ویلایی.
- Final result-screen layout for search and filters.
- Exact gallery editing, persistent media storage, video, and sharing behavior.
- Exact visual dimensions, spacing, and final interaction prototypes for all controls.
- Reconciliation of the six latest visible category tiles with the older seven-category prototype/domain taxonomy.
