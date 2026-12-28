"""Isolation guarantees from the execution plan (v1.3, section 2).

Two independent checks:

* **Test A — no DDL or database connection in source.** A static scan of the
  backend package for schema-mutating or connecting statements. Stage 1 has no
  ORM layer at all, so any hit means the boundary was crossed.
* **Import safety.** Importing the application must not require a configured
  environment and must not touch a database; configuration is validated only
  when an application is actually built.
"""

from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path

BACKEND_ROOT = Path(__file__).resolve().parents[1]
APP_ROOT = BACKEND_ROOT / "app"

#: Patterns that would mean the backend mutates schema or opens its own
#: connection. Keep this list strict: false positives are a prompt to explain
#: the code, not to loosen the check.
FORBIDDEN_PATTERNS: dict[str, str] = {
    "create_all": r"\bcreate_all\b",
    "create table": r"\bcreate\s+table\b",
    "alter table": r"\balter\s+table\b",
    "drop table": r"\bdrop\s+table\b",
    "sqlite import": r"\b(?:import\s+sqlite3|from\s+sqlite3)\b",
    "driver connect": r"\b(?:psycopg2?|asyncpg)\.connect\s*\(",
    "create_engine": r"\bcreate_engine\s*\(",
}


def _backend_sources() -> list[Path]:
    return sorted(APP_ROOT.rglob("*.py"))


def test_backend_package_has_sources() -> None:
    assert _backend_sources(), "expected backend sources to scan"


def test_no_ddl_or_database_connection_in_backend_sources() -> None:
    offenders: list[str] = []

    for path in _backend_sources():
        text = path.read_text(encoding="utf-8")
        for label, pattern in FORBIDDEN_PATTERNS.items():
            if re.search(pattern, text, flags=re.IGNORECASE):
                offenders.append(f"{path.relative_to(BACKEND_ROOT)}: {label}")

    assert not offenders, f"forbidden database operations found: {offenders}"


def test_importing_the_app_does_not_require_configuration() -> None:
    env = {
        key: value
        for key, value in os.environ.items()
        if key not in {"DATABASE_URL", "BACKEND_ENVIRONMENT", "BACKEND_ENABLE_DOCS"}
    }
    env["PYTHONPATH"] = str(BACKEND_ROOT)

    result = subprocess.run(
        [sys.executable, "-c", "import app.main, app.config, app.errors, app.middleware"],
        cwd=BACKEND_ROOT,
        env=env,
        capture_output=True,
        text=True,
        timeout=120,
    )

    assert result.returncode == 0, result.stderr


def test_building_the_app_without_configuration_fails_closed() -> None:
    env = {
        key: value
        for key, value in os.environ.items()
        if key not in {"DATABASE_URL", "BACKEND_ENVIRONMENT", "BACKEND_ENABLE_DOCS"}
    }
    env["PYTHONPATH"] = str(BACKEND_ROOT)

    result = subprocess.run(
        [sys.executable, "-c", "from app.main import create_app; create_app()"],
        cwd=BACKEND_ROOT,
        env=env,
        capture_output=True,
        text=True,
        timeout=120,
    )

    assert result.returncode != 0
    assert "database_url_missing" in result.stderr
