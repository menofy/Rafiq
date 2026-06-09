import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';

class GuardianReportsData {
  final List<Child> children;
  final List<MedicalReport> reports;

  const GuardianReportsData({
    required this.children,
    required this.reports,
  });
}
