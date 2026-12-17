# Owner Feedback Gap Audit & Implementation Plan — 2026-12-17

## Purpose and authority

This document translates the owner's 2026-12-17 review of the 22-page mobile UI capture into an implementation checklist. It supplements, and where explicitly stated supersedes, earlier approved visual/UI decisions. The separately approved visual direction remains in force: luxury/minimal HOSSEINI identity, floating pill navigation, separate HOSSEINI AI entry, coordinated Light/Dark/System appearance, subtle motion and reduced-motion support. The Steel Blue `#315C78` remains a preferred candidate, not a finalized brand palette.

The current working branch is `work/foundation-hardening`; PR #1 remains Draft/Open/Unmerged. Work remains UI/prototype scope. No backend, database, migration, production persistence, authentication, synchronization, release, deployment, merge or APK/IPA build is authorized by this plan.

## Owner-confirmed requested changes

### Navigation and global shell
- Rename the People destination to **مشتری‌ها**.
- Show icons only in the bottom dock; keep accessible labels/tooltips for assistive technology.
- Preserve five positions: Home, Files, center Create (+), Customers, Follow-ups.
- Keep the HOSSEINI AI orb independent of the dock.
- The previous red annotations on the Home screenshot were accidental and are not change requests.

### Files and property detail
- Replace per-category archive presentation with one shared/global archive for all properties. Archive is a single destination alongside active properties; archiving must remain reversible and must preserve history and independent offer states.
- Add an explicit archive action to Property Detail; the current form has a status selector, but Property Detail has no direct archive action.
- Explain/review the existing “اعتبار و بازبینی اطلاعات” section before changing or removing it. In current code it stores a distinct information-verification status and last-reviewed/last-visited timestamps; “ثبت بازبینی” and “ثبت بازدید” are separate actions. Do not conflate verification, review and physical visit.
- Property cards should use the existing approved large-photo / overlapping-plaque composition. On the requested card variant, image fills the photo area, the plaque sits lower with a small strip of photo visible beneath it, price is on the plaque rather than over the photo, and the separate property-type heading above the card is removed.

### Customer profile and communication
- Review the communication/contact-number area for redundant presentation; retain necessary canonical contact data and phone history.
- Add Telegram and Instagram contact affordances only when the corresponding exact account/URL is explicitly stored; never infer account ownership from a phone number.
- Make call and SMS actions launch the native phone/SMS apps reliably on Android and iOS, with an explicit unavailable/failure fallback. The current Dart code invokes a custom MethodChannel; verify that matching native handlers actually exist in the generated Android/iOS projects before claiming the action works.
- Existing quick actions for WhatsApp/Telegram are intentionally disabled until exact messenger details are explicitly associated/verified. Preserve that safety boundary. Instagram must likewise use an explicit handle/profile URL, not a guessed account.

### Follow-ups
- Put a calendar entry point at the top, as a standalone icon without a card; tapping opens a Jalali calendar.
- Place “ثبت پیگیری” below the calendar.
- Remove the visible “ورودی‌های جدید” section from the ordinary Follow-ups screen as the latest owner request. Preserve the underlying incoming-item records/history and do not silently delete them.
- Remove the separate “ثبت سریع” entry point if it is only a duplicate of the calendar/Create follow-up path. Retain the central Create (+) action for other creation flows unless separately changed.
- Make “شخص مرتبط” and “ملک مرتبط” free-text fields in the specific quick-follow-up form, as requested, rather than forced dropdown selection.
- Investigate and fix the reported follow-up save failure. Current source has two different entry points (dialog-based task creation and modal-sheet composer); test both and ensure successful saves update the authoritative in-memory prototype store and surface validation/errors. Do not call an item persisted across app restarts.

### Property registration and numeric input
- Remove the manually entered “عنوان پرونده”; generate the display title from property category + transaction type. This is display derivation only; do not invent a persistent ID or change the property/offer domain model.
- Make neighborhood a selectable suggestion backed by a reusable list, with a plus action to add a new neighborhood. Adding a neighborhood should update the reusable prototype list; durable cross-device storage remains a future persistence/security gate.
- Parking and elevator each use exactly three explicit values: دارد / ندارد / نامشخص, wherever those amenities apply. Do not encode unknown as false.
- Sale price form: total price and price per square meter.
- Rent price form: deposit and monthly rent.
- Apply three-digit grouping to numeric inputs throughout the app without corrupting parsed values or decimal dimensions. Under monetary price fields, show the amount in Persian words. Build and test a reusable formatter/parser rather than formatting ad hoc in individual screens.

