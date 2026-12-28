import os
from pathlib import Path
from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, sessionmaker

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = (ROOT / "data").resolve()
DB_PATH = Path(os.environ.get("HOSSEINI_LAB_DB_PATH", str(DATA_DIR / "codespaces_test.sqlite3"))).expanduser().resolve()

if os.environ.get("HOSSEINI_LAB_MODE") != "1":
    raise RuntimeError("Backend lab refuses to start unless HOSSEINI_LAB_MODE=1")
if DB_PATH.name.lower() in {"hosseini_ai.db", "hosseini_ai.sqlite", "hosseini_ai.sqlite3"}:
    raise RuntimeError("Refusing to use the protected production/source database filename")
if DB_PATH != DATA_DIR and DATA_DIR not in DB_PATH.parents:
    raise RuntimeError("Lab database must remain inside backend-lab/data/")
if DB_PATH.exists() and DB_PATH.is_symlink():
    raise RuntimeError("Symlink database paths are not allowed")
DATA_DIR.mkdir(parents=True, exist_ok=True)

DATABASE_URL = f"sqlite:///{DB_PATH.as_posix()}"
engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

class Base(DeclarativeBase):
    pass

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
