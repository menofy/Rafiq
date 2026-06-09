import 'package:flutter/material.dart';

class AdminReportStatusHelper {
  static Color reportStatusColor(String status) {
    switch (status) {
      case 'مرسل':
        return const Color(0xFF2E90FA);
      case 'مسودة':
        return const Color(0xFFF59E0B);
      case 'معتمد':
        return const Color(0xFF12B76A);
      default:
        return const Color(0xFF12B76A);
    }
  }

  static Color reportTypeColor(String type) {
    if (type.contains('تقييم')) {
      return const Color(0xFFEAF2FF);
    }
    if (type.contains('متابعة')) {
      return const Color(0xFFFFF4D8);
    }
    if (type.contains('شهري')) {
      return const Color(0xFFF3E8FF);
    }
    return const Color(0xFFFFF1E7);
  }

  static Color reportTypeTextColor(String type) {
    if (type.contains('تقييم')) {
      return const Color(0xFF4D74FF);
    }
    if (type.contains('متابعة')) {
      return const Color(0xFFB17C00);
    }
    if (type.contains('شهري')) {
      return const Color(0xFFB05EFF);
    }
    return const Color(0xFFE67E22);
  }

  static String reportTypeShortLabel(String type) {
    if (type.contains('تقييم')) {
      return 'تقييم';
    }
    if (type.contains('متابعة')) {
      return 'متابعة';
    }
    if (type.contains('شهري')) {
      return 'تقرير شهري';
    }
    if (type.contains('خطة')) {
      return 'خطة علاجية';
    }
    return 'تقرير';
  }
}
