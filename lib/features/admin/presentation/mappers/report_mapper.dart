import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/features/admin/data/models/reports/report_models.dart';

class ReportMapper {
  static String deriveStatus(MedicalReport report) {
    final note = report.notes?.trim() ?? '';

    if (note.contains('مسودة')) return 'مسودة';
    if (note.contains('اعتماد')) return 'معتمد';

    return 'مرسل';
  }

  static String deriveType(MedicalReport report) {
    final note = report.notes?.trim() ?? '';

    if (note.contains('خطة')) return 'خطة علاجية';
    if (note.contains('متابعة')) return 'تقرير متابعة';
    if (note.contains('تقييم')) return 'تقرير تقييم';

    return 'تقرير طبي';
  }

  static bool showQuickActionsForReport(MedicalReport report) {
    final note = report.notes?.trim() ?? '';
    return note.contains('متابعة') || note.contains('أسبوع');
  }

  static AdminReportViewModel toViewModel({
    required Child child,
    required String specialistName,
    required MedicalReport report,
  }) {
    return AdminReportViewModel(
      childName: child.fullName,
      specialistName: specialistName,
      report: report,
      status: deriveStatus(report),
      type: deriveType(report),
      showQuickActions: showQuickActionsForReport(report),
    );
  }
}
