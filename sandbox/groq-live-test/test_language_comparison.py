import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import compare_languages as c

class CanonicalAliasNormalizationTests(unittest.TestCase):
    def test_known_location_aliases_are_canonicalized(self):
        for raw in ("Vanak", "vanak", "وانک"):
            normalized, applied = c.normalize_tool_arguments("search_properties", {"location": raw})
            self.assertEqual(normalized["location"], "ونک")
            self.assertEqual(len(applied), 1)

    def test_known_person_alias_is_canonicalized(self):
        normalized, applied = c.normalize_tool_arguments("search_people", {"name": "Sara"})
        self.assertEqual(normalized["name"], "سارا")
        self.assertEqual(applied, ["name:Sara->سارا"])

    def test_unknown_values_are_preserved_without_guessing(self):
        raw = {"location": "Vanaak", "area_min": 100}
        normalized, applied = c.normalize_tool_arguments("search_properties", raw)
        self.assertEqual(normalized, raw)
        self.assertEqual(applied, [])

    def test_normalization_is_field_scoped(self):
        normalized, applied = c.normalize_tool_arguments("search_people", {"name": "Sara", "note": "Vanak"})
        self.assertEqual(normalized["name"], "سارا")
        self.assertEqual(normalized["note"], "Vanak")
        self.assertEqual(applied, ["name:Sara->سارا"])

    def test_other_tools_are_not_modified(self):
        raw = {"property_id": "Vanak", "calculation": "price_per_sqm"}
        normalized, applied = c.normalize_tool_arguments("calculate_price", raw)
        self.assertEqual(normalized, raw)
        self.assertEqual(applied, [])

    def test_original_arguments_are_not_mutated(self):
        raw = {"location": "وانک"}
        normalized, _ = c.normalize_tool_arguments("search_properties", raw)
        self.assertEqual(raw["location"], "وانک")
        self.assertEqual(normalized["location"], "ونک")

    def test_case_and_outer_whitespace_are_handled_for_allowlisted_aliases(self):
        normalized, applied = c.normalize_tool_arguments("search_people", {"name": "  SARA  "})
        self.assertEqual(normalized["name"], "سارا")
        self.assertTrue(applied)

if __name__ == "__main__":
    unittest.main()
