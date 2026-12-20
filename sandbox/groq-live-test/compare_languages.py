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
MAX_API_CALLS=16
TIMEOUT_SECONDS=40
MIN_INTERVAL=2.0
MAX_RETRY_WAIT=90.0
RESULT_PATH=Path("groq-language-comparison-results.json")
LAST_REQUEST_AT=0.0

SYSTEM_PROMPT="""You are a real-estate intent-to-tool parser. The user request may be in Persian or English. Invoke exactly one appropriate read-only function; do not answer in prose. Map property types and locations to canonical Persian database values: office=اداری, commercial=تجاری, Vanak=ونک, Jordan=جردن, Sara=سارا; property number 101=PR-101. Transaction must be sale or rent. Convert number words accurately: one hundred thirty is 130; صد و سی is 130. Do not invent fields that are not requested. This benchmark evaluates tool arguments, not the final natural-language answer."""

# Deliberately small, field-scoped alias map. This is a deterministic adapter
# for known spellings, not transliteration or fuzzy matching.
CANONICAL_ALIASES = {
    "location": {
        "وانک": "ونک",
        "vanak": "ونک",
        "jordan": "جردن",
    },
    "name": {
        "sara": "سارا",
    },
}

TOOLS=[
 {"type":"function","function":{"name":"search_properties","description":"Search synthetic property listings using filters.","parameters":{"type":"object","properties":{"type":{"type":"string"},"location":{"type":"string"},"area_min":{"type":"number"},"area_max":{"type":"number"},"transaction":{"type":"string","enum":["sale","rent"]},"parking_required":{"type":"boolean"}},"additionalProperties":False}}},
 {"type":"function","function":{"name":"search_people","description":"Search synthetic people by name.","parameters":{"type":"object","properties":{"name":{"type":"string"}},"required":["name"],"additionalProperties":False}}},
 {"type":"function","function":{"name":"calculate_price","description":"Calculate a synthetic property's price per square meter.","parameters":{"type":"object","properties":{"property_id":{"type":"string"},"calculation":{"type":"string","enum":["price_per_sqm","deposit_and_rent_separately"]}},"required":["property_id","calculation"],"additionalProperties":False}}}
]
PAIRS=[
 {"pair":"range_words","fa":{"id":"FA01","prompt":"یک دفتر اداری در ونک برای خرید، متراژ صد تا صد و سی متر پیدا کن.","tool":"search_properties","expected":{"type":"اداری","location":"ونک","area_min":100,"area_max":130,"transaction":"sale"}},"en":{"id":"EN01","prompt":"Find an office for sale in Vanak with an area between one hundred and one hundred thirty square meters.","tool":"search_properties","expected":{"type":"اداری","location":"ونک","area_min":100,"area_max":130,"transaction":"sale"}}},
 {"pair":"parking_filter","fa":{"id":"FA02","prompt":"فایل تجاری اجاره‌ای در جردن می‌خواهم که پارکینگ آن حتماً موجود باشد.","tool":"search_properties","expected":{"type":"تجاری","location":"جردن","transaction":"rent","parking_required":True}},"en":{"id":"EN02","prompt":"Find a commercial property for rent in Jordan where parking is definitely available.","tool":"search_properties","expected":{"type":"تجاری","location":"جردن","transaction":"rent","parking_required":True}}},
 {"pair":"person_lookup","fa":{"id":"FA03","prompt":"پرونده مشتری به نام سارا را پیدا کن.","tool":"search_people","expected":{"name":"سارا"}},"en":{"id":"EN03","prompt":"Find the customer record for Sara.","tool":"search_people","expected":{"name":"سارا"}}},
 {"pair":"price_calculation","fa":{"id":"FA04","prompt":"قیمت هر متر مربع ملک ۱۰۱ را محاسبه کن.","tool":"calculate_price","expected":{"property_id":"PR-101","calculation":"price_per_sqm"}},"en":{"id":"EN04","prompt":"Calculate the price per square meter for property PR-101.","tool":"calculate_price","expected":{"property_id":"PR-101","calculation":"price_per_sqm"}}}
]

