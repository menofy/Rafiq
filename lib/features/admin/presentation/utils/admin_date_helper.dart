class AdminDateHelper {
  static String formatDate(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    return '$year/$month/$day';
  }

  /// Formats a DateTime into a 12-hour AM/PM format (Arabic).
  static String formatTime12Hour(DateTime value) {
    final local = value.toLocal();
    final period = local.hour >= 12 ? 'م' : 'ص';
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  /// Formats stored time string (e.g., '14:30') into 12-hour AM/PM format.
  static String formatStoredTimeLabel(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      return value;
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return value;
    }

    return formatTime12Hour(DateTime(2000, 1, 1, hour, minute));
  }

  /// Formats duration in minutes to an Arabic text label.
  static String formatDurationLabel(int minutes) {
    if (minutes <= 0) {
      return 'المدة غير محددة';
    }

    return '$minutes دقيقة';
  }
}
