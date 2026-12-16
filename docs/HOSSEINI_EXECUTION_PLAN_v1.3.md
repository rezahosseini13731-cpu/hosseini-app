# HOSSEINI_EXECUTION_PLAN_v1.3

**وضعیت:** برنامه اجرایی برای بازبینی مالک؛ فقط مستندات.  
**مرجع داده:** `hosseini_ai.db` طبق تأیید مالک.  
**Backup مستقل:** نسخه تأییدشده باید دست‌نخورده بماند.

این نسخه هیچ مجوز اجرایی ایجاد نمی‌کند. هیچ کد، فایل، Migration یا دیتابیسی تغییر نکرده؛ هیچ پکیجی نصب و هیچ برنامه‌ای اجرا نشده است.

## ۱. قواعد کنترل مراحل

- هر مرحله مجوز، محدوده، آزمون و معیار پذیرش مستقل دارد. تأیید یک مرحله، اجازه خودکار شروع مرحله بعد نیست.
- هیچ آزمون یا Migrationای به دیتابیس اصلی یا Backup مستقل تأییدشده متصل نمی‌شود.
- طراحی API می‌تواند پیش از Idempotency انجام شود؛ اما هیچ endpoint نوشتنی پیش از قبولی مرحله Idempotency پیاده‌سازی یا فعال نمی‌شود.
- Initial Migration فقط پس از تثبیت مدل دامنه و قیود مصوب طراحی و ساخته می‌شود.
- Matching با Threshold=`All` باقی می‌ماند؛ هیچ وزن یا فرمول جدیدی ساخته نمی‌شود.
- هر مرحله `PASS`, `FAIL` یا `BLOCKED` می‌گیرد. ابهام و شکست پنهان نمی‌ماند.

## ۲. محیط آزمون و شواهد

### محیط‌ها

- **Static review:** بررسی source، schema، migration و قرارداد؛ بدون اجرای برنامه.
- **Unit test:** داده مصنوعی و DB موقت/ایزوله.
- **Integration test:** PostgreSQL آزمایشی مستقل.
- **Migration rehearsal:** SQLite کاری مستقل و PostgreSQL آزمایشی؛ نه فایل اصلی و نه Backup مستقل.
- **Mobile/security test:** شبیه‌ساز یا دستگاه آزمون، با حساب و داده غیرواقعی.

داده مصنوعی اولویت آزمون اولیه است. انتقال داده واقعی به staging نیازمند مجوز جدا و تکمیل کنترل‌های حفاظت داده است.

### شواهد

برای هر مرحله، گزارش آزمون باید محیط، نسخه ابزار، شناسه دیتابیس آزمایشی، آزمون‌های اجراشده و نتیجه را ثبت کند؛ بدون secret یا PII. محل پیشنهادی، artifact store کنترل‌شده CI یا مسیر گزارش مورد تأیید مالک است. مسیر و retention دقیق هنوز تعیین نشده‌اند و در این مرحله هیچ گزارش/فایلی ساخته نمی‌شود.

### دو آزمون مستقل ایزولاسیون

**آزمون A — عدم DDL در Import/Startup**

- بررسی ایستای همه مسیرهای `create_all`, `CREATE`, `ALTER`, `DROP`.
- پس از حذف `create_all` در مرحله 5، import/startup فقط در process ایزوله و با DB disposable انجام شود.
- SQL instrumentation، DDL recorder و مقایسه schema قبل/بعد باید نشان دهند هیچ DDL اجرا نشده است.
- تا قبولی مرحله 5، `app.main` در آزمون import اجرا نشود.

**آزمون B — عدم اتصال/نوشتن به دیتابیس مرجع**

- DSN آزمایش allowlist شود؛ مسیر canonical فایل اصلی و Backup در تنظیمات test به‌عنوان مقصد ممنوع باشند.
- ACL سیستم‌عامل دسترسی process آزمون به این مسیرها را مسدود کند.
- Network egress فقط به DB آزمایشی مجاز باشد.
- connection/file monitoring تلاش برای اتصال یا بازکردن مسیر مرجع را ثبت کند؛ هر تلاش—even denied—آزمون را fail می‌کند.
- hash قبل/بعد، در مرحله اجرایی مجاز، کنترل تکمیلی است؛ جایگزین ACL، allowlist و پایش نیست.

