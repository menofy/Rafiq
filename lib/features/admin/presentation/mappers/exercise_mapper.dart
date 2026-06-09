import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/features/admin/presentation/utils/exercise_type_helper.dart';
import 'package:rafiq_app/features/admin/data/models/library/exercise_models.dart';

class ExerciseMapper {
  static ExerciseCardData mapExercise(Exercise exercise) {
    return ExerciseCardData(
      id: exercise.id,
      title: exercise.name.trim().isNotEmpty ? exercise.name.trim() : 'تمرين',
      subtitle: exercise.description?.trim().isNotEmpty == true
          ? exercise.description!.trim()
          : 'تمرين علاجي',
      ratingLabel: exercise.isActive ? 'نشط' : 'غير نشط',
      imageUrl: exercise.mediaThumbnailUrl?.trim().isNotEmpty == true
          ? exercise.mediaThumbnailUrl!.trim()
          : null,
      videoUrl: exercise.mediaUrl.trim().isNotEmpty ? exercise.mediaUrl : null,
      exerciseType: exercise.exerciseType,
      icon: ExerciseTypeHelper.iconForType(exercise.exerciseType),
    );
  }
}
