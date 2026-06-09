import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

/// Get color for status value
Color dashboardStatusColor(String value) {
  final normalized = value.toLowerCase();
  if (normalized.contains('مستقر') ||
      normalized.contains('متصل') ||
      normalized.contains('healthy') ||
      normalized.contains('ok')) {
    return const Color(0xFF12B76A);
  }
  if (normalized.contains('جاري') ||
      normalized.contains('تحذير') ||
      normalized.contains('warning')) {
    return const Color(0xFFF59E0B);
  }
  if (normalized.contains('مغلق') ||
      normalized.contains('منقطع') ||
      normalized.contains('critical') ||
      normalized.contains('down') ||
      normalized.contains('failed') ||
      normalized.contains('error')) {
    return AppColor.error;
  }
  return AppColor.primaryColor;
}
