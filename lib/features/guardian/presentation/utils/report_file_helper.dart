import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/features/specialist/data/services/specialist_medical_reports_service.dart';

class ReportFileHelper {
  static Future<String?> prepareReportFile({
    required MedicalReportsService medicalReportsService,
    required MedicalReport report,
  }) async {
    try {
      final url = await medicalReportsService.getMedicalReportDownloadUrl(
        reportId: report.id,
      );

      if (url.trim().isEmpty) return null;

      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/medical_report_${report.id}.pdf';

      await Dio().download(url, filePath);

      return filePath;
    } catch (_) {
      return null;
    }
  }
}
