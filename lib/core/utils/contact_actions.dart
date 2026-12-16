import 'package:flutter/services.dart';

class ContactActions {
  ContactActions._();
  static const MethodChannel _channel = MethodChannel('hosseini/communication');

  static String normalizePhone(String value) {
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    final output = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final faIndex = fa.indexOf(char);
      final arIndex = ar.indexOf(char);
      if (faIndex >= 0) {
        output.write(faIndex);
      } else if (arIndex >= 0) {
        output.write(arIndex);
      } else if (RegExp(r'[0-9]').hasMatch(char)) {
        output.write(char);
      } else if (char == '+' && output.isEmpty) {
        output.write(char);
      } else if (char.trim().isEmpty || '().-'.contains(char)) {
        continue;
      } else {
        return '';
      }
    }
    return output.toString();
  }

  static bool canUsePhone(String value) =>
      RegExp(r'^\+?[0-9]{7,15}$').hasMatch(normalizePhone(value));

  static Future<bool> call(String phone) => _open('tel', phone);
  static Future<bool> sms(String phone) => _open('sms', phone);

  static Future<bool> _open(String scheme, String rawPhone) async {
    final phone = normalizePhone(rawPhone);
    if (!canUsePhone(phone)) return false;
    try {
      return await _channel.invokeMethod<bool>('open', {'uri': '$scheme:$phone'}) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
