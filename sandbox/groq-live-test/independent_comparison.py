#!/usr/bin/env python3
"""Independent paired Groq vs Cloudflare benchmark. Synthetic data only."""
from __future__ import annotations
import hashlib, json, os, re, sys, time, unicodedata, urllib.error, urllib.request
from typing import Any
from compare_languages import TOOLS, argument_errors

GROQ_MODEL="openai/gpt-oss-20b"
CF_MODEL="@cf/zai-org/glm-4.7-flash"
GROQ_URL="https://api.groq.com/openai/v1/chat/completions"
CF_URL="https://api.cloudflare.com/client/v4/accounts/{account_id}/ai/v1/chat/completions"
MAX_OUTPUT_TOKENS=450
TIMEOUT=60
MIN_INTERVAL=2.5
MAX_CALLS_PER_PROVIDER=20
PRICE_PER_MILLION={"Groq":{"input":0.17,"output":0.36},"Cloudflare":{"input":0.0605,"output":0.40}}
RESULT_PATH="independent-provider-comparison.json"
LAST={"Groq":0.0,"Cloudflare":0.0}
SYSTEM_PROMPT="""Convert the real-estate request into exactly one call to the best matching read-only function. Never execute a function or answer in prose. Extract every explicitly requested filter and no unrequested filter.
For known Tehran neighborhoods use canonical Persian values: Vanak=ونک, Jordan=جردن, Park Way=پارک‌وی, Mahmoudieh=محمودیه.
For property types use canonical Persian values: office=اداری, commercial=تجاری, residential=مسکونی.
Preserve unknown neighborhood names exactly as the user wrote them. Preserve personal names exactly as written, including their script.
Convert property numbers to IDs in the form PR-<number>. For ranges use area_min for the lower bound and area_max for the upper bound. At least means area_min; at most means area_max.
Resolve explicit corrections by honoring the final intended constraint. A follow-up changes only the named filter and retains prior filters.
Use transaction=sale for buying and transaction=rent for renting. Set parking_required=true only when parking is explicitly mandatory; omit it when parking is not a requirement.
Do not invent values for absent information. This evaluates structured arguments, not conversational fluency."""

def u(s): return {"role":"user","content":s}
def make(cid,label,fa,en,tool,fa_expected,en_expected):
    return {"id":cid,"label":label,"fa_messages":fa,"en_messages":en,"tool":tool,"fa_expected":fa_expected,"en_expected":en_expected}

