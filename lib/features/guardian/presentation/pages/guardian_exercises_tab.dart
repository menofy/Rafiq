import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_exercise_item.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_exercise_session_page.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/features/guardian/data/services/exercise_reminder_manager.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/exercises/guardian_exercises_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/exercises/guardian_exercises_state.dart';

class GuardianExercisesTab extends StatefulWidget {
  const GuardianExercisesTab({super.key});

  @override
  State<GuardianExercisesTab> createState() => _GuardianExercisesTabState();
}

class _GuardianExercisesTabState extends State<GuardianExercisesTab>
    with AutomaticKeepAliveClientMixin {
  final ExerciseReminderManager _reminderManager =
      sl<ExerciseReminderManager>();
  static const List<String> _filters = ['الكل', 'علاج طبيعي', 'تخاطب'];
  String _selectedFilter = 'الكل';

  @override
  bool get wantKeepAlive => true;

  Future<void> _scheduleRemindersForChildren(
    List<GuardianAssignedExercise> exercises,
  ) async {
    if (exercises.isEmpty) return;

    final exercisesByChildId = <String, List<GuardianAssignedExercise>>{};
    for (final exercise in exercises) {
      exercisesByChildId
          .putIfAbsent(exercise.childId, () => <GuardianAssignedExercise>[])
          .add(exercise);
    }

    for (final entry in exercisesByChildId.entries) {
      final seenExerciseIds = <String>{};
      final reminderInfos = entry.value
          .where((exercise) => seenExerciseIds.add(exercise.exerciseId.trim()))
          .map(
            (exercise) => ExerciseReminderInfo(
              exerciseId: exercise.exerciseId,
              exerciseName: exercise.name,
            ),
          )
          .toList(growable: false);

      await _reminderManager.scheduleRemindersForExercises(
        childId: entry.key,
        exercises: reminderInfos,
      );
    }
  }

  Map<String, String> _childNamesById(GuardianExercisesLoaded state) {
    return <String, String>{
      for (final child in state.children) child.id: child.fullName.trim(),
    };
  }

  List<GuardianAssignedExercise> _filteredItems(
    GuardianExercisesLoaded state,
  ) {
    final selectedChildId = state.selectedChildId?.trim();
    final childExercises = selectedChildId == null || selectedChildId.isEmpty
        ? state.exercises
        : state.exercises
            .where((exercise) => exercise.childId == selectedChildId)
            .toList(growable: false);

    if (_selectedFilter == 'الكل') return childExercises;

    return childExercises
        .where((e) => e.exerciseType.trim() == _selectedFilter)
        .toList(growable: false);
  }

  GuardianExerciseItem _mapExercise(
    GuardianAssignedExercise e,
    Map<String, String> childNamesById,
  ) {
    final childName = childNamesById[e.childId]?.trim() ?? '';
    final planSummary =
        'التكرارات ${e.expectedReps} × ${e.sets} • ${e.dailyFrequency} مرات يوميًا';
    final subtitle = e.description.trim().isNotEmpty
        ? '${e.description}\n$planSummary'
        : planSummary;

    return GuardianExerciseItem(
      title: childNamesById.length > 1 && childName.isNotEmpty
          ? '${e.name} • $childName'
          : e.name,
      subtitle: subtitle,
      category: e.exerciseType,
      duration: '10 دقائق',
      icon: Icons.play_circle_outline_rounded,
      progress: 0.0,
      actionLabel: 'ابدأ',
      actionColor: AppColor.primaryColor,
      rating: '—',
    );
  }

  void _openExerciseSession(
      BuildContext context, GuardianAssignedExercise exercise) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GuardianExerciseSessionPage(
          exercise: exercise,
        ),
      ),
    );
  }

  List<Widget> _buildExercisesList(GuardianExercisesLoaded state) {
    final exercises = _filteredItems(state);

    if (exercises.isEmpty) {
      return [
        const GuardianEmptyStateWidget(
          title: 'لا توجد تمارين ضمن هذا التصنيف',
          subtitle: 'سيقوم الأخصائي بإضافة تمارين مناسبة قريبًا.',
          icon: Icons.fitness_center_rounded,
        ),
      ];
    }

    final childNamesById = _childNamesById(state);

    return exercises.map((e) {
      final mapped = _mapExercise(e, childNamesById);

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: GuardianExerciseLibraryCard(
          item: mapped,
          onPressed: () => _openExerciseSession(context, e),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocProvider(
      create: (_) => sl<GuardianExercisesCubit>()..loadData(),
      child: BlocConsumer<GuardianExercisesCubit, GuardianExercisesState>(
        listenWhen: (previous, current) {
          return current is GuardianExercisesLoaded &&
              (previous is! GuardianExercisesLoaded ||
                  previous.exercises != current.exercises);
        },
        listener: (context, state) {
          if (state is GuardianExercisesLoaded) {
            _scheduleRemindersForChildren(state.exercises);
          }
        },
        builder: (context, state) {
          final loadedState = state is GuardianExercisesLoaded ? state : null;
          final exercises = loadedState == null
              ? const <GuardianAssignedExercise>[]
              : _filteredItems(loadedState);
          final hasLoadedExercises =
              loadedState != null && exercises.isNotEmpty;

          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await context.read<GuardianExercisesCubit>().loadData();
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                children: [
                  const GuardianTopBar(
                    title: 'مكتبة التمارين',
                    leadingIcon: Icons.filter_list_rounded,
                  ),
                  const SizedBox(height: 12),
                  const GuardianSearchField(hint: 'ابحث عن تمرين'),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters.map((filter) {
                        final selected = filter == _selectedFilter;

                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: InkWell(
                            onTap: () {
                              if (selected) return;
                              setState(() {
                                _selectedFilter = filter;
                              });
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: GuardianFilterPill(
                              label: filter,
                              selected: selected,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  GuardianGradientCard(
                    radius: 22,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white24,
                              child: Icon(
                                Icons.monitor_heart_outlined,
                                color: AppColor.white,
                              ),
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('تقدم اليوم',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  hasLoadedExercises
                                      ? '${exercises.length}'
                                      : '--',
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
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: hasLoadedExercises ? 0.5 : 0,
                            minHeight: 8,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF98F5E1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _selectedFilter == 'الكل'
                        ? 'جميع التمارين'
                        : 'تمارين $_selectedFilter',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 22),
                  ),
                  const SizedBox(height: 14),
                  if (state is GuardianExercisesInitial ||
                      state is GuardianExercisesLoading)
                    const GuardianLoadingStateWidget()
                  else if (state is GuardianExercisesError)
                    GuardianErrorStateWidget(
                      title: 'لا توجد تمارين متصلة حاليًا',
                      subtitle: 'سيتم عرض مكتبة التمارين فور تشغيل الخادم.',
                      onRetry: () =>
                          context.read<GuardianExercisesCubit>().loadData(),
                    )
                  else if (state is GuardianExercisesLoaded)
                    ..._buildExercisesList(state),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