def normalize_tool_arguments(tool_name: str | None, arguments: dict[str, Any]) -> tuple[dict[str, Any], list[str]]:
    """Apply only exact, allowlisted aliases to the relevant argument fields."""
    normalized = dict(arguments)
    applied = []
    relevant = {"search_properties": ("location",), "search_people": ("name",)}.get(tool_name, ())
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
   if exc.code!=429 and not 500<=exc.code<=599: raise RuntimeError(f"http_{exc.code}") from None
   wait=retry_wait(exc.headers)
   if wait>MAX_RETRY_WAIT or attempt==1: raise RuntimeError(f"http_{exc.code}") from None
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
 errors=[]
 for field,value in expected.items():
  actual=args.get(field)
  if field=="name" and isinstance(actual,str) and isinstance(value,str):
   if value not in actual: errors.append(f"argument_mismatch:{field}")
  elif actual!=value: errors.append(f"argument_mismatch:{field}")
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
 counter=[0]; retries=[0]; results=[]
 for pair in PAIRS:
  results.append({"pair":pair["pair"],"fa":evaluate(pair["fa"],key,counter,retries),"en":evaluate(pair["en"],key,counter,retries)})
 fa=sum(p["fa"]["passed"] for p in results); en=sum(p["en"]["passed"] for p in results)
 fa_raw=sum(p["fa"]["raw_passed"] for p in results); en_raw=sum(p["en"]["raw_passed"] for p in results)
 both=sum(p["fa"]["passed"] and p["en"]["passed"] for p in results)
 both_raw=sum(p["fa"]["raw_passed"] and p["en"]["raw_passed"] for p in results)
 report={"provider":"Groq","model":MODEL,"synthetic_only":True,"purpose":"exploratory paired prompt-language comparison; raw and canonicalized tool parsing","normalization_policy":"exact field-scoped allowlist; raw model arguments retained for audit","api_calls":counter[0],"api_call_cap":MAX_API_CALLS,"retries":retries[0],"pairs":len(results),"persian_raw_passed":fa_raw,"english_raw_passed":en_raw,"pairs_both_raw_passed":both_raw,"persian_passed":fa,"english_passed":en,"pairs_both_passed":both,"results":results}
 RESULT_PATH.write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding="utf-8")
 lines=["## HOSSEINI AI — paired Persian/English tool-parsing comparison","",f"- Model: {MODEL}",f"- API calls: {counter[0]}/{MAX_API_CALLS}",f"- Retries: {retries[0]}",f"- Raw Persian: **{fa_raw}/{len(results)}**",f"- Raw English: **{en_raw}/{len(results)}**",f"- Raw pairs where both passed: **{both_raw}/{len(results)}**",f"- After exact alias normalization — Persian: **{fa}/{len(results)}**",f"- After exact alias normalization — English: **{en}/{len(results)}**",f"- Normalized pairs where both passed: **{both}/{len(results)}**","","| Pair | Persian raw → normalized | English raw → normalized |","|---|---:|---:|"]
 for p in results:
  lines.append(f"| {p['pair']} | {'PASS' if p['fa']['raw_passed'] else 'FAIL'} → {'PASS' if p['fa']['passed'] else 'FAIL'} | {'PASS' if p['en']['raw_passed'] else 'FAIL'} → {'PASS' if p['en']['passed'] else 'FAIL'} |")
 lines += ["","Normalization is a deterministic, exact, field-scoped alias adapter. Raw model arguments are retained separately; unknown values are not guessed or transliterated.","","This small synthetic comparison is exploratory, not statistically conclusive. It measures tool selection and argument parsing only; it does not measure overall language quality or response fluency.","","Full prompts and raw/normalized tool arguments are in the 7-day synthetic artifact. No API key or real customer/property data is included."]
 summary="\n".join(lines); print(summary)
 if os.environ.get("GITHUB_STEP_SUMMARY"):
  with open(os.environ["GITHUB_STEP_SUMMARY"],"a",encoding="utf-8") as f: f.write(summary+"\n")
 return 0 if both==len(PAIRS) else 1

if __name__=="__main__": raise SystemExit(main())