### Home dashboard
- Remove the motivational quote card. Show one daily quote outside any card, below HOSSEINI/logo, with a restrained shadow. Initial owner-supplied sample: «تا وقتی که می‌تونی بلند بشی، یعنی هنوز می‌تونی ادامه بدی.» Rotate daily.
- Increase the usable size of “برنامه‌های امروز” and “پیگیری‌های مهم” sections modestly.
- Replace “فایل‌های اخیر” with “آگهی‌های فعال”.
- Show active listing/property cards horizontally, side by side, swipeable by finger, reusing the established property-card visual language.
- A dedicated full Ads management area is deferred to a later phase.

## Source audit findings at branch snapshot 2026-12-17

| Area | Current repository evidence | Initial classification |
|---|---|---|
| Bottom navigation | Separate capsule exists; it still showed visible text labels and called the Customers destination «اشخاص». | Small UI fix; applied in current increment (icon-only, «مشتری‌ها» accessible label). |
| Files archive | Archive state is filtered in the Files screen, but the control is embedded in the category/result screen as «بایگانی این دسته». | UI/navigation refactor required to provide one global archive. |
| Property detail archive | Detail app bar has add-offer and edit actions; no direct archive action. Form status selector includes «بایگانی». | Add explicit, reversible detail action; test offer independence. |
| Verification/review | Expandable section exposes verification status, last reviewed and last visited, plus separate review/visit actions. | Existing functional prototype; clarify explanatory copy, don't delete. |
| Person communications | Profile has call/SMS actions plus disabled WhatsApp/Telegram icons. Dart calls a custom MethodChannel. | Native bridge availability must be verified; add explicit messenger/contact data before enabling extra icons. |
| Follow-ups | Updated on the working branch: a standalone calendar icon opens a Jalali month grid; “ثبت پیگیری” is directly below it; incoming items/history are hidden from the ordinary screen but remain in the in-memory store. | Implementation committed; CI/widget-test verification is still pending. |
| Follow-up references/save | Both dialog and modal-sheet composers now use free-text person/property fields. The entered labels are stored in the follow-up description; canonical person/property IDs remain null, so no master records are created or mutated. Save errors are surfaced to the user. | Regression tests added for both entry points, including save and no-canonical-link assertions; CI verification pending. |
| Property title | Updated: manual title input removed; display title is derived from property type + deal for new and edited records; no DB schema change. | Implemented on branch; CI verification pending. |
| Neighborhood | Updated: selectable suggestions and explicit + add-neighborhood dialog; values remain in-memory for the current session. | Implemented on branch; CI verification pending. |
| Price | Updated: sale has total + per-meter fields; rent has deposit + monthly rent; reusable Persian number parser/grouping and amount-to-words helper added. | Implemented on branch; CI verification pending. |
| Parking/elevator | Office parking changed to three-state; residential/villa/office applicable fields now use دارد / ندارد / نامشخص. | Implemented on branch; CI verification pending. |
| Property listing card | Updated: full photo background with lower overlapping plaque, price inside plaque, no separate type badge. | Implemented on branch; CI verification pending. |
| Archive | Updated: shared all-property archive filter and explicit property-detail archive action; sold/rented/stopped states remain distinct and are not auto-restored. | Implemented on branch; CI verification pending. |
| Customer contacts | Updated: duplicate current-phone row removed from history section; Telegram/Instagram handles can be explicitly saved and icons appear only when present. | UI implemented; native app-opening bridge remains unverified on Android/iOS. |
| Dashboard | Updated on the working branch: owner quote is outside a card; “فایل‌های اخیر” is replaced by horizontal “آگهی‌های فعال” cards. | Implementation committed; CI/widget-test verification is still pending. |

## Important interpretation and conflict handling

1. The global-archive request is the latest explicit owner decision and supersedes the older per-category archive presentation. It does not authorize deletion or alteration of existing property/offer records.
2. Hiding “ورودی‌های جدید” from the ordinary Follow-ups page supersedes its earlier visible placement. The underlying incoming workflow/history remains intact until a separate domain decision says otherwise.
3. The user's wording about free-text person/property associations applies to the specific follow-up composer, not the canonical person/property relationship model. These fields must not create or mutate person/property records implicitly.
4. “Communication and contact numbers are redundant” is a request to simplify the profile UI, not to discard phone numbers, phone history or exact contact identifiers.
5. The app remains a prototype with in-memory records and non-encrypted preferences. Do not use real customer/property data. Durable neighborhood lists, communication history, archive state and tasks require later approved secure persistence.

## Implementation sequence