این دو آزمون مستقل‌اند: نبود DDL ثابت نمی‌کند اتصال مرجع رخ نداده؛ نبود اتصال مرجع هم ثابت نمی‌کند Import DDL اجرا نکرده است.

---

# ۳. مراحل اجرا

## مرحله 0 — تصمیمات و قراردادهای لازم

**هدف:** تثبیت تصمیم‌هایی که مدل، schema، امنیت یا رفتار محصول را تغییر می‌دهند.

**پیش‌نیازها:** بازبینی Blueprint v1.3.

**کارها:** بازیابی فرمول/وزن Matching؛ تعیین role/permission؛ PIN/OTP مشتری؛ واحد/دقت و قاعده مجموع سهم Ownership؛ retentionها؛ میزبان/region PostgreSQL و storage؛ semantics زمان Legacy و mapping `administrative_use`.

**آزمون/شواهد:** بازبینی اسناد و decision register، بدون اجرای برنامه/DB.

**معیار پذیرش:** تصمیم لازم برای هر مرحله موجود باشد، یا وابستگی مربوطه صریحاً BLOCKED بماند.

**توقف:** هیچ مقدار یا قاعده‌ای حدس زده نمی‌شود.

---

## مرحله 1 — آماده‌سازی محیط توسعه ایزوله

**هدف:** محیط قابل بازسازی بدون fallback به دیتابیس مرجع.

**پیش‌نیازها:** تعیین نسخه Python و سیاست dependency.

**فایل‌های احتمالی:** `requirements.txt`, تنظیمات نمونه و راهنمای توسعه؛ در آینده فایل‌های test/config.

**کارها:** بررسی `.venv` که به Python executable ناموجود ارجاع دارد؛ تثبیت runtime/dependencies؛ DSN صریح development/test؛ جلوگیری از fallback به SQLite مرجع؛ secret handling.

**وابستگی:** تصمیم محیط از مرحله 0.

**ریسک:** محیط فعلی اجراپذیری‌اش تأیید نشده؛ تنظیم نامشخص می‌تواند DB اشتباه را انتخاب کند.

**آزمون/شواهد:** config test در CI/local ایزوله؛ DSNهای مرجع رد شوند؛ نسخه‌ها بدون secret گزارش شوند.

**معیار پذیرش:** محیط test بازسازی‌پذیر و مستقل باشد.

**توقف:** نبود Python یا DSN صریح، مرحله را BLOCKED می‌کند.

---

## مرحله 2 — تثبیت مدل دامنه، روابط و قیود

**هدف:** تعیین کامل schema مقصد پیش از طراحی Initial Migration.

**پیش‌نیازها:** تصمیمات دامنه‌ای مرحله 0.

**فایل‌های احتمالی:** طراحی مدل در `app/models.py`, schemaهای دامنه و ERD؛ هیچ تغییری در این مرحله مستنداتی مجاز نیست.

**کارها:**

- تثبیت Person، Organization، User Account، Client Profile، Client Request، Owner، Property، Ownership، Ownership Share، Representation/Authorization، Offer، Building، Developer، Media، Share، Audit، Sync و Conflict.
- Property و Offer جدا؛ Person می‌تواند چند Client Request داشته باشد.
- Legacy owner name/phone در Property حفظ شود؛ از آن Owner یا Ownership خودکار ساخته نشود.
- Clientهای Legacy بر اساس نام/تلفن merge نشوند.
- Offer شماره 1، IDها، FKها، `NULL`، صفر، رشته خالی و timestamp خام حفظ شوند.
- `administrative_use` تا تصویب mapping تغییر نوع ندهد.
- تعیین nullability، default، unique، FK، status، versioning و retention مربوط به هر مدل.

### قیود Owner و Ownership

