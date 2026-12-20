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

if __name__=="__main__": unittest.main()
