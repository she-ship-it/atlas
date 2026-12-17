import 'package:intl/intl.dart';

/// Small date helpers so formatting is consistent across the app.
class DateUtilsX {
  DateUtilsX._();

  static final DateFormat _medium = DateFormat('MMM d');
  static final DateFormat _mediumYear = DateFormat('MMM d, y');
  static final DateFormat _short = DateFormat('MM/dd/yyyy');
  static final DateFormat _time = DateFormat('h:mm a');

  /// e.g. "Dec 20"
  static String medium(DateTime date) => _medium.format(date);

  /// e.g. "Dec 20, 2026"
  static String mediumYear(DateTime date) => _mediumYear.format(date);

  /// e.g. "12/20/2026" for date fields.
  static String short(DateTime date) => _short.format(date);

  /// e.g. "1:40 PM"
  static String time(DateTime date) => _time.format(date);

  /// "Today", "Yesterday", or a short date like "Dec 14".
  static String relativeDay(DateTime date, {DateTime? now}) {
    final DateTime current = now ?? DateTime.now();
    final DateTime a = DateTime(current.year, current.month, current.day);
    final DateTime b = DateTime(date.year, date.month, date.day);
    final int days = a.difference(b).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return medium(date);
  }

  /// A friendly due label for cards and headers.
  /// e.g. "5 days left", "Due today", or "Overdue by 2 days".
  static String dueLabel(DateTime dueDate, {DateTime? now}) {
    final DateTime current = now ?? DateTime.now();
    final DateTime today = DateTime(current.year, current.month, current.day);
    final DateTime due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final int days = due.difference(today).inDays;
    if (days > 1) return '$days days left';
    if (days == 1) return '1 day left';
    if (days == 0) return 'Due today';
    final int overdue = -days;
    return overdue == 1 ? 'Overdue by 1 day' : 'Overdue by $overdue days';
  }
}
