import 'dart:async';
import 'dart:convert';
import 'dart:io';

class HosseiniAiTestReply {
  const HosseiniAiTestReply({
    required this.answer,
    required this.intent,
    required this.model,
    required this.records,
  });

  final String answer;
  final String intent;
  final String model;
  final List<Map<String, dynamic>> records;

  factory HosseiniAiTestReply.fromJson(Map<String, dynamic> json) {
    final rawRecords = json['records'];
    final records = rawRecords is List
        ? rawRecords.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
        : <Map<String, dynamic>>[];
    return HosseiniAiTestReply(
      answer: json['answer'] is String ? json['answer'] as String : 'پاسخی دریافت نشد.',
      intent: json['intent'] is String ? json['intent'] as String : 'unknown',
      model: json['model'] is String ? json['model'] as String : 'unknown',
      records: records,
    );
  }

  String get displayText {
    final output = StringBuffer(answer);
    for (final record in records) {
      output.write('\n\n• ');
      output.write(record['title'] ?? record['name'] ?? record['property_title'] ?? record['id'] ?? 'نتیجه آزمایشی');
      final neighborhood = record['neighborhood'];
      final area = record['area'];
      if (neighborhood is String) output.write(' — $neighborhood');
      if (area is num) output.write(' — $area متر');
      final offers = record['offers'];
      if (offers is List && offers.isNotEmpty && offers.first is Map) {
        final price = (offers.first as Map)['price_label'];
        if (price is String) output.write(' — $price');
      }
      final eligibility = record['eligibility'];
      if (eligibility is String) {
        output.write(' — وضعیت: ${_eligibilityLabel(eligibility)}');
      }
      final checks = record['checks'];
      if (checks is List) {
        for (final item in checks.whereType<Map>()) {
          output.write('\n  • ${item['criterion']}: ${_eligibilityLabel(item['state']?.toString() ?? 'unknown')}');
        }
      }
    }
    return output.toString();
  }

  static String _eligibilityLabel(String value) => switch (value) {
    'pass' => 'تأیید',
    'fail' => 'رد',
    'unknown' => 'نامشخص',
    _ => value,
  };
}

class HosseiniAiTestException implements Exception {
  const HosseiniAiTestException(this.message);
  final String message;
  @override
  String toString() => message;
}

class HosseiniAiTestService {
  static const endpoint = String.fromEnvironment(
    'HOSSEINI_AI_TEST_API_URL',
    defaultValue: '',
  );

  bool get isConfigured => endpoint.trim().isNotEmpty;

  static bool isAllowedTestEndpoint(Uri uri) {
    final host = uri.host.toLowerCase();
    return uri.scheme == 'https' &&
        uri.port == 443 &&
        host.startsWith('hosseini-ai-synthetic-test.') &&
        host.endsWith('.workers.dev') &&
        uri.userInfo.isEmpty &&
        (uri.path.isEmpty || uri.path == '/') &&
        uri.query.isEmpty &&
        uri.fragment.isEmpty;
  }

  Future<HosseiniAiTestReply> sendMessage(
    String message, {
    required String ownerTestToken,
  }) async {
    if (!isConfigured) {
      throw const HosseiniAiTestException('سرور آزمایشی هنوز راه‌اندازی نشده است.');
    }
    final baseUri = Uri.tryParse(endpoint.trim());
    if (baseUri == null || !isAllowedTestEndpoint(baseUri)) {
      throw const HosseiniAiTestException('نشانی باید HTTPS و متعلق به Worker اختصاصی HOSSEINI باشد.');
    }
    if (ownerTestToken.trim().isEmpty) {
      throw const HosseiniAiTestException('کد دسترسی آزمایشی وارد نشده است.');
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client
          .postUrl(baseUri.resolve('/v1/chat'))
          .timeout(const Duration(seconds: 15));
      request.followRedirects = false;
      request.headers
        ..set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8')
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set(HttpHeaders.authorizationHeader, 'Bearer $ownerTestToken');
      request.add(utf8.encode(jsonEncode({'message': message})));

      final response = await request.close().timeout(const Duration(seconds: 20));
      final responseText = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 10));
      Map<String, dynamic> payload;
      try {
        payload = jsonDecode(responseText) as Map<String, dynamic>;
      } on FormatException {
        throw const HosseiniAiTestException('پاسخ سرور آزمایشی قابل خواندن نیست.');
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final code = payload['error'];
        final message = switch (code) {
          'unauthorized' => 'کد دسترسی آزمایشی معتبر نیست.',
          'daily_limit_or_limiter_unavailable' || 'test_limiter_not_configured' =>
            'محدودیت مصرف آزمایشی فعال نیست یا سقف روزانه پر شده است.',
          'synthetic_data_only' => payload['message'] is String
              ? payload['message'] as String
              : 'فقط از اطلاعات ساختگی استفاده کن.',
          'model_not_configured' => 'تنظیمات اتصال مدل هوش مصنوعی کامل نیست.',
          'provider_auth_failed' => 'دسترسی Worker به سرویس Cloudflare معتبر نیست؛ تنظیمات اتصال باید بررسی شود.',
          'provider_rate_limited' => 'محدودیت درخواست Cloudflare فعال شده است؛ کمی بعد دوباره تلاش کن.',
          'provider_rejected' => 'Cloudflare درخواست مدل را نپذیرفت؛ تنظیمات مدل باید بررسی شود.',
          'model_timeout' => 'پاسخ مدل بیش از حد طول کشید. دوباره تلاش کن.',
          _ => 'سرویس آزمایشی موقتاً در دسترس نیست. کد خطا: $code',
        };
        throw HosseiniAiTestException(message);
      }
      return HosseiniAiTestReply.fromJson(payload);
    } on SocketException {
      throw const HosseiniAiTestException('اتصال به سرور آزمایشی برقرار نشد.');
    } on TimeoutException {
      throw const HosseiniAiTestException('مهلت اتصال به سرور آزمایشی تمام شد.');
    } finally {
      client.close(force: true);
    }
  }
}
