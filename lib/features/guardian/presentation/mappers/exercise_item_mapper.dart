import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_exercise_item.dart';

class ExerciseItemMapper {
  static GuardianExerciseItem map(
    GuardianAssignedExercise exercise,
  ) {
    final planSummary =
        'التكرارات ${exercise.expectedReps} × ${exercise.sets} • ${exercise.dailyFrequency} مرات يوميًا';
    final subtitle = exercise.description.trim().isNotEmpty
        ? '${exercise.description}\n$planSummary'
        : planSummary;

    return GuardianExerciseItem(
      title: exercise.name,
      subtitle: subtitle,
      category: exercise.exerciseType,
      duration: '10 دقائق',
      icon: Icons.play_circle_outline_rounded,
      progress: 0.45,
      actionLabel: 'ابدأ',
      actionColor: AppColor.primaryColor,
      rating: '4.8',
    );
  }
}
