import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/features/guardian/data/services/exercise_reminder_manager.dart';
import 'package:rafiq_app/core/services/treatment_plans_service.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';

/// Bootstraps the reminder system on app start.
/// Loads exercises and schedules reminders once per day.
/// Safe to call multiple times — per-exercise dedup handles duplicates.
class ReminderBootstrap {
  static Future<void> initReminders() async {
    try {
      final authStorage = AuthStorage();
      await authStorage.ensureReady();

      final token = authStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        debugPrint('REMINDER_BOOTSTRAP => no auth token, skipping');
        return;
      }

      final parentProfileId = authStorage.getParentProfileId();
      if (parentProfileId == null || parentProfileId.isEmpty) {
        debugPrint('REMINDER_BOOTSTRAP => no parent profile, skipping');
        return;
      }

      final childrenService = sl<ChildrenService>();
      final treatmentPlansService = sl<TreatmentPlansService>();
      final exercisesService = sl<ExercisesService>();
      final reminderManager = sl<ExerciseReminderManager>();

      // Load children
      final childrenResult = await childrenService.getChildren(
        parentProfileId: parentProfileId,
        pageNumber: 1,
        pageSize: 10,
      );

      if (childrenResult.items.isEmpty) {
        debugPrint('REMINDER_BOOTSTRAP => no children found');
        return;
      }

      // Load exercise library to resolve names
      final exerciseLibrary = await exercisesService.getExercises(
        pageNumber: 1,
        pageSize: 100,
      );
      final exerciseNamesById = <String, String>{
        for (final exercise in exerciseLibrary.items)
          exercise.id.trim(): exercise.name.trim(),
      };

      var totalProcessed = 0;

      for (final child in childrenResult.items) {
        try {
          final plansResult = await treatmentPlansService.getTreatmentPlansByChild(
            childId: child.id,
            pageNumber: 1,
            pageSize: 20,
          );

          final seenExerciseIds = <String>{};
          final reminderInfos = <ExerciseReminderInfo>[];

          for (final plan in plansResult.items.where((item) => item.isActive)) {
            for (final assigned in plan.exercises) {
              final exerciseId = assigned.exerciseId.trim();
              if (!seenExerciseIds.add(exerciseId)) {
                continue;
              }

              final resolvedName = exerciseNamesById[exerciseId] ?? '';
              final fallbackName = assigned.exerciseName.trim();

              reminderInfos.add(
                ExerciseReminderInfo(
                  exerciseId: assigned.exerciseId,
                  exerciseName: resolvedName.isNotEmpty
                      ? resolvedName
                      : fallbackName.isNotEmpty
                          ? fallbackName
                          : 'تمرين علاجي',
                ),
              );
            }
          }

          if (reminderInfos.isEmpty) {
            continue;
          }

          await reminderManager.scheduleRemindersForExercises(
            childId: child.id,
            exercises: reminderInfos,
          );

          totalProcessed += reminderInfos.length;
        } catch (e) {
          debugPrint('REMINDER_BOOTSTRAP_CHILD_ERROR(${child.id}) => $e');
        }
      }

      debugPrint('REMINDER_BOOTSTRAP => processed $totalProcessed exercises');
    } catch (e) {
      debugPrint('REMINDER_BOOTSTRAP_ERROR => $e');
    }
  }
}