- Owner دقیقاً یکی از Person یا Organization را مرجع می‌گیرد.
- PostgreSQL `CHECK`، XOR اتصال را enforce می‌کند: یکی باید non-null و دیگری null باشد.
- Partial unique index جداگانه روی `person_id WHERE person_id IS NOT NULL` و `organization_id WHERE organization_id IS NOT NULL` از Owner تکراری برای همان هویت جلوگیری می‌کنند.
- FKها به Person/Organization برقرار می‌شوند.
- نام یا تلفن unique نیست؛ برای هویت کافی نیست.
- آزمون مثبت: Owner متصل به Person معتبر پذیرفته شود.
- آزمون مثبت: Owner متصل به Organization معتبر پذیرفته شود.
- آزمون منفی: هر دو اتصال خالی یا هر دو پر رد شوند.
- آزمون منفی: Owner دوم برای همان Person یا همان Organization رد شود.
- دو Person متفاوت با نام/تلفن مشابه خودکار ادغام نشوند.
- هیچ Owner/Ownership از فیلدهای Legacy Property ساخته نشود.
- Ownership به Property و Owner وصل، Share وابسته به Ownership و تاریخچه تغییر در Audit/version حفظ شود.
- سهم decimal دقیق است، اما unit/precision و الزام مجموع 100٪ تا تصمیم مالک تعیین نمی‌شوند.
- سهم‌ها normalize نمی‌شوند؛ هم‌پوشانی چند مالک ممکن است مشروع باشد؛ تعارض همان رابطه ثبت و انسانی بررسی می‌شود.

**آزمون/شواهد:** ابتدا model/constraint review؛ پس از تثبیت، unit tests مصنوعی و PostgreSQL test DB برای CHECK/partial unique/FK، Ownership و history.

**معیار پذیرش:** مدل و قیود مصوب باشند؛ هیچ Legacy به مالکیت حقوقی تبدیل نشده باشد.

**توقف:** تصمیم سهم/بازه/استثنای Owner باز باشد، schema مربوطه نهایی نشود.

---

## مرحله 3 — طراحی Migration Framework و Schema Ledger

**هدف:** طراحی زیرساخت نسخه‌بندی مستقل از طراحی مدل؛ هنوز Initial Migration ساخته نمی‌شود.

**پیش‌نیازها:** مرحله 1. طراحی framework می‌تواند هم‌زمان با مرحله 2 پیش برود، اما ساخت migration منتظر تثبیت مرحله 2 است.

**فایل‌های احتمالی:** migration configuration/revisions، ledger design، فرمان CLI و runbook.

**کارها:** انتخاب ابزار migration؛ ledger شامل revision/parent/checksum/status/time؛ migration خارج از startup؛ pre/post conditions؛ failure/forward-fix policy؛ environment guard و bootstrap design.

**آزمون/شواهد:** static/config tests با مقصد disposable؛ connection guard. این مرحله schema مقصد ایجاد نمی‌کند.

**معیار پذیرش:** چارچوب و ledger design تأیید شده باشد.

**توقف:** Initial Migration پیش از مدل دامنه مصوب ساخته نشود.

---

## مرحله 4 — Initial Migration و دیتابیس تازه از revision صفر

**هدف:** ساخت دیتابیس خالی از schema نهایی مصوب.

**پیش‌نیازها:** مرحله 2 تثبیت schema و constraints را تکمیل کرده باشد؛ مرحله 3 چارچوب و ledger را تأیید کرده باشد؛ PostgreSQL test مجاز در دسترس باشد.

**فایل‌های احتمالی:** Initial Migration، ledger، bootstrap command و migration tests.

**کارها:**

- ساخت Initial Migration فقط بر اساس schema مصوب مرحله 2.
- اجرای آن روی PostgreSQL آزمایشی خالی؛ نه دیتابیس اصلی یا Backup.
- بررسی ledger و seedهای مجاز، اگر نیازشان تصویب شده باشد.
- این مرحله **حذف `Base.metadata.create_all()` یا آزمون Import/Startup را انجام نمی‌دهد**؛ این موارد در مرحله 5 انجام می‌شوند.

**آزمون/شواهد:**

