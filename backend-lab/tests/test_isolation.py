import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def test_database_path_is_inside_lab(tmp_path):
    env = os.environ.copy()
    env.update(HOSSEINI_LAB_MODE="1", HOSSEINI_LAB_TOKEN="x" * 40,
               HOSSEINI_LAB_DB_PATH=str(ROOT / "data" / "test.sqlite3"))
    code = "from app.database import DB_PATH, DATA_DIR; assert DATA_DIR in DB_PATH.parents"
    subprocess.run([sys.executable, "-c", code], cwd=ROOT, env=env, check=True)

def test_production_filename_is_rejected(tmp_path):
    env = os.environ.copy()
    env.update(HOSSEINI_LAB_MODE="1", HOSSEINI_LAB_TOKEN="x" * 40,
               HOSSEINI_LAB_DB_PATH=str(ROOT / "data" / "hosseini_ai.db"))
    result = subprocess.run([sys.executable, "-c", "import app.database"], cwd=ROOT, env=env, capture_output=True)
    assert result.returncode != 0
    assert b"Refusing to use" in result.stderr

def test_external_database_path_is_rejected(tmp_path):
    env = os.environ.copy()
    env.update(HOSSEINI_LAB_MODE="1", HOSSEINI_LAB_TOKEN="x" * 40,
               HOSSEINI_LAB_DB_PATH=str(tmp_path / "outside.sqlite3"))
    result = subprocess.run([sys.executable, "-c", "import app.database"], cwd=ROOT, env=env, capture_output=True)
    assert result.returncode != 0
    assert b"must remain inside" in result.stderr
