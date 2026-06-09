import 'package:flutter/material.dart';

Color resolveProgressDetailAccent(double improvementPercentage) {
  if (improvementPercentage >= 70) {
    return const Color(0xFF0E9F6E);
  }
  if (improvementPercentage >= 35) {
    return const Color(0xFF0E7490);
  }
  return const Color(0xFFF59E0B);
}

String resolveProgressDetailHeadline(double improvementPercentage) {
  if (improvementPercentage >= 70) {
    return 'نتيجة ممتازة ومشجعة';
  }
  if (improvementPercentage >= 35) {
    return 'تحسن واضح في المسار';
  }
  return 'المتابعة بدأت تلتقط إشارات';
}

String resolvePlanDurationLabel(String startDate, String endDate) {
  final start = DateTime.tryParse(startDate);
  final end = DateTime.tryParse(endDate);
  if (start == null || end == null) {
    return 'غير محسوبة';
  }

  final days = end.difference(start).inDays + 1;
  if (days <= 0) {
    return 'راجع التواريخ';
  }
  if (days == 1) {
    return 'يوم واحد';
  }
  return '$days يومًا';
}
