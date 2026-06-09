import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/features/guardian/data/services/file_download_service.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class ReportDownloadHelper {
  static Future<void> downloadReport({
    required BuildContext context,
    required MedicalReport report,
    required MedicalReportsService medicalReportsService,
  }) async {
    final url = await medicalReportsService.getMedicalReportDownloadUrl(
      reportId: report.id,
    );

    if (url.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('رابط تحميل التقرير غير متوفر حاليًا.'),
        ),
      );
      return;
    }

    final progressController = StreamController<double>();

    unawaited(
      GuardianDownloadUI.showProgressDialog(
        context,
        progressController.stream,
      ),
    );

    try {
      final filePath = await FileDownloadService().downloadFile(
        url: url,
        fileName: 'medical_report_${report.id}.pdf',
        onProgress: progressController.add,
      );

      if (context.mounted) {
        Navigator.of(context).pop();

        GuardianDownloadUI.showSuccessSnackbar(
          context: context,
          filePath: filePath,
          successMessage: 'تم حفظ التقرير بنجاح',
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذر تحميل التقرير: ${e.toString().replaceAll('Exception: ', '')}',
            ),
          ),
        );
      }
    } finally {
      await progressController.close();
    }
  }
}