- Migration از revision صفر روی DB disposable.
- بررسی PK/FK/unique/partial unique/CHECK/index/default/nullability.
- آزمون ایجاد مجدد محیط تازه از همان revision.
- آزمون عدم اتصال مرجع طبق آزمون مستقل B.
- نتایج و schema hash در گزارش مرحله ثبت شوند.

**معیار پذیرش:** DB خالی با migration ساخته شود؛ ledger صحیح؛ تمام constraints با آزمون مثبت/منفی پاس شوند. عدم DDL هنگام Import هنوز معیار این مرحله نیست.

**توقف/بازگشت:** شکست، فقط DB آزمایشی را متوقف/بازسازی می‌کند؛ منبع و Backup دست‌نخورده می‌مانند.

---

## مرحله 5 — تثبیت Backend و حذف DDL از Import/Startup

**هدف:** حذف DDL خودکار از برنامه و تثبیت لایه‌بندی Backend.

**پیش‌نیازها:** Initial Migration و روش ایجاد DB تازه در مرحله 4 قبول شده باشند.

**فایل‌های احتمالی:** `app/main.py`, `app/database.py`, Router/Service/Repository/Settings modules.

**کارها:**

- حذف `Base.metadata.create_all()` از مسیر import/startup.
- اجرای schema فقط از migration command کنترل‌شده.
- تفکیک route/service/persistence.
- DSN صریح، transaction handling و structured errors.
- readiness در صورت schema revision نادرست fail شود، نه schema را اصلاح کند.

**آزمون‌ها و شواهد:**

- آزمون A مستقل: static scan، import/startup در process ایزوله، DDL recorder، schema hash پیش/پس.
- آزمون B مستقل: allowlist/denylist، ACL، network restriction و connection/file monitoring.
- اتصال آزمون فقط به DB disposable؛ source و Backup به هیچ تستی وصل نمی‌شوند.

**معیار پذیرش:** Import/Startup هیچ DDL اجرا نکند؛ آزمون عدم اتصال/نوشتن به مرجع نیز جداگانه PASS شود.

**توقف/بازگشت:** اگر هرکدام از دو آزمون fail باشد، برنامه اجرا/انتشار نمی‌شود.

---

## مرحله 6 — قراردادهای API (طراحی، نه پیاده‌سازی نوشتنی)

**هدف:** طراحی قرارداد API برای Flutter و سرویس‌ها.

**پیش‌نیازها:** مدل دامنه تثبیت‌شده و تصمیمات permission پایه. این مرحله می‌تواند با مرحله 7 از نظر مستندسازی موازی پیش برود؛ قرارداد نهایی باید با Auth design سازگار باشد.

**فایل‌های احتمالی:** OpenAPI/schema documentation؛ در این مرحله endpoint نوشتنی فعال نمی‌شود.

**کارها:** `/api/v1`؛ Properties، Offers، People/Clients/Requests، Matching، Draft، Calendar، Media، Share، Auth، Sync؛ pagination، validation، structured errors، permission موردنیاز، `Idempotency-Key` و `expected_version`.

**آزمون/شواهد:** contract lint/review؛ بدون برنامه/DB. گزارش شامل هر endpoint و permission.

**معیار پذیرش:** قرارداد نسخه‌دار و بازبینی‌شده باشد؛ طراحی API مجوز پیاده‌سازی نیست.

---

## مرحله 7 — Auth، Permission و Audit

**هدف:** حفاظت تمام دسترسی‌ها پیش از write endpoint یا دسترسی شبکه‌ای.

**پیش‌نیازها:** مدل Person/User، ماتریس نقش‌ها و مرحله 5؛ قراردادها با مرحله 6 هماهنگ شوند.

**فایل‌های احتمالی:** auth/permission/audit modules، migration revisions و route dependencies.

**کارها:** Password/TOTP/recovery/session/trusted device؛ default-deny و object authorization؛ Audit شامل actor/action/entity/record/previous/new/time/request/device/approval؛ log redaction و محدودیت تغییر Audit.

