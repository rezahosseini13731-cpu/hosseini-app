"""Explicit environment configuration for the HOSSEINI backend.

Stage 1 of ``docs/HOSSEINI_EXECUTION_PLAN_v1.3.md`` requires an isolated,
reproducible development/test environment that cannot fall back to the
canonical database. This module therefore:

* requires an explicit ``DATABASE_URL`` — there is no default and no implicit
  local database;
* accepts PostgreSQL targets only;
* refuses any target that looks like a canonical database file or backup;
* never renders credentials through ``repr``/``str``.

Nothing here opens a connection. Configuration is validated, not used.
"""

from __future__ import annotations

import os
from collections.abc import Mapping
from dataclasses import dataclass, field
from urllib.parse import urlsplit

DEFAULT_API_PREFIX = "/api/v1"

#: Filenames/fragments that identify the canonical data store or its backup.
#: Per ``AGENTS.md`` and the execution plan, these must stay unreachable from
#: development, test and CI configuration.
CANONICAL_TARGET_MARKERS: tuple[str, ...] = (
    "hosseini_ai.db",
    "hosseini-ai.db",
    "hosseini_ai_backup",
    "hosseini_ai.backup",
    "hosseini_ai.bak",
    ".db.backup",
    ".db.bak",
)

#: PostgreSQL schemes only. Any SQLite/file target is rejected outright instead
#: of being coerced into a path inside the repository.
ALLOWED_DATABASE_SCHEMES: tuple[str, ...] = ("postgresql", "postgres")

ALLOWED_ENVIRONMENTS: tuple[str, ...] = (
    "development",
    "test",
    "staging",
    "production",
)

_TRUE_VALUES = frozenset({"1", "true", "yes", "on"})
_FALSE_VALUES = frozenset({"0", "false", "no", "off"})


class ConfigurationError(RuntimeError):
    """Raised when the environment is not safe to start with.

    The message is meant for operators and never contains credentials: it
    carries a machine-readable ``code`` and a short explanation.
    """

    def __init__(self, code: str, message: str) -> None:
        super().__init__(f"{code}: {message}")
        self.code = code
        self.message = message


def _reject(code: str, message: str) -> None:
    raise ConfigurationError(code, message)


def _validate_database_url(value: str) -> None:
    """Reject anything that is not an unambiguously isolated PostgreSQL target."""

    if not value.strip():
        _reject("database_url_missing", "DATABASE_URL must not be empty.")

    lowered = value.strip().lower()

    if "sqlite" in lowered:
        _reject(
            "database_url_sqlite_forbidden",
            "SQLite is not an allowed backend target; use an explicit PostgreSQL "
            "development or test database.",
        )

    parts = urlsplit(value.strip())
    scheme = parts.scheme.lower()

    if not any(scheme == allowed or scheme.startswith(f"{allowed}+") for allowed in ALLOWED_DATABASE_SCHEMES):
        _reject(
            "database_url_scheme_not_allowed",
            "DATABASE_URL must use a PostgreSQL scheme "
            f"({', '.join(ALLOWED_DATABASE_SCHEMES)}), got {scheme or 'no scheme'!r}.",
        )

    for marker in CANONICAL_TARGET_MARKERS:
        if marker in lowered:
            _reject(
                "database_url_canonical_target_forbidden",
                "DATABASE_URL points at the canonical data store or its backup, "
                "which development, test and CI must never reach.",
            )

    if not parts.hostname:
        _reject("database_url_host_missing", "DATABASE_URL must name an explicit host.")

    if not parts.path.strip("/"):
        _reject("database_url_database_missing", "DATABASE_URL must name a database.")


def _parse_bool(raw: str, variable: str) -> bool:
    normalized = raw.strip().lower()
    if normalized in _TRUE_VALUES:
        return True
    if normalized in _FALSE_VALUES:
        return False
    _reject(
        "environment_invalid_boolean",
        f"{variable} must be one of true/false, got {raw!r}.",
    )
    raise AssertionError("unreachable")


@dataclass(frozen=True)
class Settings:
    """Validated runtime configuration.

    ``database_url`` is excluded from ``repr`` so accident logging cannot leak
    credentials; use :meth:`safe_database_target` for diagnostics.
    """

    database_url: str = field(repr=False)
    environment: str = "development"
    api_prefix: str = DEFAULT_API_PREFIX
    enable_docs: bool = False

    def __post_init__(self) -> None:
        if not isinstance(self.database_url, str):
            _reject("database_url_missing", "DATABASE_URL must be a string.")
        _validate_database_url(self.database_url)

        if self.environment not in ALLOWED_ENVIRONMENTS:
            _reject(
                "environment_not_allowed",
                f"BACKEND_ENVIRONMENT must be one of {', '.join(ALLOWED_ENVIRONMENTS)}.",
            )

        if not self.api_prefix.startswith("/") or self.api_prefix.endswith("/"):
            _reject(
                "api_prefix_invalid",
                "BACKEND_API_PREFIX must start with '/' and must not end with '/'.",
            )

    @classmethod
    def from_env(cls, env: Mapping[str, str] | None = None) -> "Settings":
        """Build settings from an explicit environment mapping.

        A missing ``DATABASE_URL`` is a hard failure: the process refuses to
        start rather than inventing a local database.
        """

        source = os.environ if env is None else env
        database_url = source.get("DATABASE_URL", "")
        if not database_url.strip():
            _reject(
                "database_url_missing",
                "DATABASE_URL is required and has no default; set it to an "
                "explicit development or test PostgreSQL target.",
            )

        api_prefix = source.get("BACKEND_API_PREFIX", DEFAULT_API_PREFIX)
        raw_docs = source.get("BACKEND_ENABLE_DOCS", "false")

        return cls(
            database_url=database_url,
            environment=source.get("BACKEND_ENVIRONMENT", "development"),
            api_prefix=api_prefix,
            enable_docs=_parse_bool(raw_docs, "BACKEND_ENABLE_DOCS"),
        )

    def safe_database_target(self) -> str:
        """Return a log-safe description of the target: no user, no password."""

        parts = urlsplit(self.database_url)
        host = parts.hostname or ""
        port = f":{parts.port}" if parts.port else ""
        database = parts.path.lstrip("/")
        return f"{parts.scheme}://{host}{port}/{database}"
