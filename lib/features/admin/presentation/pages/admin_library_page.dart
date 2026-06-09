import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';

// Refactored Imports
import 'package:rafiq_app/features/admin/presentation/mappers/exercise_mapper.dart';
import 'package:rafiq_app/features/admin/data/models/library/exercise_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_feedback_helper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/exercise_library_card.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/library_pagination.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/create_exercise/create_exercise_sheet.dart';

class AdminLibraryPage extends StatefulWidget {
  const AdminLibraryPage({super.key});

  @override
  State<AdminLibraryPage> createState() => _AdminLibraryPageState();
}

class _AdminLibraryPageState extends State<AdminLibraryPage> {
  static const int _exercisePageSize = 4;

  bool _isLoading = true;
  bool _isSubmitting = false;

  List<ExerciseCardData> _exerciseItems = const [];

  int _exercisePage = 1;

  final TextEditingController _exerciseNameController = TextEditingController();
  final TextEditingController _exerciseDescriptionController =
      TextEditingController();
  final TextEditingController _exerciseInstructionsController =
      TextEditingController();

  String _selectedExerciseType = 'علاج طبيعي';
  String? _editingExerciseId;
  PlatformFile? _selectedExerciseVideo;

  final List<String> _exerciseTypeOptions = [
    'علاج طبيعي',
    'UpperBody',
    'LowerBody',
    'Breathing',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _exerciseNameController.dispose();
    _exerciseDescriptionController.dispose();
    _exerciseInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    List<ExerciseCardData> exercises = [];

    if (!AppConstants.useMockAuth && AppConfig.isApiConfigured) {
      try {
        final exercisesPage = await sl<ExercisesService>().getExercises(
          pageNumber: 1,
          pageSize: 50,
          isActive: true,
        );

        for (final ex in exercisesPage.items) {
          debugPrint('TYPE_FROM_API => ${ex.exerciseType}');

          if (!_exerciseTypeOptions.contains(ex.exerciseType)) {
            _exerciseTypeOptions.add(ex.exerciseType);
          }
        }

        exercises = exercisesPage.items
            .map(ExerciseMapper.mapExercise)
            .toList(growable: false);
      } catch (_) {}
    }

    if (!mounted) return;

    setState(() {
      _exerciseItems = exercises;
      _exercisePage = 1;
      _isLoading = false;
    });
  }

  void _resetExerciseForm() {
    _exerciseNameController.clear();
    _exerciseDescriptionController.clear();
    _exerciseInstructionsController.clear();
    _selectedTypeToInitial();
    _selectedExerciseVideo = null;
  }

  void _selectedTypeToInitial() {
    if (_exerciseTypeOptions.isNotEmpty) {
      _selectedExerciseType = _exerciseTypeOptions.first;
    }
  }

