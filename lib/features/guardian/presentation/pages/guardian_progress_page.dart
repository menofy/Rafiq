import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';
import 'package:rafiq_app/features/guardian/data/services/file_download_service.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/progress/guardian_progress_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/progress/guardian_progress_state.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class GuardianProgressPage extends StatefulWidget {
  const GuardianProgressPage({
    super.key,
    this.initialChildId,
  });

  final String? initialChildId;

  @override
  State<GuardianProgressPage> createState() => _GuardianProgressPageState();
}

class _GuardianProgressPageState extends State<GuardianProgressPage> {
  late final ProgressReportsService _progressReportsService =
      sl<ProgressReportsService>();

  void _selectChild(BuildContext context, String? childId) {
    context.read<GuardianProgressCubit>().selectChild(childId);
  }

  Child? _findChildById(String childId, List<Child> children) {
    for (final child in children) {
      if (child.id.trim() == childId.trim()) {
        return child;
      }
    }
    return null;
  }

  Child? _selectedChild(GuardianProgressLoaded state) {
    final selectedId = state.selectedChildId?.trim();
    if (selectedId == null || selectedId.isEmpty) {
      return state.children.length == 1 ? state.children.first : null;
    }
    return _findChildById(selectedId, state.children);
  }

  List<ProgressReport> _visibleReports(GuardianProgressLoaded state) {
    final selectedId = state.selectedChildId?.trim();
    if (selectedId == null || selectedId.isEmpty) {
      return state.reports;
    }

    return state.reports
        .where((report) => report.childId.trim() == selectedId)
        .toList(growable: false);
  }

  String _selectedLabel(GuardianProgressLoaded state) {
    final selectedChild = _selectedChild(state);
    if (selectedChild != null) {
      return selectedChild.fullName;
    }

    return state.children.length > 1 ? 'كل الأطفال' : 'الطفل';
  }

  Future<void> _downloadProgress(String reportId) async {
    final url = await _progressReportsService.getProgressReportDownloadUrl(
      reportId: reportId,
    );

    if (url.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رابط تحميل التقرير غير متوفر حاليًا.')),
      );
      return;
    }

    if (!mounted) return;

    final progressController = StreamController<double>();

    unawaited(
      GuardianDownloadUI.showProgressDialog(context, progressController.stream),
    );

    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      final fileName = 'progress_report_$reportId.pdf';
      final fileDownloadService = FileDownloadService();

      final filePath = await fileDownloadService.downloadFile(
        url: url,
        fileName: fileName,
        onProgress: (progress) {
          progressController.add(progress);
        },
      );

      if (mounted) {
        navigator.pop();
      }

      if (!mounted) return;

      GuardianDownloadUI.showSuccessSnackbar(
        context: context,
        filePath: filePath,
        successMessage: 'تم حفظ تقرير التقدم بنجاح',
      );
    } catch (e) {
      if (mounted) {
        navigator.pop();
      }

      if (!mounted) return;
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'تعذر تحميل تقرير التقدم: ${e.toString().replaceAll('Exception: ', '')}',
          ),
        ),
      );
    } finally {
      await progressController.close();
    }
  }

  Widget _buildStatCard(String title, String value) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    ProgressReport report,
    GuardianProgressLoaded state,
  ) {
    final matchedChild = _findChildById(report.childId, state.children);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'تقرير متابعة #${report.id}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          if (matchedChild != null) ...[
            const SizedBox(height: 6),
            Text(
              matchedChild.fullName,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'نسبة التحسن: ${report.improvementPercentage.toStringAsFixed(0)}%',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 6),
          Text(
            '${report.createdAtUtc.day}/${report.createdAtUtc.month}/${report.createdAtUtc.year}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 10),
          GuardianPrimaryButton(
            label: 'تحميل التقرير',
            onPressed: () => _downloadProgress(report.id),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildLoadedContent(
    BuildContext context,
    GuardianProgressLoaded state,
  ) {
    final visibleReports = _visibleReports(state);
    final selectedChild = _selectedChild(state);
    final highestImprovement = visibleReports.isEmpty
        ? null
        : visibleReports
            .map((report) => report.improvementPercentage)
            .reduce((left, right) => left > right ? left : right);

    return [
      if (state.children.length > 1)
        GuardianChildSelector(
          children: state.children,
          selectedChildId: state.selectedChildId,
          showAllOption: true,
          onSelected: (childId) => _selectChild(context, childId),
        )
      else
        GuardianFilterPill(
          label: _selectedLabel(state),
          selected: true,
        ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _buildStatCard('عدد التقارير', visibleReports.length.toString()),
          _buildStatCard(
            'أعلى نسبة تحسن',
            highestImprovement != null
                ? '${highestImprovement.toStringAsFixed(0)}%'
                : '--',
          ),
        ],
      ),
      const SizedBox(height: 18),
      if (visibleReports.isEmpty)
        GuardianEmptyStateWidget(
          title: selectedChild == null
              ? 'لا توجد تقارير تقدم حاليًا'
              : 'لا توجد تقارير تقدم للطفل المحدد',
          subtitle: 'سيقوم الأخصائي بمشاركة تقارير تقدم طفلك فور إعدادها.',
          icon: Icons.trending_up_rounded,
        )
      else
        ...visibleReports.map((report) => _buildProgressCard(report, state)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GuardianProgressCubit>()
        ..loadData(preferredChildId: widget.initialChildId),
      child: BlocBuilder<GuardianProgressCubit, GuardianProgressState>(
        builder: (context, state) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              appBar: AppBar(
                title: const Text('تقدم الطفل'),
                centerTitle: true,
              ),
              body: RefreshIndicator(
                onRefresh: () async {
                  await context.read<GuardianProgressCubit>().loadData();
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state is GuardianProgressInitial ||
                        state is GuardianProgressLoading)
                      const GuardianLoadingStateWidget()
                    else if (state is GuardianProgressError)
                      GuardianErrorStateWidget(
                        title: 'تعذر تحميل تقارير التقدم',
                        subtitle: 'يرجى التحقق من اتصالك والمحاولة مرة أخرى.',
                        onRetry: () =>
                            context.read<GuardianProgressCubit>().loadData(),
                      )
                    else if (state is GuardianProgressLoaded)
                      ..._buildLoadedContent(context, state),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