**آزمون/شواهد:** AuthZ matrix، revoke، TOTP/recovery، Audit atomicity، log scan در DB test. هیچ اتصال به source.

**معیار پذیرش:** همه routeها permission دارند؛ عدم احراز دسترسی نمی‌دهد.

**توقف:** route بدون محافظ یا secret در log، مرحله را رد می‌کند.

---

## مرحله 8 — Idempotency و Concurrency (قبل از Write API)

**هدف:** تکمیل retry، concurrency و transaction قبل از هر endpoint نوشتنی.

**پیش‌نیازها:** API contract، Auth/actor، PostgreSQL test DB و transaction policy.

### عملیات کوتاه

- idempotency record با قید یکتا روی scope عامل/operation/key.
- fingerprint canonical و نسخه‌دار؛ null/zero/empty جدا.
- وضعیت‌ها:
  - `in_progress`: claim ثبت است و عملیات نهایی نشده.
  - `completed`: business mutation، Audit و response نهایی commit شده‌اند.
  - `failed`: شکست نهایی ثبت‌شده؛ همان payload/key همان نتیجه را می‌گیرد.
- mutation، Audit و نتیجه idempotency در یک transaction نهایی اتمیک باشند.
- همان key/payload → پاسخ قبلی؛ همان key/payload متفاوت → `409`, بدون mutation.
- خطای transient پیش از commit → transaction rollback، claim قابل retry باقی می‌ماند.
- failure نهایی → پاسخ failure ثبت‌شده؛ تلاش جدید عملیات جدید با key جدید است.
- قطع اتصال پیش از commit → retry همان key پس از بررسی وضعیت؛ mutation دوباره اجرا نشود مگر عدم commit اثبات شود.
- قطع اتصال پس از commit → retry همان key پاسخ completed را بازیابی کند.
- درخواست هم‌زمان: فقط یک claim؛ درخواست دیگر نتیجه را می‌گیرد یا وضعیت in-progress کنترل‌شده.

### عملیات طولانی، Lease و Fencing

- operation، idempotency claim و outbox event در یک transaction ساخته شوند؛ پاسخ آغازین `202` با `operation_id`.
- Lease شامل owner/worker و زمان اعتبار است.
- با هر واگذاری مالکیت، **Fencing Token** یکنواخت و افزایشی روی operation ثبت شود.
- worker باید fencing token را در تمام updateهای وضعیت ارائه کند.
- Business Mutation و Audit در transactionای انجام شوند که operation row را lock کرده و token جاری را validate می‌کند.
- worker قدیمی با token منقضی/کمتر از token جاری مجاز به commit نیست؛ تمام writeهای داخلی آن رد/rollback می‌شوند.
- processor جدید پس از گرفتن lease، پیش از هر اجرای دوباره، وضعیت durable قبلی را بررسی می‌کند:
  1. اگر `completed` است، پاسخ ذخیره‌شده را بازمی‌گرداند.
  2. اگر DB mutation/Audit commit شده ولی پاسخ/operation state مبهم است، با operation ID و Audit بررسی و reconcile می‌کند.
  3. فقط اگر نبود commit یا side effect قبلی با شواهد قابل اتکا مشخص شد، ادامه می‌دهد.
- **انقضای Lease به‌تنهایی مجوز اجرای مجدد Business Mutation یا Side Effect نیست.**
- برای Side Effect خارجی، outbox پیام durable و شناسه یکتا دارد؛ worker تکراری همان پیام را ارسال کند، downstream idempotency key/provider reference و reconciliation استفاده شود.
- Exactly-once عمومی برای سرویس خارجی تضمین نمی‌شود. ممکن است درخواست بیرونی موفق شده باشد اما پاسخ/ثبت محلی از دست رفته باشد؛ در این حالت reconciliation یا بررسی دستی لازم است، نه ارسال کورکورانه دوباره.

**آزمون‌ها و شواهد:**

