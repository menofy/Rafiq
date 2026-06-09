import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_medical_report_details_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_medical_report_form_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_report_details_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_report_form_page.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_reports_filters.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_reports_loader.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/reports_hero_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_reports_tab_widgets.dart';

class SpecialistReportsTab extends StatefulWidget {
  const SpecialistReportsTab({super.key});

  @override
  State<SpecialistReportsTab> createState() => _SpecialistReportsTabState();
}

class _SpecialistReportsTabState extends State<SpecialistReportsTab> {
  final SpecialistReportsLoader _reportsLoader =
      SpecialistReportsLoader.fromServiceLocator();

  late Future<List<UnifiedReport>> _future;
  SpecialistReportFilter _filter = SpecialistReportFilter.all;

  @override
  void initState() {
    super.initState();
    _future = _reportsLoader.loadReports();
  }

  Future<void> _refresh() async {
    final nextFuture = _reportsLoader.loadReports();
    setState(() {
      _future = nextFuture;
    });

    await nextFuture;
  }

  void _handleReportTap(UnifiedReport report) {
    if (report.isProgress) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SpecialistReportDetailsPage(
            report: report.toProgressViewData(),
          ),
        ),
      );
      return;
    }

    final medicalReport = report.medicalReport;
    if (medicalReport == null) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpecialistMedicalReportDetailsPage(
          report: medicalReport,
          childName: report.childName,
        ),
      ),
    );
  }

  Future<void> _openCreateProgressReport() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SpecialistReportFormPage()),
    );
    if (!mounted) return;

    if (created == true) {
      await _refresh();
    }
  }

  Future<void> _openCreateMedicalReport() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const SpecialistMedicalReportFormPage(),
      ),
    );
    if (!mounted) return;

    if (created == true) {
      await _refresh();
    }
  }

  Future<void> _showAddReportMenu() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SpecialistAddReportSheet(
        onCreateProgress: () => Navigator.of(context).pop('progress'),
        onUploadMedical: () => Navigator.of(context).pop('medical'),
      ),
    );
    if (!mounted) return;

    if (selected == 'progress') {
      await _openCreateProgressReport();
    } else if (selected == 'medical') {
      await _openCreateMedicalReport();
    }
  }

  void _onFilterChanged(SpecialistReportFilter filter) {
    setState(() {
      _filter = filter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<UnifiedReport>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SpecialistReportsLoadingState();
        }

        final reports = snapshot.data ?? const [];
        final stats = SpecialistReportStats.fromReports(reports);
        final visibleReports = stats.applyFilter(reports, _filter);

        return SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                // Top Bar Section with Menu Action
                SpecialistTopBar(
                  title: 'التقارير',
                  leadingIcon: Icons.add_rounded,
                  onLeadingTap: _showAddReportMenu,
                ),
                const SizedBox(height: 12),

                // Hero Statistics Overview Card
                ReportsHeroCard(
                  totalReports: stats.totalCount,
                  progressCount: stats.progressCount,
                  medicalCount: stats.medicalCount,
                  onCreateProgress: _openCreateProgressReport,
                  onUploadMedical: _openCreateMedicalReport,
                ),
                const SizedBox(height: 14),

                // Filter Selector Card
                SpecialistReportsFilterCard(
                  totalReports: stats.totalCount,
                  progressCount: stats.progressCount,
                  medicalCount: stats.medicalCount,
                  selectedFilter: _filter,
                  onFilterChanged: _onFilterChanged,
                ),
                const SizedBox(height: 18),

                // Dynamic Header displaying results count
                SpecialistReportsResultsHeader(
                  visibleCount: visibleReports.length,
                  onRefresh: _refresh,
                ),
                const SizedBox(height: 12),

                // Dynamic Reports List Widget
                SpecialistReportList(
                  reports: visibleReports,
                  onReportTap: _handleReportTap,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
