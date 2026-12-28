from app.database import Base, DB_PATH, engine
from app import models  # noqa: F401

if DB_PATH.exists() and DB_PATH.name.lower() in {"hosseini_ai.db", "hosseini_ai.sqlite", "hosseini_ai.sqlite3"}:
    raise SystemExit("Refusing protected database")
Base.metadata.create_all(bind=engine)
print(f"Created isolated lab database: {DB_PATH}")