- دو worker هم‌زمان برای یک operation.
- worker قدیمی پس از انقضای lease و گرفتن fencing token جدید تلاش به commit کند؛ باید رد شود.
- worker قدیمی commit transaction را پیش از takeover گرفته باشد؛ worker جدید باید پس از lock وضعیت commit را ببیند و اجرا نکند.
- crash قبل/بعد commit و قطع پاسخ.
- transient و final failure.
- duplicate outbox delivery.
- side effect قبلی نامعلوم و reconciliation.
- same key/same payload و same key/different payload.
- همه آزمون‌ها روی PostgreSQL test DB و سرویس شبیه‌سازی‌شده؛ نه محیط واقعی.

**معیار پذیرش:** هیچ processor قدیمی نتواند پس از واگذاری مالکیت commit کند؛ وضعیت قبلی پیش از اجرای مجدد بررسی شود؛ side effect خارجی بدون idempotency/reconciliation دوباره اجرا نشود.

**توقف:** تا قبولی این مرحله، هیچ endpoint نوشتنی پیاده‌سازی یا فعال نمی‌شود.

---

## مرحله 9 — پیاده‌سازی API نوشتنی

**هدف:** اجرای قراردادهای مصوب با کنترل‌های کامل.

**پیش‌نیازها:** مراحل 4–8 قبولی؛ Idempotency/concurrency آماده.

**فایل‌های احتمالی:** Router/Service/Schemas و تست API.

**کارها:** Property/Offer/Client/Request/Draft endpoints؛ AuthZ، validation، transaction، Audit، Idempotency و `expected_version`; archive/trash/restore به‌جای delete عمومی.

**آزمون/شواهد:** integration tests روی DB test؛ role matrix، retry، stale version، rollback، archival/restore.

**معیار پذیرش:** هیچ write endpoint بدون Idempotency، authorization، Audit و concurrency deploy نشود.

**توقف:** شکست هر کنترل، endpoint را غیرفعال/منتشرنشده نگه می‌دارد.

---

## مرحله 10 — Migration rehearsal SQLite به PostgreSQL

**هدف:** آزمایش انتقال قابل تکرار روی محیط‌های جدا.

**پیش‌نیازها:** مراحل 2–5 و schema مقصد آماده؛ مجوز مستقل staging/داده.

**محیط‌ها:** PostgreSQL disposable و SQLite working copy مستقل؛ ابتدا synthetic data. دیتابیس اصلی و Backup تأییدشده هیچ‌گاه test/target/scratch نیستند.

**پیش از داده واقعی:** رمزگذاری انتقال و ذخیره، محدودیت کاربران/ابزارها، access audit، عدم PII در گزارش عمومی، retention و حذف امن، network egress محدود و مجوز جداگانه. داده مصنوعی اولویت دارد.

**کارها:** حفظ ID/FK/NULL/zero/empty/timestamps خام؛ `administrative_use` بدون تبدیل؛ Offer 1 عیناً؛ مقایسه counts، ID sets، row fingerprints، FK و schema.

**آزمون/شواهد:** اتصال allowlist، ACL، پایش اتصال و گزارش مقایسه غیرشخصی؛ restore rehearsal.

**معیار پذیرش:** اختلاف حل‌نشده وجود نداشته باشد یا استثناها تأیید شده باشند.

**توقف:** mismatch یا نقص حفاظت، staging را متوقف می‌کند؛ مرجع و Backup تغییر نمی‌کنند. این قبولی cutover نیست.

---

## مرحله 11 — Matching و محاسبات اجاره

**هدف:** پیاده‌سازی قواعد مالک بدون فرمول‌سازی خودسرانه.

**پیش‌نیازها:** Client Request، provenance و فرمول/وزن مصوب.

**فایل‌های احتمالی:** `app/matching.py`, `app/matching_backup.py` و سرویس جدید.

**کارها:** Threshold=`All`; مشتری ثبت‌شده و Request فعال؛ Unknown/صفر/اظهارشده/تأییدشده متمایز؛ خروجی قابل توضیح و rule-version؛ ضریب اجاره default 30.

**آزمون/شواهد:** داده synthetic و موارد مصوب مالک، در محیط test؛ بدون PII.

**معیار پذیرش:** فرمول تأییدشده و All رعایت شود؛ Unknown صفر نشود.

