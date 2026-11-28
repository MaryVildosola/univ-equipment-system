import 'package:intl/intl.dart';

/// Timezone utility converting timestamps to local Asia/Manila (UTC+8) time.
class AppDateUtils {
  static final DateFormat standardFormat = DateFormat('MMM d, yyyy • h:mm a');
  static final DateFormat shortFormat = DateFormat('MMM d, yyyy');
  static final DateFormat compactFormat = DateFormat('MMM d');
  static final DateFormat timeFormat = DateFormat('h:mm a');

  /// Converts any DateTime (or UTC ISO string) into local Asia/Manila time
  static DateTime toLocal(dynamic val) {
    if (val == null) return DateTime.now();
    DateTime dt = val is DateTime ? val : (DateTime.tryParse(val.toString()) ?? DateTime.now());
    
    // In Dart, DateTime.parse(...) on a string ending in 'Z' or offset produces a UTC DateTime.
    // .toLocal() converts to the device's local timezone.
    final local = dt.toLocal();
    
    // Fallback: If device is set to UTC (timeZoneOffset is 0 hours) and source is UTC,
    // ensure the Asia/Manila 8-hour offset (+8) is properly applied.
    if (local.timeZoneOffset.inHours == 0 && dt.isUtc) {
      return dt.add(const Duration(hours: 8));
    }
    return local;
  }

  /// Formats date and time into 'MMM d, yyyy • h:mm a' in local time
  static String format(dynamic val) {
    if (val == null) return '—';
    return standardFormat.format(toLocal(val));
  }

  /// Formats date into 'MMM d, yyyy' in local time
  static String formatDate(dynamic val) {
    if (val == null) return '—';
    return shortFormat.format(toLocal(val));
  }

  /// Formats date into 'MMM d' in local time
  static String formatCompact(dynamic val) {
    if (val == null || val.toString().trim().isEmpty) return '—';
    return compactFormat.format(toLocal(val));
  }

  /// Formats time into 'h:mm a' in local time
  static String formatTime(dynamic val) {
    if (val == null) return '—';
    return timeFormat.format(toLocal(val));
  }

  /// Returns 3-letter month abbreviation for a month number (1-12)
  static String monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return '';
  }
}
