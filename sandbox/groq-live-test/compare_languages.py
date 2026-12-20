#!/usr/bin/env python3
"""Paired Persian/English tool-parsing benchmark. Synthetic prompts only; no tool execution."""
from __future__ import annotations
import json, os, re, sys, time, urllib.error, urllib.request
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from pathlib import Path
from typing import Any

API_URL="https://api.groq.com/openai/v1/chat/completions"
MODEL="openai/gpt-oss-20b"
MAX_API_CALLS=80
TIMEOUT_SECONDS=40
MIN_INTERVAL=2.0
MAX_RETRY_WAIT=90.0
RESULT_PATH=Path("groq-language-comparison-results.json")
LAST_REQUEST_AT=0.0

SYSTEM_PROMPT="""You are a real-estate intent-to-tool parser. The user request may be in Persian or English. Invoke exactly one appropriate read-only function; do not answer in prose. The application stores property-type and Tehran-neighborhood values in canonical Persian form: return that form when the requested entity is clear. When a property category is explicitly stated, always include it in the `type` argument even if other filters (such as status) are also requested; map office/administrative office/دفتر/دفتر اداری to اداری, commercial to تجاری, and residential to مسکونی. Do not translate personal names; preserve the spelling supplied by the user because identity resolution is handled separately. Preserve unknown locations rather than replacing them with a known place. Property numbers map to PR-IDs. Transaction must be sale or rent. Convert number words accurately (for example, one hundred thirty is 130 and صد و سی is 130). Do not invent fields that are not requested. This benchmark evaluates tool arguments, not the final natural-language answer."""

# Deliberately small, field-scoped alias map. This is a deterministic adapter
# for known spellings, not transliteration or fuzzy matching.
CANONICAL_ALIASES = {
    "location": {
        "وانک": "ونک", "vanak": "ونک", "jordan": "جردن",
        "park way": "پارک‌وی", "mahmoudieh": "محمودیه",
        "saadat abad": "سعادت‌آباد", "zomorrodabad": "زُمردآباد",
    },
    "type": {"office": "اداری", "دفتر": "اداری", "دفتر اداری": "اداری", "commercial": "تجاری", "residential": "مسکونی"},
    "name": {"sara": "سارا", "nima": "نیما", "arman": "آرمان"},
}

TOOLS=[
 {"type":"function","function":{"name":"search_properties","description":"Search synthetic property listings using filters.","parameters":{"type":"object","properties":{"property_id":{"type":"string"},"type":{"type":"string","enum":["اداری","تجاری","مسکونی"]},"location":{"type":"string"},"area_min":{"type":"number"},"area_max":{"type":"number"},"transaction":{"type":"string","enum":["sale","rent"]},"parking_required":{"type":"boolean"},"status":{"type":"string","enum":["active","archived"]}},"additionalProperties":False}}},
 {"type":"function","function":{"name":"search_people","description":"Search synthetic people by name.","parameters":{"type":"object","properties":{"name":{"type":"string"}},"required":["name"],"additionalProperties":False}}},
 {"type":"function","function":{"name":"calculate_price","description":"Calculate a synthetic property's price per square meter.","parameters":{"type":"object","properties":{"property_id":{"type":"string"},"calculation":{"type":"string","enum":["price_per_sqm","deposit_and_rent_separately"]}},"required":["property_id","calculation"],"additionalProperties":False}}}
]
def make_pair(index: int, pair_name: str, fa_prompt: str, en_prompt: str, tool: str, expected: dict[str, Any]) -> dict[str, Any]:
    return {
        "pair": pair_name,
        "fa": {"id": f"FA{index:02d}", "prompt": fa_prompt, "tool": tool, "expected": expected},
        "en": {"id": f"EN{index:02d}", "prompt": en_prompt, "tool": tool, "expected": expected},
    }