**توقف:** نبود فرمول مرجع، پیاده‌سازی نهایی Matching را مسدود می‌کند.

---

## مرحله 12 — Flutter Authentication و اپ کارکنان

**هدف:** اپ Flutter برای Android/iOS طبق طراحی تأییدشده.

**پیش‌نیازها:** Auth و API قراردادشده؛ منابع UI در دسترس.

**فایل‌های احتمالی:** پروژه Flutter جدید؛ در ساختار فعلی موجود نیست.

**کارها:** Password/TOTP/recovery، token storage در Keystore/Keychain، refresh/revoke، UI RTL/جلالی/تومان.

**آزمون/شواهد:** simulator/device test؛ build Android/iOS، revoke، logout و عدم ثبت token؛ اتصال فقط به API staging.

**معیار پذیرش:** هر دو platform build و Auth آنها در staging قابل آزمون باشد.

**توقف:** API/Auth ناامن باشد، اپ به داده واقعی وصل نشود.

---

## مرحله 13 — Offline Sync و Conflict

**هدف:** دسترسی رمزگذاری‌شده آفلاین بدون overwrite خاموش.

**پیش‌نیازها:** versioned write API، idempotency، device model و policy cache.

**فایل‌های احتمالی:** Flutter local store/sync engine؛ API و Sync/Conflict models.

**کارها:** encrypted local DB، Keystore/Keychain، backup exclusion، cursor/mutation، conflict record، human resolution، device revoke و wipe-on-next-connect.

**آزمون/شواهد:** قطع/وصل، retry، concurrent edit، delete/update conflict، revoke offline، backup exclusion و data encryption.

**معیار پذیرش:** همه تغییرها قابل ردیابی و conflictها قابل حل باشند.

**توقف:** mutation گم‌شده یا conflict پنهان، انتشار را متوقف می‌کند.

---

## مرحله 14 — Customer Access، رسانه و Share

**هدف:** لینک مشتری با دسترسی سروری محدود و قابل لغو.

**پیش‌نیازها:** AuthZ، Share، Media و تصمیم PIN/OTP.

**فایل‌های احتمالی:** Customer browser UI و API Share/Media.

**کارها:** GET بی‌اثر، POST exchange، session محدود، CSRF/CSP/log redaction، فیلتر field/media سمت سرور و URL رسانه خصوصی.

**آزمون/شواهد:** scanner simulation، replay، expiry/revoke، CSRF، IDOR، customer isolation و media authorization.

**معیار پذیرش:** هر دسترسی خارج Share رد شود.

**توقف:** هر نشت بین مشتریان مانع انتشار است.

---

## مرحله 15 — AI، تولید و Cutover آینده

**هدف:** AI مرکزی دو محیطی و آمادگی تولید؛ cutover تصمیمی مستقل است.

**پیش‌نیازها:** Auth، Audit، Share، Matching decisions، provider/hosting، RPO/RTO.

**فایل‌های احتمالی:** AI orchestration، approval، deployment/monitoring/backup runbooks.

**کارها:** ابزارهای محدود API؛ AI بدون DB credential؛ حساس با approval؛ backup/restore drills؛ کنترل writeهای cutover و حفظ تغییرات جدید با outbox/replay.

**آزمون/شواهد:** authorization leakage، approval replay، restore، cutover rehearsal، rollback/reconciliation.

**معیار پذیرش:** مالک شواهد را جداگانه تأیید کند و cutover را مستقلاً تصویب کند.

**توقف:** RPO/RTO، میزبان یا حفظ تغییرات پس از cutover نامعلوم باشد، cutover ممنوع است.

# ۴. وابستگی مراحل و امکان موازی‌سازی

ترتیب خط اصلی:

```text
0 تصمیمات
  → 1 محیط توسعه
  → 2 مدل دامنه و قیود
  → 3 طراحی Migration Framework/Ledger
  → 4 Initial Migration و DB خالی
  → 5 Backend تثبیت‌شده و حذف create_all
  → 6 طراحی قرارداد API
  → 7 Auth/Permission/Audit
  → 8 Idempotency/Concurrency
  → 9 پیاده‌سازی Write API
```

