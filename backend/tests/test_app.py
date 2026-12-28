"""Application surface: health, error envelope, correlation, docs exposure."""

from __future__ import annotations

from fastapi.testclient import TestClient

import pytest

from app.config import Settings
from app.main import create_app

TEST_DATABASE_PASSWORD = "test-only-not-a-secret"


def test_health_reports_liveness_without_leaking_configuration(client: TestClient) -> None:
    response = client.get("/health")

    assert response.status_code == 200
    body = response.json()
    assert body == {
        "status": "ok",
        "service": "hosseini-api",
        "api_version": "v1",
        "environment": "test",
    }
    assert TEST_DATABASE_PASSWORD not in response.text


def test_every_response_carries_a_request_id(client: TestClient) -> None:
    response = client.get("/health")
    request_id = response.headers["x-request-id"]

    assert request_id.startswith("req_")
    assert len(request_id) == len("req_") + 32


def test_unknown_route_returns_the_error_envelope(client: TestClient) -> None:
    response = client.get("/api/v1/does-not-exist")

    assert response.status_code == 404
    error = response.json()["error"]
    assert error["code"] == "not_found"
    assert error["field_errors"] == []
    assert error["request_id"] == response.headers["x-request-id"]
    assert "Traceback" not in response.text


def test_unsupported_method_returns_the_error_envelope(client: TestClient) -> None:
    response = client.post("/health")

    assert response.status_code == 405
    assert response.json()["error"]["code"] == "method_not_allowed"


def test_unexpected_failure_hides_details(settings: Settings) -> None:
    app = create_app(settings)

    async def explode() -> dict[str, str]:
        raise RuntimeError("super-secret-internal-detail")

    app.add_api_route("/boom", explode)
    client = TestClient(app, raise_server_exceptions=False)
    response = client.get("/boom")

    assert response.status_code == 500
    error = response.json()["error"]
    assert error["code"] == "internal_error"
    assert "super-secret-internal-detail" not in response.text
    assert "Traceback" not in response.text


def test_docs_are_disabled_by_default(client: TestClient) -> None:
    assert client.get("/api/v1/docs").status_code == 404
    assert client.get("/api/v1/openapi.json").status_code == 404
    assert client.get("/api/v1/redoc").status_code == 404


def test_docs_can_be_enabled_explicitly() -> None:
    settings = Settings(
        database_url="postgresql://user:pass@127.0.0.1:5432/hosseini_dev",
        enable_docs=True,
    )
    client = TestClient(create_app(settings))

    assert client.get("/api/v1/docs").status_code == 200
    assert client.get("/api/v1/openapi.json").status_code == 200
    assert client.get("/api/v1/redoc").status_code == 404


@pytest.mark.parametrize(
    "path",
    ["/api/v1", "/api/v1/", "/api/v1/me", "/api/v1/properties"],
)
def test_no_business_endpoint_is_exposed_yet(client: TestClient, path: str) -> None:
    """Read projections require an approved contract; write paths stay closed."""

    response = client.get(path)

    assert response.status_code == 404
    assert response.json()["error"]["code"] == "not_found"
