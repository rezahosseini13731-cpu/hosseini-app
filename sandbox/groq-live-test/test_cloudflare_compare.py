import sys
import unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))

from cloudflare_compare import MODEL, MAX_API_CALLS, sanitize_error, skipped_case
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

if __name__ == "__main__":
    unittest.main()
