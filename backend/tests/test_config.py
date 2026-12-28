"""Configuration must fail closed and never target the canonical store.

Maps to stage 1 of ``docs/HOSSEINI_EXECUTION_PLAN_v1.3.md``: explicit DSN for
development/test, no fallback, and canonical targets rejected.
"""

from __future__ import annotations

import pytest

from app.config import ConfigurationError, Settings

TEST_DATABASE_URL = "postgresql+psycopg://hosseini_app:test-only-not-a-secret@127.0.0.1:5432/hosseini_test"
TEST_DATABASE_PASSWORD = "test-only-not-a-secret"


def test_missing_database_url_fails_closed() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings.from_env({})

    assert excinfo.value.code == "database_url_missing"


def test_blank_database_url_fails_closed() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings.from_env({"DATABASE_URL": "   "})

    assert excinfo.value.code == "database_url_missing"


@pytest.mark.parametrize(
    "database_url",
    [
        "sqlite:///./hosseini_ai.db",
        "sqlite:///hosseini_ai.db",
        "sqlite+pysqlite:///:memory:",
        "postgresql://user:pass@localhost:5432/app?note=sqlite",
    ],
)
def test_sqlite_targets_are_rejected(database_url: str) -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url=database_url)

    assert excinfo.value.code in {
        "database_url_sqlite_forbidden",
        "database_url_scheme_not_allowed",
    }


@pytest.mark.parametrize(
    "database_url",
    [
        "postgresql://user:pass@localhost:5432/hosseini_ai.db",
        "postgresql://user:pass@localhost:5432/backup?source=/data/hosseini_ai.db.backup",
        "postgresql://user:pass@localhost:5432/app_HOSSEINI_AI.BACKUP",
    ],
)
def test_canonical_store_and_backups_are_rejected(database_url: str) -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url=database_url)

    assert excinfo.value.code == "database_url_canonical_target_forbidden"


def test_non_postgres_scheme_is_rejected() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url="mysql://user:pass@localhost:3306/app")

    assert excinfo.value.code == "database_url_scheme_not_allowed"


def test_host_is_required() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url="postgresql:///app")

    assert excinfo.value.code == "database_url_host_missing"


def test_database_name_is_required() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url="postgresql://user:pass@localhost:5432/")

    assert excinfo.value.code == "database_url_database_missing"


def test_explicit_postgres_target_is_accepted() -> None:
    settings = Settings.from_env(
        {
            "DATABASE_URL": TEST_DATABASE_URL,
            "BACKEND_ENVIRONMENT": "test",
        }
    )

    assert settings.environment == "test"
    assert settings.api_prefix == "/api/v1"
    assert settings.enable_docs is False


def test_credentials_are_not_rendered() -> None:
    settings = Settings(database_url=TEST_DATABASE_URL)

    assert TEST_DATABASE_PASSWORD not in repr(settings)
    assert TEST_DATABASE_PASSWORD not in str(settings)
    assert TEST_DATABASE_PASSWORD not in settings.safe_database_target()
    assert settings.safe_database_target() == "postgresql+psycopg://127.0.0.1:5432/hosseini_test"


def test_unknown_environment_is_rejected() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url=TEST_DATABASE_URL, environment="qa")

    assert excinfo.value.code == "environment_not_allowed"


def test_invalid_boolean_is_rejected() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings.from_env({"DATABASE_URL": TEST_DATABASE_URL, "BACKEND_ENABLE_DOCS": "maybe"})

    assert excinfo.value.code == "environment_invalid_boolean"


def test_malformed_api_prefix_is_rejected() -> None:
    with pytest.raises(ConfigurationError) as excinfo:
        Settings(database_url=TEST_DATABASE_URL, api_prefix="api/v1/")

    assert excinfo.value.code == "api_prefix_invalid"
