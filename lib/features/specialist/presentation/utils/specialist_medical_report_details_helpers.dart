import 'package:rafiq_app/core/models/reports/medical_report.dart';

class SpecialistMedicalReportDetailsData {
  const SpecialistMedicalReportDetailsData({
    required this.report,
    required this.childName,
    required this.reportDateLabel,
    required this.notesLabel,
  });

  final MedicalReport report;
  final String childName;
  final String reportDateLabel;
  final String notesLabel;

  factory SpecialistMedicalReportDetailsData.fromReport({
    required MedicalReport report,
    required String childName,
  }) {
    final notes = report.notes?.trim() ?? '';

    return SpecialistMedicalReportDetailsData(
      report: report,
      childName: childName,
      reportDateLabel: _formatDate(report.createdAtUtc),
      notesLabel:
          notes.isEmpty ? 'لا توجد ملاحظات مرفقة مع هذا التقرير.' : notes,
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
