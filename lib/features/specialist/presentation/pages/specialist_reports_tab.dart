import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/widgets/app_state_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_report_details_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_report_form_page.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';

enum _ReportFilter { all, progress, medical }

class SpecialistReportsTab extends StatefulWidget {
  const SpecialistReportsTab({super.key});

  @override
  State<SpecialistReportsTab> createState() => _SpecialistReportsTabState();
}

class _SpecialistReportsTabState extends State<SpecialistReportsTab> {
  late Future<List<_UnifiedReport>> _future;
  _ReportFilter _filter = _ReportFilter.all;

  @override
  void initState() {
    super.initState();
    _future = _loadReports();
  }

  Future<List<_UnifiedReport>> _loadReports() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) return [];

    try {
      final childrenResult =
          await sl<ChildrenService>().getChildren(pageSize: 20);
      final children = childrenResult.items
          .where((e) =>
              e.specialistProfileId != null &&
              e.specialistProfileId!.trim().isNotEmpty)
          .toList();

      final List<_UnifiedReport> reports = [];

      for (final child in children) {
        try {
          final progress = await sl<ProgressReportsService>()
              .getProgressReportsByChild(childId: child.id, pageSize: 10);
          for (final item in progress.items) {
            reports.add(
              _UnifiedReport(
                id: item.id,
                childName: child.fullName,
                date: item.createdAtUtc.toLocal(),
                type: 'تقرير تقدم',
                summary: item.summary.trim().isEmpty
                    ? 'تم إنشاء تقرير متابعة علاجي.'
                    : item.summary,
                score: item.improvementPercentage.round().clamp(0, 100),
              ),
            );
          }
        } catch (_) {}

        try {
          final medical = await sl<MedicalReportsService>()
              .getMedicalReportsByChild(childId: child.id, pageSize: 10);
          for (final item in medical.items) {
            reports.add(
              _UnifiedReport(
                id: item.id,
                childName: child.fullName,
                date: item.createdAtUtc.toLocal(),
                type: 'تقرير طبي',
                summary: (item.notes ?? '').trim().isEmpty
                    ? 'تم رفع ملف طبي لهذا الطفل.'
                    : item.notes!,
                score: 100,
              ),
            );
          }
        } catch (_) {}
      }

      reports.sort((a, b) => b.date.compareTo(a.date));
      return reports;
    } on ApiError {
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _loadReports();
    });
  }

  Future<void> _openCreateReport() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SpecialistReportFormPage()),
    );
    if (created == true) _refresh();
  }

  void _showAddReportMenu() {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero),
            ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu(
      context: context,
      position: position,
      items: [
        PopupMenuItem<String>(
          value: 'progress',
          child: Row(
            children: [
              const Icon(Icons.trending_up_rounded,
                  color: AppColor.primaryColor, size: 20),
              const SizedBox(width: 12),
              const Text('تقرير تقدم علاجي'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'medical',
          child: Row(
            children: [
              const Icon(Icons.file_upload_outlined,
                  color: AppColor.primaryColor, size: 20),
              const SizedBox(width: 12),
              const Text('رفع تقرير طبي'),
            ],
          ),
        ),
      ],
    ).then((value) async {
      if (value == 'progress') {
        await _openCreateReport();
      } else if (value == 'medical') {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('رفع التقارير الطبية قريباً')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_UnifiedReport>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        final allReports = snapshot.data ?? [];
        final visible = _filter == _ReportFilter.all
            ? allReports
            : allReports
                .where((e) => _filter == _ReportFilter.progress
                    ? e.type == 'تقرير تقدم'
                    : e.type == 'تقرير طبي')
                .toList();

        final progressCount =
            allReports.where((e) => e.type == 'تقرير تقدم').length;
        final medicalCount =
            allReports.where((e) => e.type == 'تقرير طبي').length;

        return SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                SpecialistTopBar(
                  title: 'التقارير',
                  leadingIcon: Icons.add_rounded,
                  onLeadingTap: _showAddReportMenu,
                ),
                const SizedBox(height: 12),
                SpecialistGradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('إجمالي التقارير',
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 6),
                      Text('${allReports.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text('تقدم $progressCount • طبية $medicalCount',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _filterChip('الكل', _ReportFilter.all),
                    const SizedBox(width: 8),
                    _filterChip('تقارير تقدم', _ReportFilter.progress),
                    const SizedBox(width: 8),
                    _filterChip('تقارير طبية', _ReportFilter.medical),
                  ],
                ),
                const SizedBox(height: 14),
                if (visible.isEmpty)
                  const AppEmptyState(
                      title: 'لا توجد تقارير',
                      subtitle: 'قم بإنشاء تقرير جديد أو رفع تقرير طبي')
                else
                  ...visible
                      .asMap()
                      .entries
                      .map((entry) {
                        final index = entry.key;
                        final report = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnimatedOpacity(
                            opacity: 1,
                            duration: Duration(
                                milliseconds: 300 + (index * 50).clamp(0, 600)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) => SpecialistReportDetailsPage(
                                        report: report.toLegacy())));
                              },
                              child: _PremiumReportCard(report: report),
                            ),
                          ),
                        );
                      }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _filterChip(String text, _ReportFilter value) {
    final selected = _filter == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColor.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColor.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
            border: !selected
                ? Border.all(
                    color: AppColor.primaryColor.withValues(alpha: 0.2),
                  )
                : null,
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: selected ? Colors.white : AppColor.primaryColor,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UnifiedReport {
  const _UnifiedReport(
      {required this.id,
      required this.childName,
      required this.date,
      required this.type,
      required this.summary,
      required this.score});
  final String id;
  final String childName;
  final DateTime date;
  final String type;
  final String summary;
  final int score;

  SpecialistReportViewData toLegacy() {
    return SpecialistReportViewData(
      reportId: id,
      childId: '',
      childName: childName,
      date: date,
      summary: summary,
      score: score,
      fromDate: '',
      toDate: '',
      sessionFrequency: 0,
      accuracyTrendsJson: '',
    );
  }
}

class _PremiumReportCard extends StatelessWidget {
  const _PremiumReportCard({required this.report});
  final _UnifiedReport report;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: report.type == 'تقرير تقدم'
                      ? const Color(0xFFEAF4F3)
                      : const Color(0xFFFEF3E2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  report.type == 'تقرير تقدم'
                      ? Icons.trending_up_rounded
                      : Icons.description_outlined,
                  color: report.type == 'تقرير تقدم'
                      ? AppColor.primaryColor
                      : const Color(0xFFE8B547),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(report.type,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 17)),
                    const SizedBox(height: 4),
                    Text(report.childName,
                        style: TextStyle(
                            color: context.adaptiveTextSecondary, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                        '${report.date.day}/${report.date.month}/${report.date.year}',
                        style: TextStyle(
                            color: context.adaptiveTextSecondary,
                            fontSize: 11)),
                  ],
                ),
              ),
              SpecialistStatusChip(
                label: '${report.score}%',
                color: AppColor.primaryColor.withValues(alpha: 0.12),
                textColor: AppColor.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(report.summary,
              style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  height: 1.6,
                  fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          LinearProgressIndicator(
              value: report.score / 100,
              borderRadius: BorderRadius.circular(20)),
        ],
      ),
    );
  }
}

class SpecialistReportViewData {
  const SpecialistReportViewData(
      {required this.reportId,
      required this.childId,
      required this.childName,
      required this.date,
      required this.summary,
      required this.score,
      required this.fromDate,
      required this.toDate,
      required this.sessionFrequency,
      required this.accuracyTrendsJson});
  final String reportId;
  final String childId;
  final String childName;
  final DateTime date;
  final String summary;
  final int score;
  final String fromDate;
  final String toDate;
  final int sessionFrequency;
  final String accuracyTrendsJson;
}
