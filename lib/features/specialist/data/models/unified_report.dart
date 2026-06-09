import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'specialist_report_view_data.dart';

enum UnifiedReportType { progress, medical }

class UnifiedReport {
  UnifiedReport.progress({
    required ProgressReport report,
    required this.childName,
  })  : id = report.id,
        date = report.createdAtUtc.toLocal(),
        progressReport = report,
        medicalReport = null,
        kind = UnifiedReportType.progress;

  UnifiedReport.medical({
    required MedicalReport report,
    required this.childName,
  })  : id = report.id,
        date = report.createdAtUtc.toLocal(),
        progressReport = null,
        medicalReport = report,
        kind = UnifiedReportType.medical;

  final String id;
  final String childName;
  final DateTime date;
  final UnifiedReportType kind;
  final ProgressReport? progressReport;
  final MedicalReport? medicalReport;

  bool get isProgress => kind == UnifiedReportType.progress;
  bool get isMedical => kind == UnifiedReportType.medical;

  String get typeLabel => isProgress ? 'تقرير تقدم' : 'تقرير طبي';

  String get summary {
    if (isProgress) {
      final text = progressReport?.summary.trim() ?? '';
      return text.isEmpty ? 'تم إنشاء تقرير متابعة علاجي.' : text;
    }

    final text = medicalReport?.notes?.trim() ?? '';
    return text.isEmpty ? 'تم رفع ملف طبي لهذا الطفل.' : text;
  }

  int? get score {
    if (!isProgress) return null;
    return progressReport!.improvementPercentage.round().clamp(0, 100);
  }

  int get sessionFrequency => progressReport?.sessionFrequency ?? 0;

  String get dateLabel => '${date.day}/${date.month}/${date.year}';

  String get periodLabel {
    if (!isProgress) return '';
    final fromDate = progressReport?.fromDate.trim() ?? '';
    final toDate = progressReport?.toDate.trim() ?? '';
    if (fromDate.isEmpty || toDate.isEmpty) return '';
    return '$fromDate ← $toDate';
  }

  SpecialistReportViewData toProgressViewData() {
    final report = progressReport!;
    return SpecialistReportViewData(
      reportId: report.id,
      childId: report.childId,
      childName: childName,
      date: report.createdAtUtc.toLocal(),
      summary: summary,
      score: report.improvementPercentage.round().clamp(0, 100),
      fromDate: report.fromDate,
      toDate: report.toDate,
      sessionFrequency: report.sessionFrequency,
      accuracyTrendsJson: report.accuracyTrendsJson,
    );
  }
}
