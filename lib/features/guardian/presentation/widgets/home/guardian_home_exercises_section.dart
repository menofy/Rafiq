import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/exercise_item_mapper.dart';

class GuardianHomeExercisesSection extends StatelessWidget {
  const GuardianHomeExercisesSection({
    super.key,
    required this.children,
    required this.exercises,
    required this.selectedChildId,
    required this.backendConnected,
    required this.onExerciseTap,
  });

  final List<Child> children;
  final List<GuardianAssignedExercise> exercises;
  final String? selectedChildId;
  final bool backendConnected;
  final ValueChanged<GuardianAssignedExercise> onExerciseTap;

  Child? _findChildById(List<Child> children, String childId) {
    for (final child in children) {
      if (child.id == childId) {
        return child;
      }
    }
    return null;
  }

  Widget _buildWaitingCard(String title, String subtitle) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Child? getSelectedChild(String? id) {
      final selectedId = id?.trim();
      if (selectedId != null && selectedId.isNotEmpty) {
        return _findChildById(children, selectedId) ??
            (children.isEmpty ? null : children.first);
      }
      return children.isEmpty ? null : children.first;
    }

    final selectedChild = getSelectedChild(selectedChildId);
    final selectedExercises = selectedChild == null
        ? exercises
        : exercises
            .where((exercise) => exercise.childId == selectedChild.id)
            .toList(growable: false);

    if (!backendConnected) {
      return _buildWaitingCard(
        'لا توجد تمارين متصلة حاليًا',
        'سيتم عرض التمارين اليومية بعد مزامنة الخطط العلاجية.',
      );
    }

    if (selectedExercises.isEmpty) {
      return _buildWaitingCard(
        selectedChild == null
            ? 'لا توجد تمارين بعد'
            : 'لا توجد تمارين للطفل المحدد بعد',
        selectedChild == null
            ? 'سيقوم الأخصائي بإضافة الخطة العلاجية لتظهر هنا تلقائيًا.'
            : 'سيقوم الأخصائي بإضافة أو تحديث الخطة العلاجية لهذا الطفل لتظهر هنا.',
      );
    }

    return Column(
      children: selectedExercises.take(3).map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onExerciseTap(item),
            child: GuardianHomeExerciseCard(
              item: ExerciseItemMapper.map(item),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}
