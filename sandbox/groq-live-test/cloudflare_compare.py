"""Cloudflare Workers AI paired Persian/English tool-parsing benchmark.
Synthetic prompts only. No tools are executed and no database is accessed.
"""
from __future__ import annotations

import json
import os
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

from compare_languages import PAIRS, TOOLS, SYSTEM_PROMPT, normalize_tool_arguments as base_normalize_tool_arguments, argument_errors as base_argument_errors

MODEL = "@cf/zai-org/glm-4.7-flash"
API_URL = "https://api.cloudflare.com/client/v4/accounts/{account_id}/ai/v1/chat/completions"
MAX_API_CALLS = len(PAIRS) * 2
MIN_INTERVAL_SECONDS = 3.2
TIMEOUT_SECONDS = 60
RESULT_PATH = Path("cloudflare-language-comparison-results.json")
LAST_REQUEST_AT = 0.0


def sanitize_error(raw: str) -> str:
    text = raw[:1200]
    text = re.sub(r"(?i)(authorization\s*[:=]\s*bearer\s+)\S+", r"\1[REDACTED]", text)
    text = re.sub(r"(?i)(api[_ -]?token|token|secret|account[_ -]?id)(\s*[:=]\s*)\S+", r"\1\2[REDACTED]", text)
    text = re.sub(r"(?i)cf[a-z0-9_]{20,}", "[REDACTED]", text)
    return text[:240]



def normalize_tool_arguments(tool_name: str | None, arguments: dict[str, Any]) -> tuple[dict[str, Any], list[str]]:
    """Apply deterministic application-side canonicalization, preserving raw model output separately."""
    normalized, applied = base_normalize_tool_arguments(tool_name, arguments)
    # Property identifiers have the same PR-{number} contract in both
    # property search and price calculation tools.
    if tool_name in {"search_properties", "calculate_price"}:
        property_id = normalized.get("property_id")
        if isinstance(property_id, str):
            digits = property_id.translate(str.maketrans("۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩", "01234567890123456789"))
            if digits.isdecimal():
                canonical = f"PR-{int(digits)}"
                if canonical != property_id:
                    normalized["property_id"] = canonical
                    applied.append(f"property_id:{property_id}->{canonical}")
    if tool_name == "search_properties":
        location = normalized.get("location")
        if isinstance(location, str):
            plain = "".join(ch for ch in unicodedata.normalize("NFD", location) if unicodedata.category(ch) != "Mn")
            plain = unicodedata.normalize("NFC", plain)
            if plain != location:
                normalized["location"] = plain
                applied.append("location:diacritics_normalized")
        # False means "do not require parking", equivalent to omitting this optional filter.
        if normalized.get("parking_required") is False:
            normalized.pop("parking_required")
            applied.append("parking_required:false->omitted")
    return normalized, applied


def normalized_argument_errors(arguments: dict[str, Any], expected: dict[str, Any]) -> list[str]:
    """Compare after documented deterministic normalization, including Persian diacritics."""
    expected_normalized = dict(expected)
    if isinstance(expected_normalized.get("location"), str):
        expected_normalized["location"] = "".join(
            ch for ch in unicodedata.normalize("NFD", expected_normalized["location"])
            if unicodedata.category(ch) != "Mn"
        )
        expected_normalized["location"] = unicodedata.normalize("NFC", expected_normalized["location"])
    return base_argument_errors(arguments, expected_normalized)


def call_model(prompt: str, token: str, account_id: str, counter: list[int]) -> dict[str, Any]:
    global LAST_REQUEST_AT
    delay = MIN_INTERVAL_SECONDS - (time.monotonic() - LAST_REQUEST_AT)
    if LAST_REQUEST_AT and delay > 0:
        time.sleep(delay)
    body = {
        "model": MODEL,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": prompt},
        ],
        "tools": TOOLS,
        "tool_choice": "required",
        "parallel_tool_calls": False,
        "temperature": 0,
        "max_completion_tokens": 700,
    }
    request = urllib.request.Request(
        API_URL.format(account_id=account_id),
        data=json.dumps(body, ensure_ascii=False).encode("utf-8"),
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
            "User-Agent": "HOSSEINI-Synthetic-Benchmark/1.0",
        },
        method="POST",
    )
    counter[0] += 1
    LAST_REQUEST_AT = time.monotonic()
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT_SECONDS) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        detail = sanitize_error(exc.read().decode("utf-8", errors="replace"))
        raise RuntimeError(f"http_{exc.code}:{detail}") from None
    except (urllib.error.URLError, TimeoutError) as exc:
        raise RuntimeError(f"network_error:{type(exc).__name__}") from None

    choices = payload.get("choices") or []
    if not choices:
        raise RuntimeError("invalid_response:no_choices")
    message = choices[0].get("message") or {}
    calls = message.get("tool_calls") or []
    if len(calls) != 1:
        raise RuntimeError(f"invalid_tool_call_count:{len(calls)}")
    function = calls[0].get("function") or {}
    name = function.get("name")
    raw_args = function.get("arguments")
    if isinstance(raw_args, str):
        try:
            raw_args = json.loads(raw_args)
        except json.JSONDecodeError:
            raise RuntimeError("invalid_tool_arguments_json") from None
    if not isinstance(raw_args, dict):
        raise RuntimeError("invalid_tool_arguments_type")
    return {"name": name, "arguments": raw_args}


