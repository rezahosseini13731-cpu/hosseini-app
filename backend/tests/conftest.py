"""Shared fixtures for backend tests.

Every test runs against an explicit, disposable PostgreSQL target. No fixture
reads a canonical database path, and no fixture opens a connection: configuration
is validated only.
"""

from __future__ import annotations

from collections.abc import Iterator

import pytest
from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app

TEST_DATABASE_URL = "postgresql+psycopg://hosseini_app:test-only-not-a-secret@127.0.0.1:5432/hosseini_test"
TEST_DATABASE_PASSWORD = "test-only-not-a-secret"


@pytest.fixture()
def settings() -> Settings:
    return Settings(database_url=TEST_DATABASE_URL, environment="test")


@pytest.fixture()
def client(settings: Settings) -> Iterator[TestClient]:
    with TestClient(create_app(settings)) as test_client:
        yield test_client