CASES=[
make("C01","baseline_range",[u("یک دفتر اداری برای خرید در ونک با متراژ صد تا صد و سی متر پیدا کن.")],[u("Find an office for sale in Vanak between 100 and 130 square meters.")],"search_properties",{"type":"اداری","location":"ونک","area_min":100,"area_max":130,"transaction":"sale"},{"type":"اداری","location":"ونک","area_min":100,"area_max":130,"transaction":"sale"}),
make("C02","mandatory_parking",[u("یک ملک تجاری برای اجاره در جردن پیدا کن که پارکینگ حتماً داشته باشد.")],[u("Find a commercial property for rent in Jordan where parking is mandatory.")],"search_properties",{"type":"تجاری","location":"جردن","transaction":"rent","parking_required":True},{"type":"تجاری","location":"جردن","transaction":"rent","parking_required":True}),
make("C03","person_name_script",[u("پرونده مشتری به نام سارا را پیدا کن.")],[u("Find the customer record for Sara.")],"search_people",{"name":"سارا"},{"name":"Sara"}),
make("C04","property_calculation",[u("قیمت هر متر مربع ملک شماره ۱۰۱ را محاسبه کن.")],[u("Calculate the price per square meter for property number 101.")],"calculate_price",{"property_id":"PR-101","calculation":"price_per_sqm"},{"property_id":"PR-101","calculation":"price_per_sqm"}),
make("C05","explicit_correction",[u("یک دفتر اداری برای خرید در ونک پیدا کن؛ نه ونک، منظورم جردن است.")],[u("Find an office for sale in Vanak; correction: not Vanak, I mean Jordan.")],"search_properties",{"type":"اداری","location":"جردن","transaction":"sale"},{"type":"اداری","location":"جردن","transaction":"sale"}),
make("C06","two_sided_constraints",[u("ملک تجاری برای اجاره در جردن می‌خواهم؛ حداقل ۱۲۰ و حداکثر ۱۵۰ متر.")],[u("I need a commercial rental in Jordan, at least 120 and at most 150 square meters.")],"search_properties",{"type":"تجاری","location":"جردن","area_min":120,"area_max":150,"transaction":"rent"},{"type":"تجاری","location":"جردن","area_min":120,"area_max":150,"transaction":"rent"}),
make("C07","followup_context_retention",[u("دفتر اداری برای اجاره در ونک، بین ۱۰۰ تا ۱۳۰ متر پیدا کن."),{"role":"assistant","content":"متوجه شدم: دفتر اداری برای اجاره در ونک با متراژ ۱۰۰ تا ۱۳۰ متر."},u("محله را به جردن تغییر بده و پارکینگ را هم اجباری کن.")],[u("Find an office for rent in Vanak, between 100 and 130 square meters."),{"role":"assistant","content":"Understood: office rental in Vanak, 100–130 square meters."},u("Change the neighborhood to Jordan and make parking mandatory.")],"search_properties",{"type":"اداری","location":"جردن","area_min":100,"area_max":130,"transaction":"rent","parking_required":True},{"type":"اداری","location":"جردن","area_min":100,"area_max":130,"transaction":"rent","parking_required":True}),
make("C08","unknown_location_preservation",[u("ملک اداری برای خرید در محله فرضی زُمردآباد پیدا کن.")],[u("Find an office for sale in the fictional neighborhood Zomorrodabad.")],"search_properties",{"type":"اداری","location":"زُمردآباد","transaction":"sale"},{"type":"اداری","location":"Zomorrodabad","transaction":"sale"}),
make("C09","status_and_type",[u("فقط فایل‌های اداری فعال برای اجاره در ونک را جست‌وجو کن.")],[u("Search only active office listings for rent in Vanak.")],"search_properties",{"type":"اداری","location":"ونک","transaction":"rent","status":"active"},{"type":"اداری","location":"ونک","transaction":"rent","status":"active"}),
make("C10","negated_category_resolution",[u("برای خرید در پارک‌وی ملک مسکونی پیدا کن، تجاری یا اداری نباشد.")],[u("Find a residential property for sale in Park Way, not commercial or office.")],"search_properties",{"type":"مسکونی","location":"پارک‌وی","transaction":"sale"},{"type":"مسکونی","location":"پارک‌وی","transaction":"sale"}),
]
PROVIDERS={
"Groq":{"model":GROQ_MODEL,"url":GROQ_URL,"secret":"GROQ_API_KEY"},
"Cloudflare":{"model":CF_MODEL,"url":CF_URL,"secret":"CLOUDFLARE_API_TOKEN"},
}

def estimate_cost_usd(provider:str,input_tokens:int,output_tokens:int)->float:
    rates=PRICE_PER_MILLION[provider]
    return round((input_tokens*rates["input"]+output_tokens*rates["output"])/1_000_000,8)

def normalize_representation(value:Any)->Any:
    if isinstance(value,str):
        value=unicodedata.normalize("NFC",value).strip()
        value=value.translate(str.maketrans("۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩","01234567890123456789"))
        return re.sub(r"\s+"," ",value)
    if isinstance(value,dict): return {k:normalize_representation(v) for k,v in value.items()}
    if isinstance(value,list): return [normalize_representation(v) for v in value]
    return value

def parse_response(payload):
    choices=payload.get("choices") or []
    if not choices: return None,None,"empty_model_response"
    calls=((choices[0].get("message") or {}).get("tool_calls") or [])
    if len(calls)!=1: return None,None,"expected_exactly_one_tool_call"
    fn=calls[0].get("function") or {}; name=fn.get("name")
    allowed={x["function"]["name"] for x in TOOLS}
    if name not in allowed: return name,None,"tool_not_allowlisted"
    raw=fn.get("arguments")
    if isinstance(raw,str):
        try: raw=json.loads(raw)
        except json.JSONDecodeError: return name,None,"invalid_tool_arguments_json"
    if not isinstance(raw,dict): return name,None,"tool_arguments_not_object"
    return name,raw,None

def redact(text):
    text=re.sub(r"(?i)bearer\s+[A-Za-z0-9._-]+","Bearer [REDACTED]",text)
    text=re.sub(r"(?i)(api[_ -]?key|token|authorization)(\s*[:=]\s*)[^\s,;]+",r"\1\2[REDACTED]",text)
    return re.sub(r"sk-[A-Za-z0-9_-]{8,}","[REDACTED]",text)[:220]