پس از تثبیت مدل‌ها و Backend پایه:

- **مرحله 6 (طراحی API) و مرحله 7 (طراحی/پیاده‌سازی Auth/Audit)** می‌توانند بخشی از کار را موازی انجام دهند؛ قرارداد نهایی باید permission matrix مرحله 7 را منعکس کند.
- **مرحله 10 (Migration rehearsal)** می‌تواند پس از مراحل 2–5 در محیط مستقل پیش برود و به پیاده‌سازی Write API وابسته نیست؛ اما داده واقعی فقط با مجوز و حفاظت Staging.
- **مرحله 11 (Matching)** به مدل Request و تصمیم فرمول وابسته است. سرویس محاسبه در محیط test می‌تواند مستقل از Flutter توسعه یابد؛ endpoint دارای write/result persistence به Idempotency مرحله 8 وابسته است.
- **مرحله 12 (Flutter shell/design)** می‌تواند پس از قرارداد API پیش برود؛ اتصال به endpoint نوشتنی تا قبولی مرحله 9 مجاز نیست.
- **مرحله 13 (Offline Sync)** به versioning و write API مرحله 9 وابسته است.
- **مرحله 14 (Customer Access)** به Auth، Share model و Media authorization وابسته است؛ UI می‌تواند بر اساس contract mock طراحی شود، اما دسترسی واقعی نه.
- **مرحله 15 (AI)** به Auth، Audit، Share و decisionهای provider/policy وابسته است؛ کار طراحی ابزارها می‌تواند زودتر انجام شود ولی اجرا نه.

موازی‌سازی مجوز عبور از gateها یا استفاده از DB مرجع نیست.

# ۵. تغییرات نسبت به v1.2

- نمودار وابستگی با ترتیب متن همسان شد: مرحله 5، API Contract مرحله 6، Auth/Audit مرحله 7، Idempotency مرحله 8 و Write API مرحله 9.
- امکان موازی‌سازی واقعی مراحل API Contract/Auth و Migration rehearsal/Matching design توضیح داده شد.
- حذف `create_all` فقط در مرحله 5 باقی ماند؛ مرحله 4 صرفاً ساخت/آزمون DB خالی را پوشش می‌دهد.
- آزمون نهایی عدم DDL در Import/Startup به مرحله 5 منتقل شد؛ آزمون عدم اتصال/نوشتن به مرجع مستقل باقی ماند.
- Fencing Token، رد commit worker قدیمی، بازیابی وضعیت commit پیش از mutation مجدد، و عدم کفایت انقضای Lease به‌تنهایی اضافه شد.
- آزمون‌های رقابت worker قدیمی/جدید و Lease expiry اضافه شدند.
- محدودیت exactly-once برای Side Effect خارجی صریح باقی ماند.

# ۶. تصمیمات باز و ریسک‌های باقی‌مانده

**تصمیمات باز:** فرمول Matching؛ PIN/OTP مشتری؛ واحد/دقت سهم و مجموع سهم‌ها؛ استثنای چند Owner برای یک Person/Organization؛ retentionهای Idempotency/offline؛ role matrix؛ host/region؛ RPO/RTO؛ timezone Legacy و mapping `administrative_use`.

**ریسک‌های باقی‌مانده:** `create_all` فعلی در import؛ `.venv` به executable ناموجود ارجاع می‌دهد؛ migrationهای دستی؛ داده Legacy بدون semantics کامل؛ scannerهای پیشرفته؛ دستگاه آفلاین پس از revoke؛ ابهام نتیجه Side Effect خارجی؛ مجموع سهم نامشخص.

## تأیید عدم اجرا

این سند صرفاً مستنداتی است. **هیچ کد، فایل، دیتابیس، Backup، Migration، پکیج یا زیرساختی تغییر نکرده یا ایجاد نشده است؛ هیچ برنامه‌ای اجرا نشده است.** سند برای بازبینی ارائه می‌شود و پس از آن متوقف می‌مانم تا تأیید صریح مالک برسد.