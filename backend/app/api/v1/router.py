"""Versioned read-only router.

No business endpoint is declared yet, on purpose. ``docs/READ_ONLY_API_CONTRACT_PROPOSAL_v1_2026-12-20.md``
is a proposal, and ``docs/HOSSEINI_EXECUTION_PLAN_v1.3.md`` requires approved
domain decisions (stage 0) and a reviewed contract before read projections are
implemented. Write endpoints remain forbidden until the idempotency stage passes.

Routes added here must be ``GET`` only for this phase, must authorize on the
server for every record, and must never turn an unknown value into zero, false,
absent or verified.
"""

from __future__ import annotations

from fastapi import APIRouter

api_v1_router = APIRouter()
