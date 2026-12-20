import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import compare_languages as b

class PairedLanguageBenchmarkTests(unittest.TestCase):
 def test_twenty_matched_pairs_have_same_expected_contract(self):
  self.assertEqual(len(b.PAIRS),20)
  for pair in b.PAIRS:
   self.assertEqual(pair["fa"]["tool"],pair["en"]["tool"])
   self.assertEqual(pair["fa"]["expected"],pair["en"]["expected"])

 def test_call_budget_allows_one_retry_per_prompt(self):
  self.assertEqual(len(b.PAIRS)*2,40)
  self.assertEqual(b.MAX_API_CALLS,80)

 def test_only_read_only_tool_schemas_are_exposed(self):
  names={tool["function"]["name"] for tool in b.TOOLS}
  self.assertEqual(names,{"search_properties","search_people","calculate_price"})
  self.assertNotIn("update_property",names)
  self.assertNotIn("delete_property",names)

 def test_property_type_schema_uses_canonical_values(self):
  props=next(tool for tool in b.TOOLS if tool["function"]["name"]=="search_properties")["function"]["parameters"]["properties"]
  self.assertEqual(props["type"]["enum"],["اداری","تجاری","مسکونی"])

 def test_system_prompt_requires_explicit_property_type_extraction(self):
  self.assertIn("always include it in the `type` argument",b.SYSTEM_PROMPT)
  self.assertIn("دفتر اداری to اداری",b.SYSTEM_PROMPT)

 def test_parses_valid_tool_call(self):
  payload={"choices":[{"message":{"tool_calls":[{"function":{"name":"search_properties","arguments":"{\"area_min\":100,\"area_max\":130}"}}]}}]}
  name,args,error=b.parse_tool_call(payload)
  self.assertEqual(name,"search_properties")
  self.assertEqual(args,{"area_min":100,"area_max":130})
  self.assertIsNone(error)

 def test_rejects_multiple_tool_calls(self):
  payload={"choices":[{"message":{"tool_calls":[{"function":{"name":"search_people","arguments":"{}"}},{"function":{"name":"search_people","arguments":"{}"}}]}}]}
  self.assertEqual(b.parse_tool_call(payload)[2],"expected_exactly_one_tool_call")

 def test_rejects_unknown_tool(self):
  payload={"choices":[{"message":{"tool_calls":[{"function":{"name":"execute_sql","arguments":"{}"}}]}}]}
  self.assertEqual(b.parse_tool_call(payload)[2],"tool_not_allowlisted")

 def test_argument_mismatch_is_detected_without_provider_call(self):
  case={"id":"FA01","prompt":"synthetic","tool":"search_properties","expected":{"area_min":100,"area_max":130}}
  self.assertEqual(b.argument_errors({"area_min":100,"area_max":130},case["expected"]),[])
  self.assertIn("argument_mismatch:area_max",b.argument_errors({"area_min":100,"area_max":103},case["expected"]))
  self.assertIn("unexpected_arguments:status",b.argument_errors({"area_min":100,"area_max":130,"status":"active"},case["expected"]))

 def test_person_name_must_match_exactly(self):
  self.assertEqual(b.argument_errors({"name":"سارا"},{"name":"سارا"}),[])
  self.assertIn("argument_mismatch:name",b.argument_errors({"name":"سارا احمدی"},{"name":"سارا"}))

 def test_boolean_expected_value_rejects_integer_one(self):
  self.assertEqual(b.argument_errors({"parking_required":True},{"parking_required":True}),[])
  self.assertIn("argument_mismatch:parking_required",b.argument_errors({"parking_required":1},{"parking_required":True}))
  self.assertIn("argument_mismatch:parking_required",b.argument_errors({"parking_required":"true"},{"parking_required":True}))

 def test_boolean_expected_false_rejects_integer_zero(self):
  self.assertEqual(b.argument_errors({"parking_required":False},{"parking_required":False}),[])
  self.assertIn("argument_mismatch:parking_required",b.argument_errors({"parking_required":0},{"parking_required":False}))

 def test_missing_expected_argument_is_reported(self):
  self.assertIn("missing_argument:name",b.argument_errors({},{"name":"سارا"}))


 def test_office_type_aliases_cover_persian_model_variants(self):
  self.assertEqual(b.normalize_tool_arguments("search_properties",{"type":"دفتر"})[0]["type"],"اداری")
  self.assertEqual(b.normalize_tool_arguments("search_properties",{"type":"دفتر اداری"})[0]["type"],"اداری")

 def test_rate_limit_failure_is_detected(self):
  self.assertTrue(b.is_rate_limit_failure({"reasons":["http_429_retry_exhausted"]}))
  self.assertFalse(b.is_rate_limit_failure({"reasons":["argument_mismatch:type"]}))

 def test_rate_limit_skips_are_explicit_and_not_passes(self):
  case={"id":"EN02","prompt":"synthetic","tool":"search_properties","expected":{}}
  row=b.skipped_case(case)
  self.assertFalse(row["passed"])
  self.assertEqual(row["reasons"],["skipped_after_provider_rate_limit"])

 def test_provider_error_message_is_short_and_redacted(self):
  import io
  import urllib.error
  body=b'{"error":{"code":"bad_request","message":"Authorization: Bearer sk-abcdefghijk12345 invalid parameter"}}'
  exc=urllib.error.HTTPError("https://example.invalid",400,"Bad Request",{},io.BytesIO(body))
  detail=b.provider_error_detail(exc)
  self.assertIn("bad_request",detail)
  self.assertIn("[REDACTED]",detail)
  self.assertNotIn("abcdefghijk12345",detail)
  exc.close()

if __name__=="__main__": unittest.main()
