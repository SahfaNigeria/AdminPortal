import 'package:intl/intl.dart';

class DateTimeFormatter {
  static final DateFormat _dateTimeFormat =
      DateFormat('dd MMM yyyy, h:mm a', 'en_US');
  static final DateFormat _shortDateFormat =
      DateFormat('dd MMM yyyy', 'en_US');
  static final DateFormat _timeFormat = DateFormat('h:mm a', 'en_US');
  static final DateFormat _fullDateTimeFormat =
      DateFormat('EEEE, d MMMM yyyy, h:mm a', 'en_US');

  static String formatDateTime(DateTime? value) =>
      value == null ? '' : _dateTimeFormat.format(value.toLocal());

  static String formatShortDate(DateTime? value) =>
      value == null ? '' : _shortDateFormat.format(value.toLocal());

  static String formatTime(DateTime? value) =>
      value == null ? '' : _timeFormat.format(value.toLocal());

  static String formatRelativeDateTime(DateTime? value) {
    if (value == null) return '';

    final localValue = value.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final valueDate =
        DateTime(localValue.year, localValue.month, localValue.day);
    final time = _timeFormat.format(localValue);

    if (valueDate == today) return 'Today, $time';
    if (valueDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, $time';
    }
    return _dateTimeFormat.format(localValue);
  }

  static String formatRelativeTime(DateTime? value) {
    if (value == null) return '';

    final difference = DateTime.now().difference(value.toLocal());
    if (difference.isNegative) return formatDateTime(value);
    if (difference.inSeconds < 60) return 'Just now';
    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    }
    if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }
    if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} ago';
    }
    return formatDateTime(value);
  }

  static String formatFullDateTime(DateTime? value) =>
      value == null ? '' : _fullDateTimeFormat.format(value.toLocal());

  static String formatDateOnlyValue(String? value) {
    final date = value?.trim() ?? '';
    if (date.isEmpty) return '';

    final parsed = DateTime.tryParse(date);
    return parsed == null ? date : _shortDateFormat.format(parsed);
  }
}
