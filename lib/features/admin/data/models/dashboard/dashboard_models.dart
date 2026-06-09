import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

/// Dashboard data model for the admin dashboard
class DashboardViewModel {
  const DashboardViewModel({
    required this.totalUsers,
    required this.todaySessions,
    required this.pendingReports,
    required this.activeIssues,
    required this.apiHealth,
    required this.signalRState,
    required this.queueJobs,
    required this.recentActivities,
    required this.loadedAt,
  });

  final int totalUsers;
  final int todaySessions;
  final int pendingReports;
  final int activeIssues;
  final String apiHealth;
  final String signalRState;
  final String queueJobs;
  final List<String> recentActivities;
  final DateTime loadedAt;

  bool get hasOperationalAlert => activeIssues > 0 || pendingReports > 10;

  factory DashboardViewModel.fallback() {
    return DashboardViewModel(
      totalUsers: 0,
      todaySessions: 0,
      pendingReports: 0,
      activeIssues: 0,
      apiHealth: 'مستقر',
      signalRState: 'مغلق',
      queueJobs: '0',
      recentActivities: const [
        'لا توجد أنشطة حديثة حاليًا.',
      ],
      loadedAt: DateTime.now(),
    );
  }
}

/// Dashboard tone/health indicator
enum DashboardTone { healthy, warning, critical }

/// Determine the dashboard tone based on data
DashboardTone dashboardTone(DashboardViewModel data) {
  final health = data.apiHealth.toLowerCase();
  if (data.activeIssues > 0 ||
      health.contains('critical') ||
      health.contains('حرج') ||
      health.contains('down') ||
      health.contains('failed')) {
    return DashboardTone.critical;
  }
  if (data.pendingReports > 10 ||
      health.contains('warning') ||
      health.contains('تحذير')) {
    return DashboardTone.warning;
  }
  return DashboardTone.healthy;
}

/// Get label for the given tone
String toneLabel(DashboardTone tone) {
  switch (tone) {
    case DashboardTone.healthy:
      return 'مستقر';
    case DashboardTone.warning:
      return 'تحت المراقبة';
    case DashboardTone.critical:
      return 'يحتاج تدخل';
  }
}

/// Get color for the given tone
Color toneColor(DashboardTone tone) {
  switch (tone) {
    case DashboardTone.healthy:
      return const Color(0xFF12B76A);
    case DashboardTone.warning:
      return const Color(0xFFF59E0B);
    case DashboardTone.critical:
      return AppColor.error;
  }
}
