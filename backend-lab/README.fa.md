# آزمایشگاه موقت Backend برای HOSSEINI

این پوشه یک محیط آزمایشی مستقل است؛ Backend قدیمی 0.8.0 را به‌عنوان Backend نهایی فرض نمی‌کند.

## وضعیت فعلی
- فقط API آزمایشی health و ثبت/خواندن رکورد ساختگی دارد.
- دیتابیس SQLite فقط در `backend-lab/data/` مجاز است.
- نام فایل دیتابیس مرجع `hosseini_ai.db` صریحاً رد می‌شود.
- ساخت جدول فقط با اجرای دستی `python init_db.py` انجام می‌شود؛ startup هیچ migration یا create_all اجرا نمی‌کند.
- تمام endpointهای داده‌ای نیازمند Bearer Token حداقل ۳۲ کاراکتری‌اند.
- این API هنوز قرارداد Flutter را پیاده‌سازی نمی‌کند و نباید به‌عنوان Backend عملیاتی استفاده شود.

## اجرا در Codespaces
در ریشه مخزن:
```bash
cd backend-lab
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export HOSSEINI_LAB_MODE=1
export HOSSEINI_LAB_TOKEN="$(python -c 'import secrets; print(secrets.token_urlsafe(48))')"
export HOSSEINI_LAB_DB_PATH="$PWD/data/codespaces_test.sqlite3"
python init_db.py
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

در تنظیمات Ports در Codespaces، پورت 8000 را ابتدا Private نگه دارید. endpoint سلامت عمومی است؛ مسیرهای /lab نیازمند Bearer Token هستند. قبل از هرگونه دسترسی از گوشی، باید token امن را در تنظیمات runtime قرار دهید و HTTPS URL را استفاده کنید.

## تست
```bash
pytest -q
```
