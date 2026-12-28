"""Application factory for the HOSSEINI backend.

Scope of this skeleton (execution plan v1.3, stage 1):

* build an application object with no database connection, no ORM model, no
  migration and no business endpoint;
* fail closed when configuration is missing or points at the canonical store;
* provide the versioned namespace, request correlation and the error envelope
  so later stages add routes instead of rebuilding infrastructure.

Run it with the factory flag so configuration is validated at startup:

    uvicorn app.main:create_app --factory
"""

from __future__ import annotations

from fastapi import FastAPI

from .api.v1.router import api_v1_router
from .config import Settings
from .errors import install_error_handlers
from .middleware import RequestIdMiddleware

SERVICE_NAME = "hosseini-api"
API_VERSION = "v1"
APP_VERSION = "0.1.0"


def create_app(settings: Settings | None = None) -> FastAPI:
    """Build the application.

    ``settings`` is injected by tests and by future tooling; when omitted it is
    loaded from the environment, so a missing or canonical-pointing
    ``DATABASE_URL`` stops the process instead of falling back to a local file.
    """

    resolved = settings if settings is not None else Settings.from_env()

    app = FastAPI(
        title="HOSSEINI REAL ESTATE API",
        version=APP_VERSION,
        docs_url=f"{resolved.api_prefix}/docs" if resolved.enable_docs else None,
        redoc_url=None,
        openapi_url=f"{resolved.api_prefix}/openapi.json" if resolved.enable_docs else None,
    )
    app.state.settings = resolved

    app.add_middleware(RequestIdMiddleware)
    install_error_handlers(app)
    app.include_router(api_v1_router, prefix=resolved.api_prefix)

    @app.get("/health", tags=["ops"])
    def health() -> dict[str, str]:
        """Liveness only: no database probe, no configuration echo."""

        return {
            "status": "ok",
            "service": SERVICE_NAME,
            "api_version": API_VERSION,
            "environment": resolved.environment,
        }

    return app
