import 'dart:async';
import 'dart:convert';
import 'dart:io';

typedef HealthTransport = Future<Map<String, dynamic>> Function(Uri uri);

enum BackendLabHealthStatus { notConfigured, connected, unavailable, invalidConfiguration }

class BackendLabHealthResult {
  const BackendLabHealthResult(this.status, this.message);
  final BackendLabHealthStatus status;
  final String message;
  bool get isConnected => status == BackendLabHealthStatus.connected;
}

class BackendLabHealthCheck {
  BackendLabHealthCheck({
    String? baseUrl,
    HealthTransport? transport,
  })  : _baseUrl = baseUrl ?? const String.fromEnvironment('HOSSEINI_BACKEND_LAB_URL'),
        _transport = transport;

  final String _baseUrl;
  final HealthTransport? _transport;

  Future<BackendLabHealthResult> check() async {
    if (_baseUrl.trim().isEmpty) {
      return const BackendLabHealthResult(
        BackendLabHealthStatus.notConfigured,
        'نشانی آزمایشگاه تنظیم نشده؛ اپ در حالت آفلاین است.',
      );
    }

    final Uri base;
    try {
      base = Uri.parse(_baseUrl.trim());
      if (base.scheme != 'https' ||
          base.host.isEmpty ||
          base.userInfo.isNotEmpty ||
          base.hasQuery ||
          base.hasFragment ||
          (base.path.isNotEmpty && base.path != '/')) {
        throw const FormatException('A trusted HTTPS origin is required.');
      }
    } on FormatException {
      return const BackendLabHealthResult(
        BackendLabHealthStatus.invalidConfiguration,
        'نشانی آزمایشگاه معتبر نیست؛ فقط HTTPS مجاز است.',
      );
    }

    final uri = base.replace(path: '/health');
    try {
      final payload = await (_transport ?? _request)(uri)
          .timeout(const Duration(seconds: 6));
      if (payload['ok'] == true &&
          payload['service'] == 'hosseini-backend-lab' &&
          payload['mode'] == 'isolated') {
        return const BackendLabHealthResult(
          BackendLabHealthStatus.connected,
          'اتصال امن برقرار است؛ محیط جداگانهٔ آزمایشگاه تأیید شد.',
        );
      }
      return const BackendLabHealthResult(
        BackendLabHealthStatus.unavailable,
        'پاسخ سرور با مشخصات آزمایشگاه مورد انتظار مطابقت ندارد.',
      );
    } on TimeoutException {
      return const BackendLabHealthResult(
        BackendLabHealthStatus.unavailable,
        'پاسخی دریافت نشد؛ زمان انتظار اتصال تمام شد.',
      );
    } catch (_) {
      return const BackendLabHealthResult(
        BackendLabHealthStatus.unavailable,
        'اتصال برقرار نشد؛ نشانی و وضعیت سرور را بررسی کن.',
      );
    }
  }

  Future<Map<String, dynamic>> _request(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 5));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 5));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('Unexpected health status: ${response.statusCode}');
      }
      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid health response.');
      }
      return decoded;
    } finally {
      client.close(force: true);
    }
  }
}
