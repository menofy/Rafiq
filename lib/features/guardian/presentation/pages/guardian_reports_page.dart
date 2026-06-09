import 'package:flutter/material.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_report_details_page.dart';
import 'package:rafiq_app/features/guardian/presentation/utils/report_file_helper.dart';
import 'package:rafiq_app/features/guardian/presentation/utils/report_download_helper.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:async';

class GuardianReportsPage extends StatefulWidget {
  const GuardianReportsPage({
    super.key,
    this.initialChildId,
  });

  final String? initialChildId;

  @override
  State<GuardianReportsPage> createState() => _GuardianReportsPageState();
}

class _GuardianReportsPageState extends State<GuardianReportsPage> {
  late final ChildrenService _childrenService = sl<ChildrenService>();
  late final MedicalReportsService _medicalReportsService =
      sl<MedicalReportsService>();

  bool _isLoading = true;
  bool _backendConnected = true;
  String? _selectedChildId;

  List<Child> _children = [];
  List<MedicalReport> _reports = [];

  @override
  void initState() {
    super.initState();
    _selectedChildId = widget.initialChildId?.trim().isEmpty ?? true
        ? null
        : widget.initialChildId!.trim();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final childrenResult = await _childrenService.getChildren();

      final currentParentId = AuthStorage().getParentProfileId() ?? '';

      final loadedChildren = childrenResult.items
          .where((child) => child.parentProfileId == currentParentId)
          .toList();

      final List<MedicalReport> loadedReports = [];

      for (final child in loadedChildren) {
        try {
          final reportsResult =
              await _medicalReportsService.getMedicalReportsByChild(
            childId: child.id,
          );
          loadedReports.addAll(reportsResult.items);
        } catch (_) {}
      }

      loadedReports.sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));

      if (!mounted) return;

      setState(() {
        _children = loadedChildren;
        _selectedChildId = _resolveSelectedChildId(loadedChildren);
        _reports = loadedReports;
        _backendConnected = true;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _backendConnected = false;
        _isLoading = false;
      });
    }
  }

  GuardianReportItem _mapReport(MedicalReport report) {
    final matchedChild = _findChildById(report.childId);
    final childLabel = matchedChild?.fullName.trim() ?? 'الطفل';
    final reportTitle = report.notes?.trim().isNotEmpty == true
        ? report.notes!.trim()
        : 'تقرير طبي';

    return GuardianReportItem(
      title: reportTitle,
      type: _selectedChildId == null && _children.length > 1
          ? 'تقرير طبي • $childLabel'
          : childLabel,
      date:
          '${report.createdAtUtc.day}/${report.createdAtUtc.month}/${report.createdAtUtc.year}',
      status: 'متاح',
      statusColor: AppColor.primaryColor,
    );
  }

  String? _resolveSelectedChildId(List<Child> children) {
    final currentSelectedId = _selectedChildId?.trim();
    if (currentSelectedId != null && currentSelectedId.isNotEmpty) {
      final matchedCurrent =
          children.any((child) => child.id.trim() == currentSelectedId);
      if (matchedCurrent) {
        return currentSelectedId;
      }
    }

    return children.length == 1 ? children.first.id : null;
  }

  void _selectChild(String? childId) {
    final normalizedChildId = childId?.trim();
    final resolvedChildId =
        normalizedChildId == null || normalizedChildId.isEmpty
            ? null
            : normalizedChildId;

    if (resolvedChildId == _selectedChildId) {
      return;
    }

    setState(() {
      _selectedChildId = resolvedChildId;
    });
  }

  Child? _findChildById(String childId) {
    for (final child in _children) {
      if (child.id.trim() == childId.trim()) {
        return child;
      }
    }
    return null;
  }

  Child? get _selectedChild {
    final selectedId = _selectedChildId?.trim();
    if (selectedId == null || selectedId.isEmpty) {
      return _children.length == 1 ? _children.first : null;
    }
    return _findChildById(selectedId);
  }

  List<MedicalReport> get _visibleReports {
    final selectedId = _selectedChildId?.trim();
    if (selectedId == null || selectedId.isEmpty) {
      return _reports;
    }

    return _reports
        .where((report) => report.childId.trim() == selectedId)
        .toList(growable: false);
  }

  Future<void> _shareReportFile(MedicalReport report) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final filePath = await ReportFileHelper.prepareReportFile(
      medicalReportsService: _medicalReportsService,
      report: report,
    );

    if (filePath == null) {
      if (!mounted) return;
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('تعذر مشاركة التقرير')),
      );
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        text: 'مشاركة التقرير الطبي',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleReports = _visibleReports;
    final selectedChild = _selectedChild;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('التقارير الطبية'),
          centerTitle: true,
        ),
        body: RefreshIndicator(
          onRefresh: _loadReports,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GuardianGradientCard(
                radius: 22,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.description_outlined,
                          color: AppColor.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('إجمالي التقارير',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          _backendConnected ? '${visibleReports.length}' : '--',
                          style: const TextStyle(
                            color: AppColor.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_children.length > 1) ...[
                GuardianChildSelector(
                  children: _children,
                  selectedChildId: _selectedChildId,
                  showAllOption: true,
                  onSelected: _selectChild,
                ),
                const SizedBox(height: 16),
              ],
              if (_isLoading)
                const GuardianLoadingStateWidget()
              else if (!_backendConnected)
                GuardianErrorStateWidget(
                  title: 'تعذر تحميل التقارير الطبية',
                  subtitle: 'يرجى التحقق من اتصالك والمحاولة مرة أخرى.',
                  onRetry: _loadReports,
                )
              else if (visibleReports.isEmpty)
                GuardianEmptyStateWidget(
                  title: selectedChild == null
                      ? 'لا توجد تقارير طبية حاليًا'
                      : 'لا توجد تقارير طبية للطفل المحدد',
                  subtitle:
                      'سيقوم الأخصائي بمشاركة التقارير الطبية الرسمية هنا فور صدورها.',
                  icon: Icons.description_outlined,
                )
              else
                ...visibleReports.map((report) {
                  final item = _mapReport(report);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GuardianReportCard(
                      item: item,
                      onShare: () => _shareReportFile(report),
                      onDownload: () => ReportDownloadHelper.downloadReport(
                        context: context,
                        report: report,
                        medicalReportsService: _medicalReportsService,
                      ),
                      onOpen: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GuardianReportDetailsPage(
                              report: report,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
