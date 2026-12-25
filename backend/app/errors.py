"""Consistent error envelope for every API response that fails.

Shape follows section 7 of ``docs/READ_ONLY_API_CONTRACT_PROPOSAL_v1_2026-12-20.md``.
That document is a PROPOSAL: the exact code catalogue, the ``field_errors``
item format and the 403-versus-404 concealment policy remain OPEN pending
security review. Two constraints are already binding regardless:

* a response must never expose stack traces, internal identifiers or secrets;
* a response must not reveal whether a record the principal cannot access exists.

Handlers therefore emit fixed, generic messages instead of echoing exception
details to the caller.
"""

from __future__ import annotations

import logging
from typing import Any

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

logger = logging.getLogger(__name__)

STATUS_CODES: dict[int, str] = {
    400: "bad_request",
    401: "unauthenticated",
    403: "forbidden",
    404: "not_found",
    405: "method_not_allowed",
    409: "conflict",
    422: "validation_error",
    429: "rate_limited",
    500: "internal_error",
    503: "service_unavailable",
}

STATUS_MESSAGES: dict[int, str] = {
    400: "The request could not be processed.",
    401: "Authentication is required.",
    403: "The request is not permitted.",
    404: "The requested resource is not available.",
    405: "The method is not allowed for this resource.",
    409: "The request conflicts with the current state.",
    422: "The request could not be validated.",
    429: "Too many requests.",
    500: "The request could not be completed.",
    503: "The service is temporarily unavailable.",
}

GENERIC_MESSAGE = "The request could not be processed."


def request_id_for(request: Request) -> str:
    """Read the per-request identifier, tolerating middleware-less callers."""

    return getattr(request.state, "request_id", "req_unknown")


def error_payload(
    *,
    code: str,
    message: str,
    request_id: str,
    field_errors: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    return {
        "error": {
            "code": code,
            "message": message,
            "field_errors": list(field_errors or []),
            "request_id": request_id,
        }
    }


def error_response(
    *,
    status_code: int,
    code: str,
    message: str,
    request_id: str,
    field_errors: list[dict[str, Any]] | None = None,
) -> JSONResponse:
    return JSONResponse(
        status_code=status_code,
        content=error_payload(
            code=code,
            message=message,
            request_id=request_id,
            field_errors=field_errors,
        ),
    )


def _field_errors(exc: RequestValidationError) -> list[dict[str, Any]]:
    """Flatten validation errors without echoing submitted values."""

    collected: list[dict[str, Any]] = []
    for error in exc.errors():
        location = ".".join(str(part) for part in error.get("loc", ()))
        collected.append(
            {
                "field": location or "body",
                "code": str(error.get("type", "invalid")),
                "message": str(error.get("msg", "Invalid value.")),
            }
        )
    return collected


def install_error_handlers(app: FastAPI) -> None:
    """Register the envelope handlers on an application instance."""

    @app.exception_handler(StarletteHTTPException)
    async def handle_http_exception(request: Request, exc: StarletteHTTPException) -> JSONResponse:
        status_code = exc.status_code
        return error_response(
            status_code=status_code,
            code=STATUS_CODES.get(status_code, "http_error"),
            message=STATUS_MESSAGES.get(status_code, GENERIC_MESSAGE),
            request_id=request_id_for(request),
        )

    @app.exception_handler(RequestValidationError)
    async def handle_validation_error(request: Request, exc: RequestValidationError) -> JSONResponse:
        return error_response(
            status_code=422,
            code="validation_error",
            message=STATUS_MESSAGES[422],
            request_id=request_id_for(request),
            field_errors=_field_errors(exc),
        )

    @app.exception_handler(Exception)
    async def handle_unexpected_error(request: Request, exc: Exception) -> JSONResponse:
        request_id = request_id_for(request)
        logger.error(
            "unhandled error while serving request",
            extra={"request_id": request_id, "path": request.url.path},
            exc_info=exc,
        )
        return error_response(
            status_code=500,
            code="internal_error",
            message=STATUS_MESSAGES[500],
            request_id=request_id,
        )
