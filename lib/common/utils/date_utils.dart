import 'package:intl/intl.dart';

/// Common date utility helpers.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dayMonth = DateFormat('d MMM');
  static final DateFormat _fullDate = DateFormat('d MMM yyyy');
  static final DateFormat _time = DateFormat('h:mm a');

  /// e.g. "10 Feb"
  static String shortDate(DateTime dt) => _dayMonth.format(dt);

  /// e.g. "10 Feb 2026"
  static String fullDate(DateTime dt) => _fullDate.format(dt);

  /// e.g. "8:30 PM"
  static String time(DateTime dt) => _time.format(dt);

  /// Start of today (midnight).
  static DateTime todayStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Days between two dates (ignoring time).
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }
}