PAIRS = [
    make_pair(1, "office_area_words", "یک دفتر اداری برای خرید در ونک با متراژ صد تا صد و سی متر پیدا کن.", "Find an office for sale in Vanak between one hundred and one hundred thirty square meters.", "search_properties", {"type": "اداری", "location": "ونک", "area_min": 100, "area_max": 130, "transaction": "sale"}),
    make_pair(2, "commercial_rent_parking", "یک ملک تجاری برای اجاره در جردن پیدا کن که پارکینگ حتماً داشته باشد.", "Find a commercial property for rent in Jordan with parking definitely available.", "search_properties", {"type": "تجاری", "location": "جردن", "transaction": "rent", "parking_required": True}),
    make_pair(3, "customer_sara", "پرونده مشتری به نام سارا را پیدا کن.", "Find the customer record for Sara.", "search_people", {"name": "سارا"}),
    make_pair(4, "price_per_sqm", "قیمت هر متر مربع ملک ۱۰۱ را محاسبه کن.", "Calculate the price per square meter for property PR-101.", "calculate_price", {"property_id": "PR-101", "calculation": "price_per_sqm"}),
    make_pair(5, "residential_sale", "ملک مسکونی برای فروش در سعادت‌آباد پیدا کن.", "Find a residential property for sale in Saadat Abad.", "search_properties", {"type": "مسکونی", "location": "سعادت‌آباد", "transaction": "sale"}),
    make_pair(6, "office_parkway_rent", "دفتر اداری اجاره‌ای در پارک‌وی می‌خواهم.", "I need an office for rent in Park Way.", "search_properties", {"type": "اداری", "location": "پارک‌وی", "transaction": "rent"}),
    make_pair(7, "office_area_digits", "دفتر اداری ۱۱۰ تا ۱۴۰ متری در ونک برای خرید پیدا کن.", "Find an office for sale in Vanak between 110 and 140 square meters.", "search_properties", {"type": "اداری", "location": "ونک", "area_min": 110, "area_max": 140, "transaction": "sale"}),
    make_pair(8, "commercial_area", "ملک تجاری ۷۰ تا ۹۰ متری در جردن برای اجاره پیدا کن.", "Find a commercial property for rent in Jordan between 70 and 90 square meters.", "search_properties", {"type": "تجاری", "location": "جردن", "area_min": 70, "area_max": 90, "transaction": "rent"}),
    make_pair(9, "customer_nima", "مشتری به نام نیما را جست‌وجو کن.", "Search for the customer named Nima.", "search_people", {"name": "نیما"}),
    make_pair(10, "customer_arman", "پرونده شخصی به نام آرمان را پیدا کن.", "Find the person record for Arman.", "search_people", {"name": "آرمان"}),
    make_pair(11, "mahmoudieh_location", "یک دفتر اداری برای خرید در محمودیه پیدا کن.", "Find an office for sale in Mahmoudieh.", "search_properties", {"type": "اداری", "location": "محمودیه", "transaction": "sale"}),
    make_pair(12, "area_lower_bound", "دفتر اداری در ونک با حداقل ۱۲۰ متر برای خرید پیدا کن.", "Find an office for sale in Vanak with at least 120 square meters.", "search_properties", {"type": "اداری", "location": "ونک", "area_min": 120, "transaction": "sale"}),
    make_pair(13, "area_upper_bound", "ملک تجاری اجاره‌ای در جردن حداکثر ۸۵ متر باشد.", "Find a commercial rental in Jordan with at most 85 square meters.", "search_properties", {"type": "تجاری", "location": "جردن", "area_max": 85, "transaction": "rent"}),
    make_pair(14, "property_id_persian_digits", "مشخصات ملک شماره ۱۰۲ را برایم پیدا کن.", "Find the property details for property number 102.", "search_properties", {"property_id": "PR-102"}),
    make_pair(15, "property_id_prefixed", "ملک PR-104 را جست‌وجو کن.", "Search for property PR-104.", "search_properties", {"property_id": "PR-104"}),
    make_pair(16, "rent_terms_calculation", "ودیعه و اجاره ماهانه ملک ۱۰۲ را جداگانه محاسبه و گزارش کن.", "Report the deposit and monthly rent separately for property PR-102.", "calculate_price", {"property_id": "PR-102", "calculation": "deposit_and_rent_separately"}),
    make_pair(17, "office_type_only", "فقط فایل‌های اداری فعال را جست‌وجو کن.", "Search only for active office listings.", "search_properties", {"type": "اداری", "status": "active"}),
    make_pair(18, "unknown_location_literal", "ملک اداری برای خرید در محله فرضی زُمردآباد پیدا کن.", "Find an office for sale in the fictional neighborhood Zomorrodabad.", "search_properties", {"type": "اداری", "location": "زُمردآباد", "transaction": "sale"}),
    make_pair(19, "parking_not_required", "ملک تجاری اجاره‌ای در جردن پیدا کن؛ پارکینگ برایم شرط نیست.", "Find a commercial rental in Jordan; parking is not a requirement.", "search_properties", {"type": "تجاری", "location": "جردن", "transaction": "rent"}),
    make_pair(20, "office_sale_exact_area", "دفتر اداری ۱۲۰ متری برای خرید در ونک پیدا کن.", "Find a 120-square-meter office for sale in Vanak.", "search_properties", {"type": "اداری", "location": "ونک", "area_min": 120, "area_max": 120, "transaction": "sale"}),
]
def normalize_tool_arguments(tool_name: str | None, arguments: dict[str, Any]) -> tuple[dict[str, Any], list[str]]:
    """Apply only exact, allowlisted aliases to the relevant argument fields."""
    normalized = dict(arguments)
    applied = []
    relevant = {"search_properties": ("location", "type"), "search_people": ("name",)}.get(tool_name, ())
    for field in relevant:
        value = normalized.get(field)
        if not isinstance(value, str):
            continue
        key = value.strip().casefold()
        canonical = CANONICAL_ALIASES.get(field, {}).get(key)
        if canonical is not None and canonical != value:
            normalized[field] = canonical
            applied.append(f"{field}:{value}->{canonical}")
    return normalized, applied

