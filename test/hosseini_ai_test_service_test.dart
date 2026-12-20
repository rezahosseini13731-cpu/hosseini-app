import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/services/hosseini_ai_test_service.dart';

void main() {
  group('Hosseini AI test endpoint allowlist', () {
    test('accepts HTTPS Cloudflare Workers subdomains', () {
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://hosseini-ai.example-account.workers.dev'),
        ),
        isTrue,
      );
    });

    test('rejects non-HTTPS and arbitrary hosts', () {
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('http://hosseini-ai.example-account.workers.dev'),
        ),
        isFalse,
      );
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://attacker.example'),
        ),
        isFalse,
      );
    });

    test('rejects user-info embedded in endpoint URL', () {
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://token@hosseini-ai.example-account.workers.dev'),
        ),
        isFalse,
      );
    });
  });
}
