import sys
import unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))

from unittest.mock import patch

from cloudflare_compare import MODEL, MAX_API_CALLS, sanitize_error, skipped_case, normalize_tool_arguments, normalized_argument_errors, evaluate
from compare_languages import PAIRS

class CloudflareBenchmarkTests(unittest.TestCase):
    def test_selected_model_is_cloudflare_glm_flash(self):
        self.assertEqual(MODEL, "@cf/zai-org/glm-4.7-flash")

    def test_exactly_twenty_pairs_and_forty_call_cap(self):
        self.assertEqual(len(PAIRS), 20)
        self.assertEqual(MAX_API_CALLS, 40)

    def test_skipped_case_is_not_counted_as_pass(self):
        row = skipped_case({"id":"FA01","tool":"search_properties","expected":{}})
        self.assertTrue(row["skipped"])
        self.assertFalse(row["passed"])
        self.assertEqual(row["reasons"], ["skipped_after_provider_error"])

    def test_sanitizer_masks_token_like_values(self):
        detail = sanitize_error('{"message":"Authorization: Bearer abcdefghijklmnopqrstuvwxyz12345"}')
        self.assertIn("[REDACTED]", detail)
        self.assertNotIn("abcdefghijklmnopqrstuvwxyz12345", detail)


    def test_numeric_property_ids_are_canonicalized_as_application_adapter(self):
        actual, applied = normalize_tool_arguments("search_properties", {"property_id": "۱۰۲"})
        self.assertEqual(actual["property_id"], "PR-102")
        self.assertTrue(any(item.startswith("property_id:") for item in applied))

    def test_numeric_property_ids_are_canonicalized_for_price_calculation(self):
        for value in ("101", "۱۰۲", "١٠٣"):
            with self.subTest(value=value):
                actual, applied = normalize_tool_arguments("calculate_price", {"property_id": value})
                self.assertEqual(actual["property_id"], f"PR-{int(value.translate(str.maketrans('۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789')))}")
                self.assertTrue(any(item.startswith("property_id:") for item in applied))

    def test_prefixed_property_ids_are_preserved_for_price_calculation(self):
        actual, applied = normalize_tool_arguments("calculate_price", {"property_id": "PR-104"})
        self.assertEqual(actual["property_id"], "PR-104")
        self.assertEqual(applied, [])

    def test_persian_diacritics_do_not_cause_false_mismatch(self):
        actual, _ = normalize_tool_arguments("search_properties", {"location": "زمردآباد"})
        self.assertEqual(normalized_argument_errors(actual, {"location": "زُمردآباد"}), [])

    def test_false_parking_filter_is_equivalent_to_no_requirement(self):
        actual, applied = normalize_tool_arguments("search_properties", {"parking_required": False})
        self.assertNotIn("parking_required", actual)
        self.assertIn("parking_required:false->omitted", applied)
        self.assertEqual(normalized_argument_errors(actual, {}), [])

    def test_real_location_misrecognition_is_not_hidden_by_aliases(self):
        actual, _ = normalize_tool_arguments("search_properties", {"location": "محمدیه"})
        self.assertEqual(normalized_argument_errors(actual, {"location": "محمودیه"}), ["argument_mismatch:location"])

    def test_evaluate_scores_valid_model_arguments_without_name_error(self):
        case = {"id": "FA03", "prompt": "synthetic", "tool": "search_people", "expected": {"name": "سارا"}}
        model_result = {"name": "search_people", "arguments": {"name": "سارا"}}
        with patch("cloudflare_compare.call_model", return_value=model_result):
            row = evaluate(case, "unused", "unused", [0])
        self.assertTrue(row["raw_passed"])
        self.assertTrue(row["passed"])
        self.assertEqual(row["reasons"], [])

    def test_evaluate_does_not_hide_unexpected_evaluator_errors(self):
        case = {"id": "FA03", "prompt": "synthetic", "tool": "search_people", "expected": {"name": "سارا"}}
        model_result = {"name": "search_people", "arguments": {"name": "سارا"}}
        with patch("cloudflare_compare.call_model", return_value=model_result), patch(
            "cloudflare_compare.base_argument_errors", side_effect=NameError("simulated evaluator bug")
        ):
            with self.assertRaisesRegex(NameError, "simulated evaluator bug"):
                evaluate(case, "unused", "unused", [0])

if __name__ == "__main__":
    unittest.main()
