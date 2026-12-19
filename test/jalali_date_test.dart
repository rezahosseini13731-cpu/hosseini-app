import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/core/utils/jalali_date.dart';

void main() {
  test('converts the Gregorian date used in the approved design session', () {
    final date = JalaliDate.fromGregorian(DateTime(2026, 12, 15));
    expect(date.year, 1405);
    expect(date.month, 9);
    expect(date.day, 24);
  });

  test('formats Jalali day and month without including the year', () {
    final date = JalaliDate.fromGregorian(DateTime(2026, 12, 18));
    expect(date.dayMonth, '۲۷ آذر');
    expect(date.dayMonth, isNot(contains('۱۴۰۵')));
  });

  test('maps weekday names to Persian office-calendar labels', () {
    expect(persianWeekday(DateTime(2026, 12, 15)), 'سه‌شنبه');
  });

  test('uses Tehran fixed business offset from UTC', () {
    final date = tehranBusinessDateTime(DateTime.utc(2026, 12, 14, 21, 0));
    expect(date.year, 2026);
    expect(date.day, 15);
    expect(date.hour, 0);
    expect(date.minute, 30);
  });
}
