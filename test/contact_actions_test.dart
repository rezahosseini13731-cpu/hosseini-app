import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/core/utils/contact_actions.dart';

void main() {
  const channel = MethodChannel('hosseini/communication');
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('normalizes Persian and Arabic digits and validates dialable numbers', () {
    expect(ContactActions.normalizePhone('۰۹۱۲-۱۲۳ ۴۵۶۷'), '09121234567');
    expect(ContactActions.normalizePhone('+۹۸ (۹۱۲) ۱۲۳۴۵۶۷'), '+989121234567');
    expect(ContactActions.canUsePhone('۰۹۱۲۱۲۳۴۵۶۷'), isTrue);
    expect(ContactActions.canUsePhone('شماره نامشخص'), isFalse);
    expect(ContactActions.canUsePhone('abc09121234567'), isFalse);
  });

  test('call and SMS actions hand off only tel and sms URIs to the native host', () async {
    final received = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      received.add(call.arguments['uri'] as String);
      return true;
    });

    expect(await ContactActions.call('۰۹۱۲۱۲۳۴۵۶۷'), isTrue);
    expect(await ContactActions.sms('+989121234567'), isTrue);
    expect(received, ['tel:09121234567', 'sms:+989121234567']);
  });

  test('invalid phone values never reach the native host', () async {
    var called = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      called = true;
      return true;
    });
    expect(await ContactActions.call('نامشخص'), isFalse);
    expect(called, isFalse);
  });
}
