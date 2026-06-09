import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';

class GuardianProgressData {
  final List<Child> children;
  final List<ProgressReport> reports;

  const GuardianProgressData({
    required this.children,
    required this.reports,
  });
}
