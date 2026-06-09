import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/features/specialist/data/services/services.dart';
import 'package:url_launcher/url_launcher.dart';

class SpecialistMedicalReportFileOpenException implements Exception {
  const SpecialistMedicalReportFileOpenException(this.message);

  final String message;
}

class SpecialistMedicalReportFileOpener {
  const SpecialistMedicalReportFileOpener({
    required MedicalReportsService medicalReportsService,
  }) : _medicalReportsService = medicalReportsService;

  factory SpecialistMedicalReportFileOpener.fromServiceLocator() {
    return SpecialistMedicalReportFileOpener(
      medicalReportsService: sl<MedicalReportsService>(),
    );
  }

  final MedicalReportsService _medicalReportsService;

  Future<void> openReportFile({required String reportId}) async {
    final url = await _medicalReportsService.getMedicalReportDownloadUrl(
      reportId: reportId,
    );
    final trimmedUrl = url.trim();

    if (trimmedUrl.isEmpty) {
      throw const SpecialistMedicalReportFileOpenException(
        'رابط التقرير غير متوفر',
      );
    }

    final launched = await launchUrl(
      Uri.parse(trimmedUrl),
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      throw const SpecialistMedicalReportFileOpenException(
        'تعذر فتح ملف التقرير',
      );
    }
  }
}