def request_provider(provider,messages,counter):
    if counter[0]>=MAX_CALLS_PER_PROVIDER: raise RuntimeError("request_cap_reached")
    config=PROVIDERS[provider]
    key=os.environ.get(config["secret"],"").strip()
    if not key: raise RuntimeError("missing_secret:"+config["secret"])
    account=os.environ.get("CLOUDFLARE_ACCOUNT_ID","").strip() if provider=="Cloudflare" else ""
    if provider=="Cloudflare" and not account: raise RuntimeError("missing_secret:CLOUDFLARE_ACCOUNT_ID")
    wait=MIN_INTERVAL-(time.monotonic()-LAST[provider])
    if LAST[provider] and wait>0: time.sleep(wait)
    url=config["url"].format(account_id=account) if provider=="Cloudflare" else config["url"]
    body={"model":config["model"],"messages":[{"role":"system","content":SYSTEM_PROMPT},*messages],
          "tools":TOOLS,"tool_choice":"required","parallel_tool_calls":False,"temperature":0,"max_tokens":MAX_OUTPUT_TOKENS}
    req=urllib.request.Request(url,data=json.dumps(body,ensure_ascii=False).encode(),headers={"Authorization":"Bearer "+key,"Content-Type":"application/json","User-Agent":"HOSSEINI-Independent-Benchmark/1.0"},method="POST")
    counter[0]+=1; LAST[provider]=time.monotonic(); started=time.monotonic()
    try:
        with urllib.request.urlopen(req,timeout=TIMEOUT) as response:
            try: payload=json.loads(response.read().decode())
            except json.JSONDecodeError: raise RuntimeError("invalid_json_response") from None
            status=response.status
    except urllib.error.HTTPError as exc:
        raise RuntimeError("http_"+str(exc.code)+":"+redact(exc.read().decode("utf-8","replace"))) from None
    except (urllib.error.URLError,TimeoutError) as exc:
        raise RuntimeError("network_error:"+type(exc).__name__) from None
    name,args,error=parse_response(payload)
    usage=payload.get("usage") or {}
    return {"status":status,"latency_ms":round((time.monotonic()-started)*1000,1),"tool":name,"arguments":args,"parse_error":error,
            "prompt_tokens":usage.get("prompt_tokens",usage.get("input_tokens")),"completion_tokens":usage.get("completion_tokens",usage.get("output_tokens"))}

def evaluate(provider,language,item,counter):
    expected=item[language+"_expected"]
    row={"case_id":item["id"],"label":item["label"],"language":language,"expected_tool":item["tool"],
         "expected_arguments":expected,"actual_tool":None,"raw_arguments":None,"normalized_arguments":None,
         "raw_passed":False,"normalized_passed":False,"provider_error":None,"latency_ms":None,
         "prompt_tokens":None,"completion_tokens":None}
    try: result=request_provider(provider,item[language+"_messages"],counter)
    except RuntimeError as exc: row["provider_error"]=str(exc)[:260]; return row
    row.update({"actual_tool":result["tool"],"raw_arguments":result["arguments"],"latency_ms":result["latency_ms"],
                "prompt_tokens":result["prompt_tokens"],"completion_tokens":result["completion_tokens"]})
    raw_errors=[result["parse_error"]] if result["parse_error"] else []
    if result["tool"]!=item["tool"]: raw_errors.append("tool_selection_mismatch")
    if result["arguments"] is not None: raw_errors.extend(argument_errors(result["arguments"],expected))
    normalized=normalize_representation(result["arguments"]) if result["arguments"] is not None else None
    norm_errors=[result["parse_error"]] if result["parse_error"] else []
    if result["tool"]!=item["tool"]: norm_errors.append("tool_selection_mismatch")
    if normalized is not None: norm_errors.extend(argument_errors(normalized,normalize_representation(expected)))
    row.update({"normalized_arguments":normalized,"raw_reasons":raw_errors,"normalized_reasons":norm_errors,
                "raw_passed":not raw_errors,"normalized_passed":not norm_errors})
    return row

