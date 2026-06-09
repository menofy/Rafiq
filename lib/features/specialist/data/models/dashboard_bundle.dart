import 'mini_appointment.dart';
import 'mini_child.dart';

class DashboardBundle {
  const DashboardBundle({
    required this.specialistName,
    this.sessionsToday,
    this.assignedChildren,
    this.reportsCount,
    this.completionRate,
    required this.latestChildren,
    required this.todayAppointments,
  });

  final String specialistName;
  final int? sessionsToday;
  final int? assignedChildren;
  final int? reportsCount;
  final int? completionRate;
  final List<MiniChild> latestChildren;
  final List<MiniAppointment> todayAppointments;

  String get sessionsTodayLabel => sessionsToday?.toString() ?? '--';
  String get assignedChildrenLabel => assignedChildren?.toString() ?? '--';
  String get reportsCountLabel => reportsCount?.toString() ?? '--';
  String get completionRateLabel =>
      completionRate != null ? '$completionRate%' : '--';

  factory DashboardBundle.placeholder() {
    return const DashboardBundle(
      specialistName: 'الأخصائي',
      latestChildren: [],
      todayAppointments: [],
    );
  }
}
