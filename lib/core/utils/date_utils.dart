import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);
  static String formatDateTime(DateTime date) => DateFormat('dd/MM/yyyy HH:mm').format(date);
  static String formatTime(DateTime date) => DateFormat('HH:mm').format(date);
  static String formatMonth(DateTime date) => DateFormat('MM/yyyy').format(date);
  static String formatDayOfWeek(DateTime date) {
    try {
      return DateFormat('EEE', 'vi').format(date);
    } catch (_) {
      return DateFormat('EEE').format(date);
    }
  }
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Hôm nay';
    if (diff.inDays == 1) return 'Hôm qua';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return formatDate(date);
  }
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  static DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);
  static DateTime endOfDay(DateTime date) => DateTime(date.year, date.month, date.day, 23, 59, 59);
  static List<DateTime> getLast7Days() {
    final now = DateTime.now();
    return List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
  }
  static List<DateTime> getLast30Days() {
    final now = DateTime.now();
    return List.generate(30, (i) => now.subtract(Duration(days: 29 - i)));
  }
}