1. Navigation label/icon-only change and clean the CI-blocking unused widget declaration.
2. Fix/verify CI analysis and tests; record exact outcomes.
3. Implement property-detail archive action and global archive entry, with tests.
4. Fix follow-up composer save path and streamline the Follow-ups screen/calendar.
5. Implemented the property title, neighborhood picker, transaction-specific pricing, reusable number formatting, amount-in-words display, three-state amenities, shared archive and property-card layout on the working branch; verify with CI.
6. Added explicit Telegram/Instagram fields and conditional icons. Verify the native communication bridge on Android/iOS before claiming calls, SMS or social URL launching works.
7. Home dashboard and property card changes are implemented on the working branch; responsive/widget-test and CI verification remain required.
8. Reconcile all approved design work: pill dock, separate assistant transition, Light/Dark/System preference and persistence. Keep AI provider/action integration out of scope.

Each phase must update this plan and the master handoff, add focused tests, and pass CI before being described as verified. No APK/IPA build or merge without separate explicit approval.


## Version 3 delivery tracking — 2026-12-17

The owner-requested Version 3 scope and meeting record are maintained separately:
- `docs/V3_IMPLEMENTATION_SCOPE.md`
- `docs/OWNER_REVIEW_MINUTES_2026-12-17.md`

Current status is deliberately conservative: most owner-requested UI/prototype changes are now implemented on `work/foundation-hardening`, with focused regression tests added or revised. They are not marked VERIFIED until the latest branch head passes GitHub Actions. Native phone/SMS/social-app launching still requires Android/iOS runtime verification.


## افزودنی نسخه سوم — 2026-12-17
- کارت‌های «برنامه امروز» و «پیگیری‌های مهم» کمی بزرگ‌تر شدند؛ حداقل ارتفاع ۷۶ پیکسل و padding متعادل.
- کاشی‌های پنل Create برای جلوگیری از سرریز متن در اندازه‌های کوچک اصلاح شدند.
- ثبت پیش‌نویس کاملاً خالی ملک مسدود شد؛ پیش‌نویس ناقص فقط با حداقل یک داده یا پیوست معنادار پذیرفته می‌شود.
- برای هر دو مسیر ثبت پیگیری، تست صریح عدم ایجاد رکورد با عنوان/موعد خالی اضافه شد.
- تست‌های قدیمی فرم ملک با حذف فیلد عنوان دستی هماهنگ شدند؛ عنوان نمایشی همچنان مشتق‌شده است.
- نتیجه CI نسخه جدید هنوز دریافت/تأیید نشده است؛ هیچ موردی VERIFIED تلقی نشود.


## آخرین اصلاحات بر اساس اولویت تصمیم‌های مالک — 2026-12-17

تصمیم‌های جدیدتر بر برداشت‌های قبلی اولویت دارند. اصلاحات زیر در آخرین تغییرات شاخه اعمال شده‌اند:
- عنوان بخش برنامه روزانه به «برنامه‌های امروز» تغییر کرد.
- پنل مرکزی Create حفظ شد، اما عنوان تکراری «ثبت سریع» به «ایجاد مورد جدید» تغییر کرد و گزینه مستقل «ثبت پیگیری» از آن حذف شد؛ ثبت پیگیری از صفحه پیگیری‌ها/تقویم در دسترس می‌ماند.
- دکمه مستقل دستیار از جایگاه شناور Scaffold به لایه امن محتوای اصلی منتقل شد تا خارج از محدوده صفحه قرار نگیرد و با نوار کپسولی ادغام نشود.
- نقص واقعی ثبت اطلاعات ارتباطی اصلاح شد: Telegram و Instagram در ایجاد و ویرایش شخص اکنون در رکورد موقت نگه‌داری می‌شوند؛ تست رگرسیون برای حفظ این اطلاعات اضافه شد.
- تست‌های داشبورد و فهرست املاک از داده نمونه صریح استفاده می‌کنند؛ تست‌های فرم برای پیمایش عناصر پایین صفحه اصلاح شدند؛ انتظار تست بایگانی با رفتار واقعی حفظ وضعیت «فروخته‌شده» هماهنگ شد.

### وضعیت اعتبارسنجی
- آخرین اجرای CI قابل مشاهده پیش از این اصلاحات: تحلیل ایستا موفق، ۷۰ تست موفق و ۱۴ تست ناموفق.
- علت شکست‌ها بررسی شد؛ شامل finderهای تکراری پیام SnackBar، انتظارهای قدیمی UI، داده تستی ناکافی و پیمایش به عناصر خارج از viewport بود.
- اصلاحات فوق commit شده‌اند، اما اجرای CI روی آخرین commit هنوز در دسترس/تأیید نشده است. بنابراین وضعیت کل پروژه همچنان **UNVERIFIED** است و نباید تحویل نهایی یا آماده‌بودن برای استفاده واقعی اعلام شود.
- هیچ APK/IPA ساخته نشده، PR ادغام نشده، و backend، دیتابیس مرجع و migrations تغییر نکرده‌اند.