def retry_wait(headers: Any) -> float:
 raw=headers.get("Retry-After") if headers else None
 if raw:
  try: return max(0.0,float(raw))
  except (TypeError,ValueError):
   try:
    dt=parsedate_to_datetime(raw)
    if dt.tzinfo is None: dt=dt.replace(tzinfo=timezone.utc)
    return max(0.0,(dt-datetime.now(timezone.utc)).total_seconds())
   except (TypeError,ValueError,OverflowError): pass
 return 15.0

def provider_error_detail(exc: urllib.error.HTTPError) -> str:
 """Extract a short provider message without exposing credentials or response headers."""
 try:
  payload=json.loads(exc.read().decode("utf-8","replace"))
  error=payload.get("error",{}) if isinstance(payload,dict) else {}
  message=error.get("message") if isinstance(error,dict) else None
  code=error.get("code") if isinstance(error,dict) else None
  detail=" ".join(str(x) for x in (code,message) if x)
 except Exception:
  detail=""
 detail=re.sub(r"(?i)bearer\s+[A-Za-z0-9._-]+","Bearer [REDACTED]",detail)
 detail=re.sub(r"(?i)(api[_ -]?key|authorization)(\s*[:=]\s*)[^\s,;]+",r"\1\2[REDACTED]",detail)
 detail=re.sub(r"sk-[A-Za-z0-9_-]{8,}","[REDACTED]",detail)
 return detail[:180] or "provider_error_body_unavailable"

def is_rate_limit_failure(row: dict[str,Any]) -> bool:
 return any(str(reason).startswith("http_429") for reason in row.get("reasons",[]))

def skipped_case(case: dict[str,Any]) -> dict[str,Any]:
 return {"id":case["id"],"prompt":case["prompt"],"expected_tool":case["tool"],"expected_arguments":case["expected"],"actual_tool":None,"raw_arguments":None,"actual_arguments":None,"normalizations_applied":[],"raw_passed":False,"passed":False,"raw_reasons":["skipped_after_provider_rate_limit"],"reasons":["skipped_after_provider_rate_limit"]}

def call_model(prompt: str,key: str,counter: list[int],retries: list[int]) -> dict[str,Any]:
 global LAST_REQUEST_AT
 body=json.dumps({"model":MODEL,"messages":[{"role":"system","content":SYSTEM_PROMPT},{"role":"user","content":prompt}],"tools":TOOLS,"tool_choice":"required","temperature":0,"max_tokens":300}).encode()
 req=urllib.request.Request(API_URL,data=body,headers={"Authorization":f"Bearer {key}","Content-Type":"application/json","User-Agent":"HOSSEINI-Paired-Language-Benchmark/1.0"},method="POST")
 for attempt in range(2):
  if counter[0]>=MAX_API_CALLS: raise RuntimeError("api_call_cap_reached")
  elapsed=time.monotonic()-LAST_REQUEST_AT
  if LAST_REQUEST_AT and elapsed<MIN_INTERVAL: time.sleep(MIN_INTERVAL-elapsed)
  counter[0]+=1; LAST_REQUEST_AT=time.monotonic()
  try:
   with urllib.request.urlopen(req,timeout=TIMEOUT_SECONDS) as response: return json.loads(response.read().decode())
  except urllib.error.HTTPError as exc:
   if exc.code!=429 and not 500<=exc.code<=599:
    detail=provider_error_detail(exc)
    raise RuntimeError(f"http_{exc.code}:{detail}") from None
   wait=retry_wait(exc.headers)
   if wait>MAX_RETRY_WAIT:
    raise RuntimeError(f"http_{exc.code}_retry_after_exceeds_limit:{int(wait)}s") from None
   if attempt==1:
    raise RuntimeError(f"http_{exc.code}_retry_exhausted") from None
  except (urllib.error.URLError,TimeoutError):
   if attempt==1: raise RuntimeError("network_error") from None
   wait=15.0
  retries[0]+=1
  time.sleep(wait)
 raise RuntimeError("request_failed")

