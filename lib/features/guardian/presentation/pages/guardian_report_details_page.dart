import 'package:flutter/material.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class GuardianReportDetailsPage extends StatefulWidget {
  const GuardianReportDetailsPage({
    super.key,
    required this.report,
  });

  final MedicalReport report;

  @override
  State<GuardianReportDetailsPage> createState() =>
      _GuardianReportDetailsPageState();
}

class _GuardianReportDetailsPageState extends State<GuardianReportDetailsPage> {
  late final MedicalReportsService _medicalReportsService =
      sl<MedicalReportsService>();

  bool _downloading = false;

  Widget _infoCard(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GuardianDetailRow(label: title, value: value),
    );
  }

  Future<void> _downloadReport() async {
    setState(() {
      _downloading = true;
    });

    try {
      final url = await _medicalReportsService.getMedicalReportDownloadUrl(
        reportId: widget.report.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            url.isEmpty
                ? 'لم يتم العثور على رابط التحميل.'
                : 'رابط التحميل: $url',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فشل تحميل التقرير'),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _downloading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;

    final reportDate =
        '${report.createdAtUtc.day}/${report.createdAtUtc.month}/${report.createdAtUtc.year}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
              report.notes?.isNotEmpty == true ? report.notes! : 'تقرير طبي'),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: GuardianSurfaceCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        report.notes?.isNotEmpty == true
                            ? report.notes!
                            : 'تقرير طبي',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reportDate,
                        style: const TextStyle(color: AppColor.textSecondary),
                      ),
                      const Divider(height: 30),
                      _infoCard('نوع التقرير', 'تقرير طبي'),
                      _infoCard('الحالة', 'متاح'),
                      _infoCard('رقم التقرير', report.id),
                      const SizedBox(height: 16),
                      const Text(
                        'ملاحظات التقرير',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        report.notes?.isNotEmpty == true
                            ? report.notes!
                            : 'لا توجد ملاحظات مرفقة مع هذا التقرير.',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          height: 1.7,
                          color: AppColor.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2FAFA),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'الملف الطبي',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColor.primaryColor,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                                'يمكنك تحميل ملف التقرير الطبي من الزر بالأسفل.'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GuardianOutlineButton(
                      label: 'مشاركة',
                      icon: Icons.share_outlined,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('سيتم تفعيل المشاركة لاحقًا'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: GuardianPrimaryButton(
                      label: _downloading ? 'جارٍ التحميل...' : 'تحميل PDF',
                      onPressed: () {
                        if (_downloading) return;
                        _downloadReport();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
