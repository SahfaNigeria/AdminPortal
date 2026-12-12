import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/date_time_formatter.dart';

void main() {
  test('formats standard date, short date, time, and full date consistently',
      () {
    final date = DateTime(2026, 12, 12, 9, 45);

    expect(DateTimeFormatter.formatDateTime(date), '12 Dec 2026, 9:45 AM');
    expect(DateTimeFormatter.formatShortDate(date), '12 Dec 2026');
    expect(DateTimeFormatter.formatTime(date), '9:45 AM');
    expect(
      DateTimeFormatter.formatFullDateTime(date),
      'Saturday, 12 December 2026, 9:45 AM',
    );
  });

  test('converts UTC instants to local time and handles null timestamps', () {
    final utcDate = DateTime.utc(2026, 12, 12, 9, 45);
    final localDate = utcDate.toLocal();
    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');
    final period = localDate.hour < 12 ? 'AM' : 'PM';

    expect(
      DateTimeFormatter.formatDateTime(utcDate),
      '${localDate.day.toString().padLeft(2, '0')} Dec ${localDate.year}, '
      '$hour:$minute $period',
    );
    expect(DateTimeFormatter.formatDateTime(null), isEmpty);
    expect(DateTimeFormatter.formatRelativeDateTime(null), isEmpty);
    expect(DateTimeFormatter.formatRelativeTime(null), isEmpty);
  });

  test('uses relative date context and relative time for recent values', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 9, 45);
    final yesterday = DateTime(now.year, now.month, now.day - 1, 16, 20);

    expect(DateTimeFormatter.formatRelativeDateTime(today), 'Today, 9:45 AM');
    expect(
      DateTimeFormatter.formatRelativeDateTime(yesterday),
      'Yesterday, 4:20 PM',
    );
    expect(
      DateTimeFormatter.formatRelativeTime(
        DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      '5 minutes ago',
    );
  });

  test('formats date-only strings without shifting their calendar date', () {
    expect(
      DateTimeFormatter.formatDateOnlyValue('2026-12-12'),
      '12 Dec 2026',
    );
    expect(DateTimeFormatter.formatDateOnlyValue('not-a-date'), 'not-a-date');
    expect(DateTimeFormatter.formatDateOnlyValue(null), isEmpty);
  });
}
