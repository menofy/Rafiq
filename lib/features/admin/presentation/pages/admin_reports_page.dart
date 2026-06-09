import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:file_picker/file_picker.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:rafiq_app/features/admin/data/services/child_specialist_relationship_service.dart';

// Modular Refactored Imports
import 'package:rafiq_app/features/admin/presentation/mappers/report_mapper.dart';
import 'package:rafiq_app/features/admin/data/models/reports/report_models.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/create_report_sheet.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/admin_report_card.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/reports_summary_card.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/report_filters_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/reports_pagination.dart';
import 'package:rafiq_app/features/admin/data/services/admin_data_loader.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  static const int _pageSize = 4;

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _showInlineCreateForm = false;
  String? _error;

  List<Child> _children = const [];
  List<SpecialistListItem> _specialists = const [];
  List<AdminReportViewModel> _reports = const [];
  String _selectedFilter = 'الكل';
  int _currentPage = 1;
  AdminReportTargetType _reportTargetType = AdminReportTargetType.child;
  Child? _selectedChildForCreate;
  SpecialistListItem? _selectedSpecialistForCreate;
  final TextEditingController _reportTitleController = TextEditingController();
  final TextEditingController _reportDateController =
      TextEditingController(text: '2026-01-15');
  File? _selectedReportFile;

  void _syncCreateSelectionsForTargetType(AdminReportTargetType targetType) {
    if (targetType == AdminReportTargetType.child) {
      final currentChildId = _selectedChildForCreate?.id;
      var resolvedChild = _selectedChildForCreate;

      if (currentChildId == null) {
        resolvedChild = _children.isNotEmpty ? _children.first : null;
      } else {
        for (final child in _children) {
          if (child.id == currentChildId) {
            resolvedChild = child;
            break;
          }
        }
      }

      _selectedChildForCreate = resolvedChild;

      final linkedSpecialist =
          ChildSpecialistRelationshipService.getSpecialistForChild(
              resolvedChild, _specialists);
      if (linkedSpecialist != null) {
        _selectedSpecialistForCreate = linkedSpecialist;
      } else if (_selectedSpecialistForCreate != null) {
        final currentSpecialistId =
            _selectedSpecialistForCreate!.specialistProfileId.trim();
        final stillExists = _specialists.any(
          (item) => item.specialistProfileId.trim() == currentSpecialistId,
        );
        if (!stillExists) {
          _selectedSpecialistForCreate = ChildSpecialistRelationshipService
              .getPreferredSpecialistForAssignment(
            _specialists,
            _children,
          );
        }
      } else {
        _selectedSpecialistForCreate = ChildSpecialistRelationshipService
            .getPreferredSpecialistForAssignment(
          _specialists,
          _children,
        );
      }

      return;
    }

    final currentSpecialistId =
        _selectedSpecialistForCreate?.specialistProfileId.trim() ?? '';

    SpecialistListItem? resolvedSpecialist;
    if (currentSpecialistId.isNotEmpty) {
      for (final specialist in _specialists) {
        if (specialist.specialistProfileId.trim() == currentSpecialistId) {
          resolvedSpecialist = specialist;
          break;
        }
      }
    }

    resolvedSpecialist ??=
        ChildSpecialistRelationshipService.getPreferredSpecialistForAssignment(
      _specialists,
      _children,
    );
    _selectedSpecialistForCreate = resolvedSpecialist;

    final linkedChildren =
        ChildSpecialistRelationshipService.getChildrenForSpecialist(
            resolvedSpecialist, _children);
    if (linkedChildren.isEmpty) {
      _selectedChildForCreate = null;
      return;
    }

    final currentChildId = _selectedChildForCreate?.id;
    for (final child in linkedChildren) {
      if (child.id == currentChildId) {
        _selectedChildForCreate = child;
        return;
      }
    }

    _selectedChildForCreate = linkedChildren.first;
  }

  void _handleReportTargetTypeChanged(AdminReportTargetType targetType) {
    setState(() {
      _reportTargetType = targetType;
      _syncCreateSelectionsForTargetType(targetType);
    });
  }

  void _handleChildSelectionChanged(Child child) {
    setState(() {
      _selectedChildForCreate = child;
      final linkedSpecialist =
          ChildSpecialistRelationshipService.getSpecialistForChild(
        child,
        _specialists,
      );
      if (linkedSpecialist != null) {
        _selectedSpecialistForCreate = linkedSpecialist;
      }
    });
  }

  void _handleSpecialistSelectionChanged(SpecialistListItem specialist) {
    setState(() {
      _selectedSpecialistForCreate = specialist;

      final linkedChildren =
          ChildSpecialistRelationshipService.getChildrenForSpecialist(
              specialist, _children);
      if (linkedChildren.isEmpty) {
        _selectedChildForCreate = null;
        return;
      }

      final currentChildId = _selectedChildForCreate?.id;
      for (final child in linkedChildren) {
        if (child.id == currentChildId) {
          _selectedChildForCreate = child;
          return;
        }
      }

      _selectedChildForCreate = linkedChildren.first;
    });
  }

  Future<void> _openReportPdf(MedicalReport report) async {
    try {
      final url = await sl<MedicalReportsService>()
          .getMedicalReportDownloadUrl(reportId: report.id);

      if (url.trim().isEmpty) {
        throw Exception('رابط التقرير غير متوفر');
      }

      final uri = Uri.parse(url);

      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('تعذر فتح ملف التقرير');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر فتح التقرير: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _reportTitleController.dispose();
    _reportDateController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _children = const [];
        _specialists = const [];
        _reports = const [];
      } else {
        final result = await AdminDataLoader.loadReportsData();
        final children = result.children;
        final specialists = result.specialists;

        final reports = <AdminReportViewModel>[];

        final futures = children.map((child) async {
          try {
            final page =
                await sl<MedicalReportsService>().getMedicalReportsByChild(
              childId: child.id,
              pageNumber: 1,
              pageSize: 20,
            );

            return page.items
                .map(
                  (report) => ReportMapper.toViewModel(
                    child: child,
                    specialistName: ChildSpecialistRelationshipService
                        .getSpecialistNameForChild(child, specialists),
                    report: report,
                  ),
                )
                .toList();
          } on ApiError {
            return <AdminReportViewModel>[];
          }
        }).toList();

        final results = await Future.wait(futures);

        for (final list in results) {
          reports.addAll(list);
        }

        reports.sort(
          (a, b) => b.report.createdAtUtc.compareTo(a.report.createdAtUtc),
        );

        _children = children;
        _specialists = specialists;
        _syncCreateSelectionsForTargetType(_reportTargetType);
        _reports = reports;
      }
    } on ApiError catch (e) {
      _children = const [];
      _reports = const [];
      _error = e.getDisplayMessage();
    } catch (_) {
      _children = const [];
      _reports = const [];
      _error = 'تعذر تحميل التقارير حاليًا.';
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _currentPage = 1;
    });
  }

  void _toggleInlineCreateForm() {
    if (_children.isEmpty && _specialists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('لا يوجد أطفال أو أخصائيين لإضافة تقرير لهم.')),
      );
      return;
    }

    setState(() {
      _showInlineCreateForm = !_showInlineCreateForm;
      if (_showInlineCreateForm) {
        _reportTitleController.clear();
        _selectedReportFile = null;
        _syncCreateSelectionsForTargetType(_reportTargetType);
      }
    });
  }

  Future<void> _pickReportFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null || result.files.single.path == null || !mounted) {
      return;
    }

    setState(() {
      _selectedReportFile = File(result.files.single.path!);
    });
  }

  Future<void> _submitInlineCreateReport() async {
    debugPrint('انا دخلت دالة اضافة التقرير');
    final title = _reportTitleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اكتب عنوان التقرير.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final selectedSpecialist = _selectedSpecialistForCreate;
      Child? createChild;
      String targetLabel;
      String successMessage;

      if (_reportTargetType == AdminReportTargetType.child) {
        createChild = _selectedChildForCreate;
        if (createChild == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('من فضلك اختر الطفل.')),
          );
          return;
        }

        final linkedSpecialist =
            ChildSpecialistRelationshipService.getSpecialistForChild(
                createChild, _specialists);
        targetLabel = linkedSpecialist == null
            ? 'طفل: ${createChild.fullName}'
            : 'طفل: ${createChild.fullName} - أخصائي: ${linkedSpecialist.fullName}';
        successMessage = 'تم رفع التقرير للطفل ${createChild.fullName} بنجاح.';
      } else {
        if (selectedSpecialist == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('من فضلك اختر الأخصائي.')),
          );
          return;
        }

        final linkedChildren =
            ChildSpecialistRelationshipService.getChildrenForSpecialist(
                selectedSpecialist, _children);
        if (linkedChildren.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'لا يوجد طفل مرتبط بهذا الأخصائي لإنشاء التقرير.',
              ),
            ),
          );
          return;
        }

        final currentChildId = _selectedChildForCreate?.id;
        for (final child in linkedChildren) {
          if (child.id == currentChildId) {
            createChild = child;
            break;
          }
        }

        createChild ??= linkedChildren.first;

        targetLabel =
            'أخصائي: ${selectedSpecialist.fullName} - طفل مرتبط: ${createChild.fullName}';
        successMessage =
            'تم رفع التقرير للأخصائي ${selectedSpecialist.fullName} وربطه بملف الطفل ${createChild.fullName}.';
      }

      final notes =
          '${_reportTitleController.text.trim()} - ${_reportDateController.text.trim()} - $targetLabel';

      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        throw Exception();
      } else {
        if (_selectedReportFile == null) {
          throw ApiError(
            title: 'رفع الملف مطلوب',
            status: 400,
            errors: const ['اختر ملف PDF للتقرير قبل الإرسال.'],
          );
        }

        final uploadedMedia = await sl<MediaService>().uploadFile(
          file: _selectedReportFile!,
          category: MediaCategory.reportFile,
          childId: createChild.id,
          description: title,
        );

        await sl<MedicalReportsService>().createMedicalReport(
          childId: createChild.id,
          mediaId: uploadedMedia.id,
          notes: notes.isEmpty ? title : notes,
        );
        await _loadData();
      }

      if (mounted) {
        setState(() {
          _showInlineCreateForm = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage)),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (e) {
      debugPrint('CREATE REPORT ERROR => $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ERROR: $e')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  List<AdminReportViewModel> get _visibleReports {
    if (_selectedFilter == 'الكل') {
      return _reports;
    }
    return _reports
        .where((report) => report.status == _selectedFilter)
        .toList();
  }

  int get _pageCount =>
      (_visibleReports.length / _pageSize).ceil().clamp(1, 999);

  int get _safeCurrentPage => _currentPage.clamp(1, _pageCount);

  List<AdminReportViewModel> get _pagedReports {
    final start = (_safeCurrentPage - 1) * _pageSize;
    final end = (start + _pageSize).clamp(0, _visibleReports.length);
    if (start >= _visibleReports.length) {
      return const [];
    }
    return _visibleReports.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    final viewportHeight = MediaQuery.of(context).size.height;
    final createFormTopPadding = viewportHeight < 760 ? 28.0 : 72.0;
    final createFormBottomPadding = viewportHeight < 760 ? 18.0 : 36.0;
    final reports = _pagedReports;
    final draftCount = _reports.where((item) => item.status == 'مسودة').length;
    final sentCount = _reports.where((item) => item.status == 'مرسل').length;
    final approvedCount =
        _reports.where((item) => item.status == 'معتمد').length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppSkeletonList(count: 4),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppOfflineBanner(
                  title: 'تعذر تحميل التقارير',
                  message: _error!,
                  onRetry: _loadData,
                ),
              )
            else
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                  children: [
                    AdminTopBar(
                      title: 'التقارير',
                      leadingIcon: Icons.add_rounded,
                      onLeadingTap: _toggleInlineCreateForm,
                    ),
                    const SizedBox(height: 12),
                    ReportsSummaryCard(
                      totalReports: _reports.length,
                      draftCount: draftCount,
                      sentCount: sentCount,
                      approvedCount: approvedCount,
                    ),
                    const SizedBox(height: 12),
                    ReportFiltersSection(
                      selectedFilter: _selectedFilter,
                      onFilterChanged: (filter) {
                        setState(() {
                          _selectedFilter = filter;
                          _currentPage = 1;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    if (reports.isEmpty)
                      const AppEmptyState(
                        title: 'لا توجد تقارير في هذا التصنيف',
                        subtitle: 'جرّب تغيير الفلتر أو إضافة تقرير جديد.',
                        icon: Icons.description_outlined,
                      )
                    else
                      ...reports.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AdminReportCard(
                            item: item,
                            onOpen: () => _openReportPdf(item.report),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (_visibleReports.isNotEmpty)
                      ReportsPagination(
                        currentPage: _safeCurrentPage,
                        onPrevious: _safeCurrentPage > 1
                            ? () => setState(() => _currentPage--)
                            : null,
                        onNext: _safeCurrentPage < _pageCount
                            ? () => setState(() => _currentPage++)
                            : null,
                      ),
                    const SizedBox(height: 12),
                    AdminPrimaryButton(
                      label: 'إنشاء تقرير جديد',
                      icon: Icons.add_rounded,
                      onPressed: _toggleInlineCreateForm,
                    ),
                  ],
                ),
              ),
            if (_showInlineCreateForm)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _toggleInlineCreateForm,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.10),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          createFormTopPadding,
                          AppSpacing.md,
                          createFormBottomPadding,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: GestureDetector(
                              onTap: () {},
                              child: SingleChildScrollView(
                                child: CreateReportSheet(
                                  children: _children,
                                  specialists: _specialists,
                                  reportTargetType: _reportTargetType,
                                  selectedChild: _selectedChildForCreate,
                                  selectedSpecialist:
                                      _selectedSpecialistForCreate,
                                  titleController: _reportTitleController,
                                  dateController: _reportDateController,
                                  selectedImage: _selectedReportFile,
                                  specialistNameForChild: (child) =>
                                      ChildSpecialistRelationshipService
                                          .getSpecialistNameForChild(
                                    child,
                                    _specialists,
                                  ),
                                  onReportTargetTypeChanged:
                                      _handleReportTargetTypeChanged,
                                  onChildChanged: _handleChildSelectionChanged,
                                  onSpecialistChanged:
                                      _handleSpecialistSelectionChanged,
                                  onPickImage: _pickReportFile,
                                  onClose: _toggleInlineCreateForm,
                                  onSubmit: _isSubmitting
                                      ? null
                                      : _submitInlineCreateReport,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (_isSubmitting)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.08),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
