import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/services/hosseini_ai_test_service.dart';

void main() {
  group('Hosseini AI test endpoint allowlist', () {
    test('accepts only the dedicated HTTPS HOSSEINI Worker hostname', () {
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://hosseini-ai-synthetic-test.example-account.workers.dev'),
        ),
        isTrue,
      );
    });

    test('rejects non-HTTPS and arbitrary hosts', () {
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('http://hosseini-ai-synthetic-test.example-account.workers.dev'),
        ),
        isFalse,
      );
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://attacker.example'),
        ),
        isFalse,
      );
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://other-worker.example-account.workers.dev'),
        ),
        isFalse,
      );
    });

    test('rejects user-info embedded in endpoint URL', () {
      expect(
        HosseiniAiTestService.isAllowedTestEndpoint(
          Uri.parse('https://token@hosseini-ai-synthetic-test.example-account.workers.dev'),
        ),
        isFalse,
      );
    });

    test('rejects unexpected ports, paths, queries, and fragments', () {
      for (final endpoint in [
        'https://hosseini-ai-synthetic-test.example-account.workers.dev:8443',
        'https://hosseini-ai-synthetic-test.example-account.workers.dev/untrusted',
        'https://hosseini-ai-synthetic-test.example-account.workers.dev?target=elsewhere',
        'https://hosseini-ai-synthetic-test.example-account.workers.dev#fragment',
      ]) {
        expect(
          HosseiniAiTestService.isAllowedTestEndpoint(Uri.parse(endpoint)),
          isFalse,
          reason: endpoint,
        );
      }
    });
  });
}
