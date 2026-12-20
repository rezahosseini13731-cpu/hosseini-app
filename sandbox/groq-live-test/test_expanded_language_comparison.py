import sys
import unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import compare_languages as c

class ExpandedPairedBenchmarkTests(unittest.TestCase):
    def test_exactly_twenty_matched_pairs(self):
        self.assertEqual(len(c.PAIRS), 20)
        self.assertEqual(len({p["pair"] for p in c.PAIRS}), 20)

    def test_each_pair_has_equivalent_expected_tool_and_arguments(self):
        for pair in c.PAIRS:
            self.assertEqual(pair["fa"]["tool"], pair["en"]["tool"], pair["pair"])
            self.assertEqual(pair["fa"]["expected"], pair["en"]["expected"], pair["pair"])

    def test_case_ids_are_unique(self):
        ids = [case["id"] for pair in c.PAIRS for case in (pair["fa"], pair["en"])]
        self.assertEqual(len(ids), 40)
        self.assertEqual(len(set(ids)), 40)

    def test_property_type_aliases_are_field_scoped(self):
        for raw, expected in (("office", "اداری"), ("commercial", "تجاری"), ("residential", "مسکونی")):
            actual, applied = c.normalize_tool_arguments("search_properties", {"type": raw})
            self.assertEqual(actual["type"], expected)
            self.assertEqual(len(applied), 1)

    def test_known_location_aliases_are_canonicalized(self):
        for raw, expected in (("Vanak", "ونک"), ("Jordan", "جردن"), ("Park Way", "پارک‌وی"), ("Mahmoudieh", "محمودیه"), ("Saadat Abad", "سعادت‌آباد"), ("Zomorrodabad", "زُمردآباد"), ("وانک", "ونک")):
            actual, applied = c.normalize_tool_arguments("search_properties", {"location": raw})
            self.assertEqual(actual["location"], expected)
            self.assertEqual(len(applied), 1)

    def test_known_person_aliases_are_canonicalized(self):
        for raw, expected in (("Sara", "سارا"), ("Nima", "نیما"), ("Arman", "آرمان")):
            actual, applied = c.normalize_tool_arguments("search_people", {"name": raw})
            self.assertEqual(actual["name"], expected)
            self.assertEqual(len(applied), 1)

    def test_expected_arguments_are_supported_by_tool_schemas(self):
        schemas = {tool["function"]["name"]: set(tool["function"]["parameters"]["properties"]) for tool in c.TOOLS}
        for pair in c.PAIRS:
            for language in ("fa", "en"):
                case = pair[language]
                self.assertLessEqual(set(case["expected"]), schemas[case["tool"]], pair["pair"])

    def test_api_call_cap_allows_one_retry_per_prompt(self):
        self.assertEqual(c.MAX_API_CALLS, 80)

    def test_unknown_values_are_not_guessed(self):
        raw = {"location": "Neverland", "type": "boutique"}
        actual, applied = c.normalize_tool_arguments("search_properties", raw)
        self.assertEqual(actual, raw)
        self.assertEqual(applied, [])

    def test_unknown_person_name_is_not_transliterated(self):
        raw = {"name": "Unknown Person"}
        actual, applied = c.normalize_tool_arguments("search_people", raw)
        self.assertEqual(actual, raw)
        self.assertEqual(applied, [])

    def test_system_prompt_does_not_leak_case_specific_entity_mappings(self):
        prompt = c.SYSTEM_PROMPT.casefold()
        for leaked_hint in ("vanak=", "jordan=", "sara=", "nima=", "arman=", "mahmoudieh="):
            self.assertNotIn(leaked_hint, prompt)
        self.assertIn("preserve the spelling supplied by the user", prompt)
        self.assertIn("preserve unknown locations", prompt)

if __name__ == "__main__":
    unittest.main()
