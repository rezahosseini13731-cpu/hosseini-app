import unittest
import independent_comparison as b

class IndependentComparisonTests(unittest.TestCase):
    def test_ten_matched_cases_and_twenty_prompts_per_provider(self):
        self.assertEqual(len(b.CASES),10)
        self.assertEqual(len(b.CASES)*2,b.MAX_CALLS_PER_PROVIDER)
        self.assertTrue(all(x["fa_messages"] and x["en_messages"] for x in b.CASES))
    def test_same_prompt_rules_and_tool_contract(self):
        self.assertIn("A follow-up changes only the named filter",b.SYSTEM_PROMPT)
        self.assertIn("Preserve unknown neighborhood names exactly",b.SYSTEM_PROMPT)
        self.assertEqual({x["function"]["name"] for x in b.TOOLS},{"search_properties","search_people","calculate_price"})
    def test_normalization_is_representation_only(self):
        self.assertEqual(b.normalize_representation("  ۱۲٣  "),"123")
        self.assertEqual(b.normalize_representation("Sara"),"Sara")
        self.assertNotEqual(b.normalize_representation("محمدیه"),b.normalize_representation("محمودیه"))
        self.assertEqual(b.normalize_representation("Mahmoudieh"),"Mahmoudieh")
    def test_person_name_script_is_preserved(self):
        x=next(x for x in b.CASES if x["id"]=="C03")
        self.assertEqual(x["fa_expected"],{"name":"سارا"})
        self.assertEqual(x["en_expected"],{"name":"Sara"})
    def test_followup_contains_language_matched_history(self):
        x=next(x for x in b.CASES if x["id"]=="C07")
        self.assertEqual(len(x["fa_messages"]),3)
        self.assertEqual(len(x["en_messages"]),3)
        self.assertIn("متوجه شدم",x["fa_messages"][1]["content"])
        self.assertIn("Understood",x["en_messages"][1]["content"])
    def test_dated_cost_rates_and_estimator(self):
        self.assertAlmostEqual(b.estimate_cost_usd("Groq",1_000_000,1_000_000),0.53)
        self.assertAlmostEqual(b.estimate_cost_usd("Cloudflare",1_000_000,1_000_000),0.4605)
        self.assertEqual(b.PRICE_PER_MILLION["Groq"],{"input":0.17,"output":0.36})
        self.assertEqual(b.PRICE_PER_MILLION["Cloudflare"],{"input":0.0605,"output":0.40})
    def test_provider_ids_and_endpoints(self):
        self.assertEqual(b.PROVIDERS["Groq"]["model"],"openai/gpt-oss-20b")
        self.assertEqual(b.PROVIDERS["Cloudflare"]["model"],"@cf/zai-org/glm-4.7-flash")
        self.assertNotEqual(b.PROVIDERS["Groq"]["url"],b.PROVIDERS["Cloudflare"]["url"])
    def test_response_parser_rejects_multiple_calls(self):
        self.assertEqual(b.parse_response({"choices":[{"message":{"tool_calls":[{},{}]}}]})[2],"expected_exactly_one_tool_call")
    def test_response_parser_accepts_allowlisted_call(self):
        p={"choices":[{"message":{"tool_calls":[{"function":{"name":"search_people","arguments":'{"name":"Sara"}'}}]}}]}
        self.assertEqual(b.parse_response(p),("search_people",{"name":"Sara"},None))
    def test_no_semantic_aliases_in_normalizer(self):
        self.assertEqual(b.normalize_representation("office"),"office")
        self.assertEqual(b.normalize_representation("وانک"),"وانک")
    def test_expected_correction_and_unknown_cases_exist(self):
        labels={x["label"] for x in b.CASES}
        self.assertIn("explicit_correction",labels)
        self.assertIn("unknown_location_preservation",labels)
        self.assertIn("negated_category_resolution",labels)

if __name__=="__main__": unittest.main()