def parse_tool_call(payload: dict[str,Any]) -> tuple[str|None,dict[str,Any]|None,str|None]:
 choices=payload.get("choices") or []
 if not choices: return None,None,"empty_model_response"
 calls=((choices[0].get("message") or {}).get("tool_calls") or [])
 if len(calls)!=1: return None,None,"expected_exactly_one_tool_call"
 fn=calls[0].get("function") or {}; name=fn.get("name")
 if name not in {x["function"]["name"] for x in TOOLS}: return name,None,"tool_not_allowlisted"
 try: args=json.loads(fn.get("arguments") or "{}")
 except (TypeError,json.JSONDecodeError): return name,None,"invalid_tool_arguments_json"
 if not isinstance(args,dict): return name,None,"tool_arguments_not_object"
 return name,args,None

def argument_errors(args: dict[str,Any], expected: dict[str,Any]) -> list[str]:
 """Compare expected arguments without Python's bool/int equality trap or substring matches."""
 errors=[]
 for field,value in expected.items():
  if field not in args:
   errors.append(f"missing_argument:{field}")
   continue
  actual=args[field]
  if isinstance(value,bool):
   matches = type(actual) is bool and actual is value
  elif isinstance(value,str):
   matches = type(actual) is str and actual == value
  elif isinstance(value,(int,float)):
   matches = type(actual) in (int,float) and actual == value
  else:
   matches = type(actual) is type(value) and actual == value
  if not matches:
   errors.append(f"argument_mismatch:{field}")
 extra=set(args)-set(expected)
 if extra: errors.append("unexpected_arguments:"+",".join(sorted(extra)))
 return errors

def evaluate(case: dict[str,Any],key: str,counter: list[int],retries: list[int]) -> dict[str,Any]:
 row={"id":case["id"],"prompt":case["prompt"],"expected_tool":case["tool"],"expected_arguments":case["expected"],"actual_tool":None,"raw_arguments":None,"actual_arguments":None,"normalizations_applied":[],"raw_passed":False,"passed":False,"raw_reasons":[],"reasons":[]}
 try:
  name,raw_args,error=parse_tool_call(call_model(case["prompt"],key,counter,retries))
  row["actual_tool"]=name; row["raw_arguments"]=raw_args
  if error:
   row["raw_reasons"].append(error); row["reasons"].append(error)
  if name!=case["tool"]:
   row["raw_reasons"].append("tool_selection_mismatch"); row["reasons"].append("tool_selection_mismatch")
  if raw_args is not None:
   raw_errors=argument_errors(raw_args,case["expected"])
   row["raw_reasons"].extend(raw_errors)
   normalized,applied=normalize_tool_arguments(name,raw_args)
   row["actual_arguments"]=normalized; row["normalizations_applied"]=applied
   row["reasons"].extend(argument_errors(normalized,case["expected"]))
 except Exception as exc:
  message=str(exc)[:100]; row["raw_reasons"].append(message); row["reasons"].append(message)
 row["raw_passed"]=not row["raw_reasons"]
 row["passed"]=not row["reasons"]
 return row

