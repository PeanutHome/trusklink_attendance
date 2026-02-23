import 'package:intl/intl.dart';

/// Shared date/time formatting utilities used across the app.
abstract final class DateFormatters {
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _dateFormat = DateFormat('d MMM yyyy');

  /// Formats a [DateTime] to a 12-hour time string (e.g. "2:30 PM").
  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime.toLocal());
  }

  /// Formats a [DateTime] to a short date string (e.g. "23 Feb 2026").
  static String formatDate(DateTime dateTime) {
    return _dateFormat.format(dateTime.toLocal());
  }

  /// Formats a [Duration] to a human-readable string (e.g. "8h 30m").
  static String formatDuration(Duration? duration) {
    if (duration == null) return '---';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }
}
