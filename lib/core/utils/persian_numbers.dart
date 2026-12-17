import 'package:flutter/services.dart';

const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';
const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

String normalizePersianDigits(String value) {
  var result = value;
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(_persianDigits[i], '$i').replaceAll(_arabicDigits[i], '$i');
  }
  return result;
}

num? parsePersianNumber(String value) {
  final normalized = normalizePersianDigits(value)
      .replaceAll('٬', '')
      .replaceAll(',', '')
      .replaceAll(' ', '')
      .replaceAll('٫', '.');
  if (normalized.isEmpty || !RegExp(r'^-?\d+(\.\d+)?$').hasMatch(normalized)) return null;
  return num.tryParse(normalized);
}

String formatPersianNumber(String value) {
  final normalized = normalizePersianDigits(value)
      .replaceAll('٬', '')
      .replaceAll(',', '')
      .replaceAll('٫', '.')
      .trim();
  if (normalized.isEmpty) return '';
  final match = RegExp(r'^(-?)(\d+)(\.\d+)?$').firstMatch(normalized);
  if (match == null) return value;
  final sign = match.group(1) ?? '';
  final integer = match.group(2)!;
  final fraction = match.group(3) ?? '';
  final grouped = integer.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '٬',
  );
  final latin = '$sign$grouped$fraction';
  return latin.split('').map((character) {
    final digit = int.tryParse(character);
    return digit == null ? character : _persianDigits[digit];
  }).join();
}

class PersianThousandsInputFormatter extends TextInputFormatter {
  const PersianThousandsInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final raw = normalizePersianDigits(newValue.text)
        .replaceAll('٬', '')
        .replaceAll(',', '')
        .replaceAll('٫', '.');
    if (raw.isEmpty || !RegExp(r'^\d*(\.\d*)?$').hasMatch(raw)) return newValue;
    final formatted = formatPersianNumber(raw);
    final cursorDigits = normalizePersianDigits(
      newValue.text.substring(0, newValue.selection.extentOffset.clamp(0, newValue.text.length).toInt()),
    ).replaceAll(RegExp(r'[^0-9]'), '').length;
    var offset = 0, seen = 0;
    if (cursorDigits > 0) {
      for (var i = 0; i < formatted.length; i++) {
        if (RegExp(r'[0-9۰-۹]').hasMatch(formatted[i])) seen++;
        offset = i + 1;
        if (seen >= cursorDigits) break;
      }
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset.clamp(0, formatted.length)),
      composing: TextRange.empty,
    );
  }
}

const _ones = <String>[
  'صفر', 'یک', 'دو', 'سه', 'چهار', 'پنج', 'شش', 'هفت', 'هشت', 'نه',
];
const _teens = <String>[
  'ده', 'یازده', 'دوازده', 'سیزده', 'چهارده', 'پانزده', 'شانزده',
  'هفده', 'هجده', 'نوزده',
];
const _tens = <String>['', '', 'بیست', 'سی', 'چهل', 'پنجاه', 'شصت', 'هفتاد', 'هشتاد', 'نود'];
const _hundreds = <String>['', 'یکصد', 'دویست', 'سیصد', 'چهارصد', 'پانصد', 'ششصد', 'هفتصد', 'هشتصد', 'نهصد'];
const _scales = <String>['', 'هزار', 'میلیون', 'میلیارد', 'تریلیون'];

String _threeDigitWords(int value) {
  final parts = <String>[];
  final hundred = value ~/ 100;
  final rest = value % 100;
  if (hundred > 0) parts.add(_hundreds[hundred]);
  if (rest >= 10 && rest < 20) {
    parts.add(_teens[rest - 10]);
  } else {
    final ten = rest ~/ 10;
    final one = rest % 10;
    if (ten > 0) parts.add(_tens[ten]);
    if (one > 0) parts.add(_ones[one]);
  }
  return parts.join(' و ');
}

String persianAmountInWords(String value) {
  final parsed = parsePersianNumber(value);
  if (parsed == null || parsed < 0 || parsed % 1 != 0) return '';
  var number = parsed.toInt();
  if (number == 0) return 'صفر تومان';
  final parts = <String>[];
  var scale = 0;
  while (number > 0 && scale < _scales.length) {
    final group = number % 1000;
    if (group > 0) {
      final words = _threeDigitWords(group);
      parts.insert(0, [words, if (_scales[scale].isNotEmpty) _scales[scale]].join(' '));
    }
    number ~/= 1000;
    scale++;
  }
  if (number > 0) return '';
  return '${parts.join(' و ')} تومان';
}
