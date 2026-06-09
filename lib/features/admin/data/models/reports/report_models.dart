import 'package:rafiq_app/core/models/reports/medical_report.dart';

enum AdminReportTargetType { child, specialist }

class AdminReportViewModel {
  const AdminReportViewModel({
    required this.childName,
    required this.specialistName,
    required this.report,
    required this.status,
    required this.type,
    this.showQuickActions = false,
  });

  final String childName;
  final String specialistName;
  final MedicalReport report;
  final String status;
  final String type;
  final bool showQuickActions;
}