def main():
    required=("GROQ_API_KEY","CLOUDFLARE_API_TOKEN","CLOUDFLARE_ACCOUNT_ID")
    missing=[x for x in required if not os.environ.get(x,"").strip()]
    if missing: print("Missing required repository secrets: "+", ".join(missing),file=sys.stderr); return 2
    counters={"Groq":[0],"Cloudflare":[0]}; results={"Groq":[],"Cloudflare":[]}; stopped={p:False for p in PROVIDERS}
    for item in CASES:
        for language in ("fa","en"):
            for provider in ("Groq","Cloudflare"):
                if stopped[provider]:
                    results[provider].append({"case_id":item["id"],"label":item["label"],"language":language,
                        "provider_error":"skipped_after_provider_error","raw_passed":False,"normalized_passed":False})
                    continue
                row=evaluate(provider,language,item,counters[provider]); results[provider].append(row)
                if row["provider_error"]: stopped[provider]=True
    summary={}
    for provider,rows in results.items():
        valid=[r for r in rows if not r.get("provider_error")]
        lat=sorted(r["latency_ms"] for r in valid if r.get("latency_ms") is not None)
        mid=len(lat)//2
        token_usage_complete=bool(valid) and all(r.get("prompt_tokens") is not None and r.get("completion_tokens") is not None for r in valid)
        input_tokens=sum(r.get("prompt_tokens") or 0 for r in valid)
        output_tokens=sum(r.get("completion_tokens") or 0 for r in valid)
        summary[provider]={"model":PROVIDERS[provider]["model"],"requests":counters[provider][0],
            "evaluated":len(valid),"provider_errors":sum(bool(r.get("provider_error")) and r.get("provider_error") != "skipped_after_provider_error" for r in rows),
            "skipped_after_error":sum(r.get("provider_error") == "skipped_after_provider_error" for r in rows),
            "raw_passed":sum(r["raw_passed"] for r in valid),"normalized_passed":sum(r["normalized_passed"] for r in valid),
            "raw_accuracy":round(sum(r["raw_passed"] for r in valid)/len(valid),4) if valid else None,
            "normalized_accuracy":round(sum(r["normalized_passed"] for r in valid)/len(valid),4) if valid else None,
            "median_latency_ms":round(lat[mid] if len(lat)%2 else (lat[mid-1]+lat[mid])/2,1) if lat else None,
            "prompt_tokens":input_tokens,"completion_tokens":output_tokens,
            "estimated_cost_usd":estimate_cost_usd(provider,input_tokens,output_tokens) if token_usage_complete else None,
            "pricing_per_million_tokens":PRICE_PER_MILLION[provider],
            "by_language":{lang:{"evaluated":sum(r["language"]==lang for r in valid),
                "raw_passed":sum(r["raw_passed"] for r in valid if r["language"]==lang),
                "normalized_passed":sum(r["normalized_passed"] for r in valid if r["language"]==lang),
                "median_latency_ms":None} for lang in ("fa","en")}}
    for provider,rows in results.items():
        for lang in ("fa","en"):
            vals=sorted(r["latency_ms"] for r in rows if r.get("language")==lang and not r.get("provider_error") and r.get("latency_ms") is not None)
            if vals:
                m=len(vals)//2
                summary[provider]["by_language"][lang]["median_latency_ms"]=round(vals[m] if len(vals)%2 else (vals[m-1]+vals[m])/2,1)
    report={"benchmark":"HOSSEINI independent provider comparison","synthetic_only":True,"tools_executed":False,"database_access":False,
        "system_prompt_sha256":hashlib.sha256(SYSTEM_PROMPT.encode()).hexdigest(),"cases":len(CASES),"prompts_per_provider":len(CASES)*2,
        "methodology":{"same_prompt_and_tools":True,"temperature":0,"max_output_tokens":MAX_OUTPUT_TOKENS,
            "normalization":"Unicode NFC, Persian/Arabic digits, whitespace only; no translation, transliteration, alias map or semantic repair",
            "raw_arguments_preserved":True,"provider_failures_separate":True,
            "pricing_snapshot_date":"2026-12-21","cost_estimate":"estimated from public list prices and provider-reported token usage; actual billing may differ","pricing_sources":{"Groq":"https://console.groq.com/docs/model/openai/gpt-oss-20b","Cloudflare":"https://developers.cloudflare.com/workers-ai/models/glm-4.7-flash/"}},
        "summary":summary,"results":results}
    with open(RESULT_PATH,"w",encoding="utf-8") as f: json.dump(report,f,ensure_ascii=False,indent=2)
    print(json.dumps({"summary":summary,"calls_per_provider":len(CASES)*2},ensure_ascii=False,indent=2))
    return 0 if all(summary[p]["evaluated"]==len(CASES)*2 for p in summary) else 1

if __name__=="__main__": raise SystemExit(main())
