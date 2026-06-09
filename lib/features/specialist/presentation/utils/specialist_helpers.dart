import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

/// Helper utilities and styling managers for Specialist presentation components.
class SpecialistHelpers {
  const SpecialistHelpers._();

  /// Resolve progress color based on improvement percentage.
  static Color getProgressColor(BuildContext context, double progress) {
    if (progress >= 80) {
      return context.semanticColors.success;
    }
    if (progress >= 50) {
      return context.semanticColors.warning;
    }
    return context.semanticColors.error;
  }

  /// Resolve appropriate progress trend icon.
  static IconData getProgressIcon(double progress) {
    if (progress >= 80) {
      return Icons.trending_up_rounded;
    }
    if (progress >= 50) {
      return Icons.trending_flat_rounded;
    }
    return Icons.trending_down_rounded;
  }

  /// Resolve human-readable Arabic text for progress state.
  static String getProgressLabel(double progress) {
    if (progress >= 80) {
      return 'ممتاز';
    }
    if (progress >= 50) {
      return 'متوسط';
    }
    return 'يحتاج تحسين';
  }

  /// Calculate child's age in years from their date of birth string.
  static String calculateAge(String? dateOfBirth) {
    if (dateOfBirth == null || dateOfBirth.isEmpty) return '--';
    try {
      final birthDate = DateTime.parse(dateOfBirth);
      final now = DateTime.now();
      int years = now.year - birthDate.year;
      if (now.month < birthDate.month ||
          (now.month == birthDate.month && now.day < birthDate.day)) {
        years--;
      }
      return '$years سنوات';
    } catch (_) {
      return '--';
    }
  }

  /// Get month label in Arabic.
  static String monthLabel(DateTime value) {
    const labels = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return labels[value.month - 1];
  }

  /// Get weekday label in Arabic.
  static String weekdayLabel(DateTime value) {
    const labels = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    return labels[value.weekday - 1];
  }

  /// Check if two date times are on the same day.
  static bool isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

