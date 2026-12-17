import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:hosseini_app/core/utils/persian_numbers.dart';

void main() {
  test('Persian and Arabic digits parse to the same numeric value', () {
    expect(parsePersianNumber('۱۲۳٬۴۵۶'), 123456);
    expect(parsePersianNumber('١٢٣,٤٥٦'), 123456);
    expect(parsePersianNumber('۱۲۰٫۵'), 120.5);
    expect(parsePersianNumber('متن نامعتبر'), isNull);
  });

  test('number formatting groups thousands and preserves decimal values', () {
    expect(formatPersianNumber('1234567'), '۱٬۲۳۴٬۵۶۷');
    expect(formatPersianNumber('1234567.25'), '۱٬۲۳۴٬۵۶۷.۲۵');
    expect(parsePersianNumber(formatPersianNumber('1234567.25')), 1234567.25);
  });

  test('amount words cover common real-estate amounts', () {
    expect(persianAmountInWords('0'), 'صفر تومان');
    expect(persianAmountInWords('125000000'), 'یکصد و بیست و پنج میلیون تومان');
    expect(persianAmountInWords('4500000000'), 'چهار میلیارد و پانصد میلیون تومان');
    expect(persianAmountInWords('12.5'), '');
  });

  test('thousands formatter groups input without changing its numeric meaning', () {
    const formatter = PersianThousandsInputFormatter();
    final value = formatter.formatEditUpdate(
      const TextEditingValue.empty,
      const TextEditingValue(text: '1234567', selection: TextSelection.collapsed(offset: 7)),
    );
    expect(value.text, '۱٬۲۳۴٬۵۶۷');
    expect(parsePersianNumber(value.text), 1234567);
  });
}
