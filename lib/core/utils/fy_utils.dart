/// Indian financial-year helpers (FY runs 1 April – 31 March).
class FyUtils {
  FyUtils._();

  /// "2026-27" for any date within FY 2026-27.
  static String fyOf(DateTime date, {int fyStartMonth = 4}) {
    final startYear =
        date.month >= fyStartMonth ? date.year : date.year - 1;
    final endShort = (startYear + 1) % 100;
    return '$startYear-${endShort.toString().padLeft(2, '0')}';
  }

  static DateTime fyStart(String fy, {int fyStartMonth = 4}) {
    final startYear = int.parse(fy.split('-').first);
    return DateTime(startYear, fyStartMonth, 1);
  }

  static DateTime fyEnd(String fy, {int fyStartMonth = 4}) {
    final start = fyStart(fy, fyStartMonth: fyStartMonth);
    return DateTime(start.year + 1, fyStartMonth, 1)
        .subtract(const Duration(microseconds: 1));
  }
}
