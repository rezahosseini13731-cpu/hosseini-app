import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/assistant/backend_lab_health_check.dart';

void main() {
  test('stays offline when no lab URL is configured', () async {
    final result = await BackendLabHealthCheck(baseUrl: '').check();
    expect(result.status, BackendLabHealthStatus.notConfigured);
  });

  test('rejects non-HTTPS and URL paths before making a request', () async {
    var called = false;
    final probe = BackendLabHealthCheck(
      baseUrl: 'http://example.test',
      transport: (_) async {
        called = true;
        return <String, dynamic>{};
      },
    );
    final result = await probe.check();
    expect(result.status, BackendLabHealthStatus.invalidConfiguration);
    expect(called, isFalse);
  });

  test('requests only the health endpoint and accepts isolated lab identity', () async {
    Uri? requested;
    final probe = BackendLabHealthCheck(
      baseUrl: 'https://lab.example.test',
      transport: (uri) async {
        requested = uri;
        return <String, dynamic>{
          'ok': true,
          'service': 'hosseini-backend-lab',
          'mode': 'isolated',
        };
      },
    );
    final result = await probe.check();
    expect(requested, Uri.parse('https://lab.example.test/health'));
    expect(result.status, BackendLabHealthStatus.connected);
  });

  test('does not accept a different service or non-isolated mode', () async {
    final probe = BackendLabHealthCheck(
      baseUrl: 'https://lab.example.test',
      transport: (_) async => <String, dynamic>{
        'ok': true,
        'service': 'production',
        'mode': 'production',
      },
    );
    final result = await probe.check();
    expect(result.status, BackendLabHealthStatus.unavailable);
  });
}