def skipped_case(case: dict[str, Any]) -> dict[str, Any]:
    return {
        "id": case["id"], "expected_tool": case["tool"], "expected_arguments": case["expected"],
        "actual_tool": None, "raw_arguments": None, "actual_arguments": None,
        "raw_passed": False, "passed": False,
        "raw_reasons": ["skipped_after_provider_error"], "reasons": ["skipped_after_provider_error"],
        "skipped": True,
    }


def evaluate(case: dict[str, Any], token: str, account_id: str, counter: list[int]) -> dict[str, Any]:
    row = {
        "id": case["id"], "expected_tool": case["tool"], "expected_arguments": case["expected"],
        "actual_tool": None, "raw_arguments": None, "actual_arguments": None,
        "normalizations_applied": [], "raw_passed": False, "passed": False,
        "raw_reasons": [], "reasons": [], "skipped": False,
    }
    # Catch provider/request failures only. Evaluator programming errors must fail the
    # workflow loudly instead of being misreported as model-quality failures.
    try:
        result = call_model(case["prompt"], token, account_id, counter)
    except RuntimeError as exc:
        message = str(exc)[:260]
        row["raw_reasons"].append(message)
        row["reasons"].append(message)
        return row

    name, raw_args = result["name"], result["arguments"]
    row["actual_tool"] = name
    row["raw_arguments"] = raw_args
    if name != case["tool"]:
        row["raw_reasons"].append("tool_selection_mismatch")
        row["reasons"].append("tool_selection_mismatch")
    raw_errors = base_argument_errors(raw_args, case["expected"])
    row["raw_reasons"].extend(raw_errors)
    normalized, applied = normalize_tool_arguments(name, raw_args)
    row["actual_arguments"] = normalized
    row["normalizations_applied"] = applied
    row["reasons"].extend(normalized_argument_errors(normalized, case["expected"]))
    row["raw_passed"] = not row["raw_reasons"]
    row["passed"] = not row["reasons"]
    return row


def main() -> int:
    token = os.environ.get("CLOUDFLARE_API_TOKEN", "").strip()
    account_id = os.environ.get("CLOUDFLARE_ACCOUNT_ID", "").strip()
    if not token or not account_id:
        print("Required Cloudflare repository secrets are missing.", file=sys.stderr)
        return 2

    counter = [0]
    results = []
    stopped_early = False
    stop_reason = None
    for pair_index, pair in enumerate(PAIRS):
        fa_row = evaluate(pair["fa"], token, account_id, counter)
        results.append({"pair": pair["pair"], "fa": fa_row, "en": None})
        if any(re.match(r"http_4\d\d", reason) for reason in fa_row["reasons"]):
            results[-1]["en"] = skipped_case(pair["en"])
            stopped_early = True
            stop_reason = "provider_http_4xx_error"
            for remaining in PAIRS[pair_index + 1:]:
                results.append({"pair": remaining["pair"], "fa": skipped_case(remaining["fa"]), "en": skipped_case(remaining["en"])})
            break
        en_row = evaluate(pair["en"], token, account_id, counter)
        results[-1]["en"] = en_row
        if any(re.match(r"http_4\d\d", reason) for reason in en_row["reasons"]):
            stopped_early = True
            stop_reason = "provider_http_4xx_error"
            for remaining in PAIRS[pair_index + 1:]:
                results.append({"pair": remaining["pair"], "fa": skipped_case(remaining["fa"]), "en": skipped_case(remaining["en"])})
            break

    evaluated_fa = [p["fa"] for p in results if not p["fa"]["skipped"]]
    evaluated_en = [p["en"] for p in results if p["en"] and not p["en"]["skipped"]]
    evaluated_pairs = [p for p in results if not p["fa"]["skipped"] and p["en"] and not p["en"]["skipped"]]
    report = {
        "provider": "Cloudflare Workers AI", "model": MODEL, "synthetic_only": True,
        "purpose": "20-pair synthetic Persian/English tool parsing; no tool execution",
        "api_calls": counter[0], "api_call_cap": MAX_API_CALLS,
        "pairs_total": len(PAIRS), "pairs_reported": len(results),
        "persian_evaluated": len(evaluated_fa), "english_evaluated": len(evaluated_en),
        "pairs_fully_evaluated": len(evaluated_pairs),
        "persian_raw_passed": sum(x["raw_passed"] for x in evaluated_fa),
        "english_raw_passed": sum(x["raw_passed"] for x in evaluated_en),
        "persian_normalized_passed": sum(x["passed"] for x in evaluated_fa),
        "english_normalized_passed": sum(x["passed"] for x in evaluated_en),
        "pairs_both_normalized_passed": sum(p["fa"]["passed"] and p["en"]["passed"] for p in evaluated_pairs),
        "benchmark_complete": len(evaluated_pairs) == len(PAIRS),
        "model_failures": sum(not x["passed"] for x in evaluated_fa + evaluated_en),
        "stopped_early": stopped_early, "stop_reason": stop_reason, "results": results,
    }
    RESULT_PATH.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({k: v for k, v in report.items() if k != "results"}, ensure_ascii=False, indent=2))
    for pair in results:
        print(f'{pair["pair"]}: FA={"SKIP" if pair["fa"]["skipped"] else ("PASS" if pair["fa"]["passed"] else "FAIL")} / EN={"SKIP" if pair["en"]["skipped"] else ("PASS" if pair["en"]["passed"] else "FAIL")}')
    # A completed benchmark is a successful test run even when the model misses cases.
    # Model accuracy is reported as data; only an incomplete/provider-failed run exits non-zero.
    return 0 if report["benchmark_complete"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
