import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/workspace/helpers/exercise_dialogs.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/exercise_card.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/exercise_form_sheet.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/exercise_type_filter_bar.dart';

class ExerciseLibraryPage extends StatefulWidget {
  const ExerciseLibraryPage({super.key});

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage> {
  static const List<String> _typeFilters = <String>[
    'الكل',
    'علاج طبيعي',
    'تخاطب',
  ];

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;
  String _selectedType = 'الكل';

  List<Exercise> _exercises = const [];

  bool get _isAdmin {
    final role = context.read<AuthCubit>().state.session?.role;
    return role == AuthRole.admin;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _exercises = _fallbackExercises;
      } else {
        final result = await sl<ExercisesService>().getExercises(
          pageNumber: 1,
          pageSize: 100,
          isActive: true,
        );
        _exercises = result.items;
      }
    } on ApiError catch (error) {
      _error = error.getDisplayMessage();
    } catch (_) {
      _error = 'تعذر تحميل التمارين حاليًا.';
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<String?> _uploadDemoVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.gallery);

    if (file == null || !mounted) {
      return null;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        return 'media_${DateTime.now().millisecondsSinceEpoch}';
      }

      final media = await sl<MediaService>().uploadVideo(
        file: File(file.path),
        category: MediaCategory.exerciseDemo,
        description: 'Exercise Demo Upload',
      );
      return media.id;
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
      return null;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر رفع فيديو التمرين.')),
        );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _showExerciseForm({Exercise? existing}) async {
    final result = await showExerciseFormSheet(
      context: context,
      existing: existing,
      onUploadDemoVideo: _uploadDemoVideo,
      isMounted: () => mounted,
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final name = result.name;
      final type = result.exerciseType;
      final description = result.description;
      final mediaId = result.mediaId;
      final isActive = result.isActive;

      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        if (existing == null) {
          final exercise = Exercise(
            id: 'exercise_${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            exerciseType: type,
            description: description.isEmpty ? null : description,
            mediaId: mediaId,
            mediaUrl: 'https://cdn.example.com/$mediaId.mp4',
            mediaThumbnailUrl: null,
            isActive: true,
          );
          _exercises = [exercise, ..._exercises];
        } else {
          _exercises = _exercises
              .map(
                (item) => item.id == existing.id
                    ? Exercise(
                        id: item.id,
                        name: name,
                        exerciseType: type,
                        description: description.isEmpty ? null : description,
                        mediaId: mediaId,
                        mediaUrl: item.mediaUrl,
                        mediaThumbnailUrl: item.mediaThumbnailUrl,
                        isActive: isActive,
                      )
                    : item,
              )
              .toList();
        }
      } else {
        if (existing == null) {
          await sl<ExercisesService>().createExercise(
            name: name,
            exerciseType: type,
            description: description.isEmpty ? null : description,
            mediaId: mediaId,
          );
        } else {
          await sl<ExercisesService>().updateExercise(
            exerciseId: existing.id,
            name: name,
            exerciseType: type,
            description: description.isEmpty ? null : description,
            mediaId: mediaId,
            isActive: isActive,
          );
        }
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                existing == null ? 'تم إنشاء التمرين.' : 'تم تحديث التمرين.'),
          ),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حفظ التمرين حاليًا.')),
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

  Future<void> _deactivateExercise(Exercise exercise) async {
    final confirm =
        await showDeactivateExerciseConfirmation(context, exercise);

    if (confirm != true || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _exercises = _exercises
            .map(
              (item) => item.id == exercise.id
                  ? Exercise(
                      id: item.id,
                      name: item.name,
                      exerciseType: item.exerciseType,
                      description: item.description,
                      mediaId: item.mediaId,
                      mediaUrl: item.mediaUrl,
                      mediaThumbnailUrl: item.mediaThumbnailUrl,
                      isActive: false,
                    )
                  : item,
            )
            .toList();
      } else {
        await sl<ExercisesService>().deleteExercise(exerciseId: exercise.id);
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تعطيل التمرين.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تعطيل التمرين حاليًا.')),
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

  List<Exercise> _visibleExercises() {
    if (_selectedType == 'الكل') {
      return _exercises;
    }

    return _exercises.where((exercise) {
      final type = exercise.exerciseType.trim().toLowerCase();
      if (_selectedType == 'تخاطب') {
        return type.contains('speech') || type.contains('تخاطب');
      }
      return type.contains('physical') ||
          type.contains('physio') ||
          type.contains('upper') ||
          type.contains('core') ||
          type.contains('motor') ||
          type.contains('حرك') ||
          type.contains('علاج');
    }).toList();
  }

  String _renderTypeLabel(String rawType) {
    final normalized = rawType.trim().toLowerCase();
    if (normalized.contains('speech') || normalized.contains('تخاطب')) {
      return 'تخاطب';
    }
    if (normalized.contains('physical') ||
        normalized.contains('physio') ||
        normalized.contains('upper') ||
        normalized.contains('core') ||
        normalized.contains('motor') ||
        normalized.contains('حرك') ||
        normalized.contains('علاج')) {
      return 'علاج طبيعي';
    }
    return rawType;
  }

  Widget? _buildLoadingOverlay() {
    if (!_isSubmitting) {
      return null;
    }

    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.08),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleExercises = _visibleExercises();
    final loadingOverlay = _buildLoadingOverlay();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('مكتبة التمارين'),
          actions: [
            IconButton(
              onPressed: _isLoading ? null : _loadData,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'تحديث',
            ),
          ],
        ),
        floatingActionButton: _isAdmin
            ? FloatingActionButton.extended(
                onPressed: _isSubmitting ? null : _showExerciseForm,
                backgroundColor: AppColor.primaryColor,
                foregroundColor: AppColor.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة تمرين'),
              )
            : null,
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
                child: AppErrorState(
                  title: 'تعذر تحميل التمارين',
                  subtitle: _error!,
                  onAction: _loadData,
                ),
              )
            else if (_exercises.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppEmptyState(
                  title: 'لا توجد تمارين',
                  subtitle: 'ستظهر التمارين فور توفر البيانات.',
                  icon: Icons.fitness_center_rounded,
                ),
              )
            else
              RefreshIndicator(
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xxl,
                  ),
                  children: [
                    ExerciseTypeFilterBar(
                      filters: _typeFilters,
                      selectedType: _selectedType,
                      onSelected: (filter) {
                        setState(() {
                          _selectedType = filter;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (visibleExercises.isEmpty)
                      const AppEmptyState(
                        title: 'لا توجد تمارين في هذا التصنيف',
                        subtitle: 'غيّر الفلتر لرؤية باقي التمارين.',
                        icon: Icons.filter_alt_off_rounded,
                      )
                    else
                      ...visibleExercises.map((exercise) {
                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: ExerciseCard(
                            exercise: exercise,
                            typeLabel:
                                _renderTypeLabel(exercise.exerciseType),
                            showAdminActions: _isAdmin,
                            actionsEnabled: !_isSubmitting,
                            onPlayDemo: () {},
                            onEdit: () =>
                                _showExerciseForm(existing: exercise),
                            onDeactivate: () =>
                                _deactivateExercise(exercise),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            if (loadingOverlay != null) loadingOverlay,
          ],
        ),
      ),
    );
  }
}

final List<Exercise> _fallbackExercises = [
  Exercise(
    id: 'e_1',
    name: 'رفع الذراع',
    exerciseType: 'UpperBody',
    description: 'تمرين لتحسين التحكم في الذراع.',
    mediaId: 'm_11',
    mediaUrl: 'https://cdn.example.com/m_11.mp4',
    mediaThumbnailUrl: null,
    isActive: true,
  ),
  Exercise(
    id: 'e_2',
    name: 'توازن الجذع',
    exerciseType: 'Core',
    description: 'تمرين توازن للجذع أثناء الجلوس.',
    mediaId: 'm_12',
    mediaUrl: 'https://cdn.example.com/m_12.mp4',
    mediaThumbnailUrl: null,
    isActive: true,
  ),
  Exercise(
    id: 'e_3',
    name: 'تمرين النطق الأساسي',
    exerciseType: 'Speech',
    description: 'تمرين مخارج الحروف مع دعم بصري.',
    mediaId: 'm_13',
    mediaUrl: 'https://cdn.example.com/m_13.mp4',
    mediaThumbnailUrl: null,
    isActive: false,
  ),
];