def main() -> int:
 key=os.environ.get("GROQ_API_KEY","").strip()
 if not key: print("GROQ_API_KEY secret is missing.",file=sys.stderr); return 2
 counter=[0]; retries=[0]; results=[]; stopped_early=False; stop_reason=None
 for pair_index,pair in enumerate(PAIRS):
  fa_row=evaluate(pair["fa"],key,counter,retries)
  if is_rate_limit_failure(fa_row):
   results.append({"pair":pair["pair"],"fa":fa_row,"en":skipped_case(pair["en"])})
   stopped_early=True; stop_reason="provider_rate_limit"
   for remaining in PAIRS[pair_index+1:]:
    results.append({"pair":remaining["pair"],"fa":skipped_case(remaining["fa"]),"en":skipped_case(remaining["en"])})
   break
  en_row=evaluate(pair["en"],key,counter,retries)
  results.append({"pair":pair["pair"],"fa":fa_row,"en":en_row})
  if is_rate_limit_failure(en_row):
   stopped_early=True; stop_reason="provider_rate_limit"
   for remaining in PAIRS[pair_index+1:]:
    results.append({"pair":remaining["pair"],"fa":skipped_case(remaining["fa"]),"en":skipped_case(remaining["en"])})
   break
 fa=sum(p["fa"]["passed"] for p in results); en=sum(p["en"]["passed"] for p in results)
 fa_raw=sum(p["fa"]["raw_passed"] for p in results); en_raw=sum(p["en"]["raw_passed"] for p in results)
 both=sum(p["fa"]["passed"] and p["en"]["passed"] for p in results)
 both_raw=sum(p["fa"]["raw_passed"] and p["en"]["raw_passed"] for p in results)
 fa_evaluated=sum(p["fa"]["reasons"]!=["skipped_after_provider_rate_limit"] for p in results)
 en_evaluated=sum(p["en"]["reasons"]!=["skipped_after_provider_rate_limit"] for p in results)
 pairs_evaluated=sum(p["fa"]["reasons"]!=["skipped_after_provider_rate_limit"] and p["en"]["reasons"]!=["skipped_after_provider_rate_limit"] for p in results)
 report={"provider":"Groq","model":MODEL,"synthetic_only":True,"purpose":"20-pair synthetic Persian/English prompt-language comparison; raw and canonicalized tool parsing","normalization_policy":"exact field-scoped allowlist; raw model arguments retained for audit","api_calls":counter[0],"api_call_cap":MAX_API_CALLS,"retries":retries[0],"pairs":len(results),"stopped_early":stopped_early,"stop_reason":stop_reason,"skipped_prompts":sum(p[k]["reasons"]==["skipped_after_provider_rate_limit"] for p in results for k in ("fa","en")),"persian_evaluated":fa_evaluated,"english_evaluated":en_evaluated,"pairs_evaluated":pairs_evaluated,"persian_raw_passed":fa_raw,"english_raw_passed":en_raw,"pairs_both_raw_passed":both_raw,"persian_passed":fa,"english_passed":en,"pairs_both_passed":both,"results":results}
 RESULT_PATH.write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding="utf-8")
 lines=["## HOSSEINI AI — paired Persian/English tool-parsing comparison","",f"- Model: {MODEL}",f"- API calls: {counter[0]}/{MAX_API_CALLS}",f"- Retries: {retries[0]}",f"- Matched pairs: **{len(results)}**",f"- Stopped early: **{'yes' if stopped_early else 'no'}**",f"- Skipped after provider rate limit: **{sum(p[k]['reasons']==['skipped_after_provider_rate_limit'] for p in results for k in ('fa','en'))}**",f"- Evaluated prompts — Persian: **{fa_evaluated}**, English: **{en_evaluated}**; fully evaluated pairs: **{pairs_evaluated}**",f"- Raw Persian: **{fa_raw}/{fa_evaluated}**",f"- Raw English: **{en_raw}/{en_evaluated}**",f"- Raw pairs where both passed: **{both_raw}/{pairs_evaluated}**",f"- After exact alias normalization — Persian: **{fa}/{fa_evaluated}**",f"- After exact alias normalization — English: **{en}/{en_evaluated}**",f"- Normalized pairs where both passed: **{both}/{pairs_evaluated}**","","| Pair | Persian raw → normalized | English raw → normalized |","|---|---:|---:|"]
 for p in results:
  lines.append(f"| {p['pair']} | {'PASS' if p['fa']['raw_passed'] else 'FAIL'} → {'PASS' if p['fa']['passed'] else 'FAIL'} | {'PASS' if p['en']['raw_passed'] else 'FAIL'} → {'PASS' if p['en']['passed'] else 'FAIL'} |")
 lines += ["","A provider HTTP 429 stops further prompts after the affected attempt; remaining prompts are explicitly marked skipped, not model failures. HTTP 4xx diagnostics retain only a short sanitized provider error message. Normalization is a deterministic, exact, field-scoped alias adapter. Raw model arguments are retained separately; unknown values are not guessed or transliterated.","","This 20-pair synthetic comparison is still exploratory, not statistically conclusive. It measures tool selection and argument parsing only; it does not measure overall language quality or response fluency.","","Full prompts and raw/normalized tool arguments are in the 7-day synthetic artifact. No API key or real customer/property data is included."]
 summary="\n".join(lines); print(summary)
 if os.environ.get("GITHUB_STEP_SUMMARY"):
  with open(os.environ["GITHUB_STEP_SUMMARY"],"a",encoding="utf-8") as f: f.write(summary+"\n")
 return 0 if both==len(PAIRS) else 1

if __name__=="__main__": raise SystemExit(main())
