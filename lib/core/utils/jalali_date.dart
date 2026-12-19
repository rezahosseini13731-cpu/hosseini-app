/// Dependency-free Gregorian-to-Jalali conversion for the UI.
/// The caller supplies the date in Tehran business time.
class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;

  static JalaliDate fromGregorian(DateTime date) {
    var gy = date.year;
    final gm = date.month;
    final gd = date.day;
    const gDays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];

    final int jy;
    if (gy > 1600) {
      jy = 979;
      gy -= 1600;
    } else {
      jy = 0;
      gy -= 621;
    }

    final gy2 = gm > 2 ? gy + 1 : gy;
    var days = 365 * gy +
        (gy2 + 3) ~/ 4 -
        (gy2 + 99) ~/ 100 +
        (gy2 + 399) ~/ 400 -
        80 +
        gd +
        gDays[gm - 1];

    var jYear = jy + 33 * (days ~/ 12053);
    days %= 12053;
    jYear += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      jYear += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }

    final jMonth = days < 186 ? 1 + days ~/ 31 : 7 + (days - 186) ~/ 30;
    final jDay = 1 + (days < 186 ? days % 31 : (days - 186) % 30);
    return JalaliDate(jYear, jMonth, jDay);
  }

  String get formatted => '${_digits(day)} ${_monthNames[month - 1]} ${_digits(year)}';
  String get dayMonth => '${_digits(day)} ${_monthNames[month - 1]}';

  static const _monthNames = [
    'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
    'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
  ];

  static String _digits(int value) {
    const digits = '۰۱۲۳۴۵۶۷۸۹';
    return value.toString().split('').map((digit) => digits[int.parse(digit)]).join();
  }
}

String persianWeekday(DateTime date) {
  const names = ['دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه', 'شنبه', 'یکشنبه'];
  return names[date.weekday - 1];
}

/// Iran uses UTC+03:30 year-round.
DateTime tehranBusinessDateTime([DateTime? now]) =>
    (now ?? DateTime.now()).toUtc().add(const Duration(hours: 3, minutes: 30));
