import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_medical_report_details_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_medical_report_file_opener.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_file_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_hero_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_info_row.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_info_row.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_metric_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_notes_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistMedicalReportDetailsPage extends StatefulWidget {
  const SpecialistMedicalReportDetailsPage({
    super.key,
    required this.report,
    required this.childName,
  });

  final MedicalReport report;
  final String childName;

  @override
  State<SpecialistMedicalReportDetailsPage> createState() =>
      _SpecialistMedicalReportDetailsPageState();
}

class _SpecialistMedicalReportDetailsPageState
    extends State<SpecialistMedicalReportDetailsPage> {
  final SpecialistMedicalReportFileOpener _fileOpener =
      SpecialistMedicalReportFileOpener.fromServiceLocator();

  bool _openingFile = false;

  Future<void> _openReportFile() async {
    setState(() => _openingFile = true);

    try {
      await _fileOpener.openReportFile(reportId: widget.report.id);
    } on SpecialistMedicalReportFileOpenException catch (error) {
      if (!mounted) return;
      _showOpenError(error.message);
    } on ApiError catch (error) {
      if (!mounted) return;
      _showOpenError(error.getDisplayMessage());
    } catch (error) {
      if (!mounted) return;
      _showOpenError(error.toString());
    } finally {
      if (mounted) {
        setState(() => _openingFile = false);
      }
    }
  }

  void _showOpenError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تعذر فتح التقرير: $message')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = SpecialistMedicalReportDetailsData.fromReport(
      report: widget.report,
      childName: widget.childName,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('تفاصيل التقرير الطبي'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MedicalReportDetailsHeroCard(data: details),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: MedicalReportDetailsMetricCard(
                  title: 'حالة الملف',
                  value: 'متاح',
                  subtitle: 'جاهز للعرض',
                  icon: Icons.verified_rounded,
                  color: Color(0xFF12B76A),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MedicalReportDetailsMetricCard(
                  title: 'رقم التقرير',
                  value: details.report.id,
                  subtitle: 'مرجع داخلي',
                  icon: Icons.tag_rounded,
                  color: const Color(0xFFE8B547),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SpecialistSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'بيانات التقرير',
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                const MedicalReportDetailsInfoRow(
                  label: 'نوع التقرير',
                  value: 'تقرير طبي',
                ),
                MedicalReportDetailsInfoRow(
                  label: 'تاريخ الإضافة',
                  value: details.reportDateLabel,
                ),
                const MedicalReportDetailsInfoRow(
                  label: 'الحالة',
                  value: 'متاح للعرض والتحميل',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MedicalReportDetailsNotesCard(notes: details.notesLabel),
          const SizedBox(height: 16),
          const MedicalReportDetailsFileCard(),
          const SizedBox(height: 20),
          SpecialistPrimaryButton(
            label: _openingFile ? 'جارٍ فتح الملف...' : 'فتح ملف التقرير',
            icon: Icons.open_in_new_rounded,
            onPressed: () {
              if (_openingFile) return;
              _openReportFile();
            },
          ),
        ],
      ),
    );
  }
}