  Future<void> _pickExerciseVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedExerciseVideo = result.files.first;
      });
    }
  }

  List<ExerciseCardData> get _pagedExercises {
    final start = (_exercisePage - 1) * _exercisePageSize;
    final end =
        (_exercisePage * _exercisePageSize).clamp(0, _exerciseItems.length);
    return _exerciseItems.sublist(start, end);
  }

  int get _exercisePageCount {
    if (_exerciseItems.isEmpty) return 1;
    return (_exerciseItems.length / _exercisePageSize).ceil();
  }

  void _changePage(int delta) {
    final next = _exercisePage + delta;
    if (next < 1 || next > _exercisePageCount) return;
    setState(() => _exercisePage = next);
  }

  Future<void> _submitExercise() async {
    if (_exerciseNameController.text.trim().isEmpty) return;

    if (_editingExerciseId == null &&
        (_selectedExerciseVideo == null ||
            _selectedExerciseVideo!.path == null)) {
      return;
    }

    final isEditMode = _editingExerciseId != null;
    setState(() => _isSubmitting = true);

    try {
      String? mediaId;

      if (_selectedExerciseVideo != null &&
          _selectedExerciseVideo!.path != null) {
        final uploadResult = await sl<MediaService>().uploadVideo(
          file: File(_selectedExerciseVideo!.path!),
          category: MediaCategory.exerciseDemo,
        );
        mediaId = uploadResult.id;
      }

      if (_editingExerciseId == null) {
        await sl<ExercisesService>().createExercise(
          name: _exerciseNameController.text.trim(),
          exerciseType: _selectedExerciseType,
          description: _exerciseDescriptionController.text.trim(),
          mediaId: mediaId!,
        );
      } else {
        await sl<ExercisesService>().updateExercise(
          exerciseId: _editingExerciseId!,
          name: _exerciseNameController.text.trim(),
          exerciseType: _selectedExerciseType,
          description: _exerciseDescriptionController.text.trim(),
          mediaId: mediaId,
        );
      }

      if (!mounted) return;

      Navigator.pop(context);
      _resetExerciseForm();
      _editingExerciseId = null;
      await _loadData();

      if (!mounted) return;

      AdminFeedbackHelper.showSuccess(
        context,
        isEditMode
            ? 'تم تحديث التمرين بنجاح.'
            : 'تم رفع التمرين وسيظهر تلقائيًا لكل الأخصائيين.',
      );
    } catch (e) {
      if (!mounted) return;

      AdminFeedbackHelper.showError(
        context,
        isEditMode ? 'تعذر تحديث التمرين: $e' : 'تعذر رفع التمرين: $e',
      );
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  void _showAddExerciseSheet({ExerciseCardData? editingItem}) {
    if (editingItem == null) {
      _editingExerciseId = null;
      _resetExerciseForm();
    } else {
      _editingExerciseId = editingItem.id;
      _exerciseNameController.text = editingItem.title;
      _exerciseDescriptionController.text =
          editingItem.subtitle == 'تمرين علاجي' ? '' : editingItem.subtitle;
      _selectedExerciseType =
          _exerciseTypeOptions.contains(editingItem.exerciseType)
              ? editingItem.exerciseType
              : _exerciseTypeOptions.isNotEmpty
                  ? _exerciseTypeOptions.first
                  : 'علاج طبيعي';
      _selectedExerciseVideo = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateExerciseSheet(
        nameController: _exerciseNameController,
        descriptionController: _exerciseDescriptionController,
        instructionsController: _exerciseInstructionsController,
        selectedType: _selectedExerciseType,
        selectedVideo: _selectedExerciseVideo,
        exerciseTypeOptions: _exerciseTypeOptions,
        isSubmitting: _isSubmitting,
        onPickVideo: _pickExerciseVideo,
        onTypeChanged: (v) => setState(() => _selectedExerciseType = v),
        onSubmit: _submitExercise,
        isEditMode: _editingExerciseId != null,
      ),
    );
  }

  Future<void> _deactivateExercise(ExerciseCardData item) async {
    final shouldDeactivate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تعطيل التمرين'),
          content: Text(
            'هل تريد تعطيل "${item.title}"؟ سيختفي من المكتبة العامة ولن يظهر للأخصائيين عند اختيار التمارين الجديدة.',
            textAlign: TextAlign.right,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: const Text('تعطيل'),
            ),
          ],
        );
      },
    );

    if (shouldDeactivate != true) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await sl<ExercisesService>().updateExercise(
        exerciseId: item.id,
        isActive: false,
      );
      await _loadData();

      if (!mounted) return;

      AdminFeedbackHelper.showSuccess(
        context,
        'تم تعطيل التمرين "${item.title}" وإخفاؤه من المكتبة.',
      );
    } catch (e) {
      if (!mounted) return;

      AdminFeedbackHelper.showError(
        context,
        'تعذر تعطيل التمرين: $e',
      );
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColor.primaryColor,
          onPressed: _showAddExerciseSheet,
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: _isLoading
            ? const SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: AppSkeletonList(count: 4),
                ),
              )
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    110,
                  ),
                  child: AnimatedSwitcher(
                    duration:
                        context.accessibleDuration(AppMotionDurations.normal),
                    child: _buildDashboard(context),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return ListView(
      key: const ValueKey('library_dashboard'),
      children: [
        Text(
          'المكتبة العلاجية',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: context.adaptiveTextPrimary,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'دور الأدمن هنا هو إدارة مكتبة التمارين العامة فقط. أي تمرين جديد سيظهر تلقائيًا لكل الأخصائيين، وهم المسؤولون بعد ذلك عن الإسناد والخطط العلاجية.',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: context.adaptiveTextSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        if (_pagedExercises.isEmpty)
          const Center(child: Text('لا توجد تمارين مرفوعة حاليًا')),
        ..._pagedExercises.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ExerciseLibraryCard(
              item: item,
              onEditTap: () => _showAddExerciseSheet(editingItem: item),
              onDeleteTap: () => _deactivateExercise(item),
            ),
          ),
        ),
        LibraryPagination(
          currentPage: _exercisePage,
          canGoNext: _exercisePage < _exercisePageCount,
          canGoPrevious: _exercisePage > 1,
          onNext: () => _changePage(1),
          onPrevious: () => _changePage(-1),
        ),
      ],
    );
  }
}
