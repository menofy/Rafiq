import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

// Section Imports
import 'package:rafiq_app/features/admin/presentation/widgets/library/create_exercise/exercise_basic_info_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/create_exercise/exercise_type_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/library/create_exercise/exercise_video_section.dart';

class CreateExerciseSheet extends StatelessWidget {
  const CreateExerciseSheet({
    super.key,
    required this.isEditMode,
    required this.nameController,
    required this.descriptionController,
    required this.instructionsController,
    required this.selectedType,
    required this.selectedVideo,
    required this.exerciseTypeOptions,
    required this.isSubmitting,
    required this.onPickVideo,
    required this.onTypeChanged,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController instructionsController;
  final String selectedType;
  final PlatformFile? selectedVideo;
  final List<String> exerciseTypeOptions;
  final bool isSubmitting;
  final VoidCallback onPickVideo;
  final ValueChanged<String> onTypeChanged;
  final VoidCallback onSubmit;
  final bool isEditMode;

  @override
  Widget build(BuildContext context) {
    return _BottomSheetFrame(
      title: isEditMode ? 'تعديل التمرين' : 'إضافة تمرين للمكتبة',
      child: Column(
        children: [
          ExerciseBasicInfoSection(
            nameController: nameController,
            descriptionController: descriptionController,
            instructionsController: instructionsController,
          ),
          const SizedBox(height: 10),
          ExerciseTypeSection(
            selectedType: selectedType,
            exerciseTypeOptions: exerciseTypeOptions,
            onTypeChanged: onTypeChanged,
          ),
          const SizedBox(height: 12),
          ExerciseVideoSection(
            selectedVideo: selectedVideo,
            onPickVideo: onPickVideo,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(isEditMode ? 'حفظ التعديلات' : 'حفظ التمرين'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetFrame extends StatelessWidget {
  const _BottomSheetFrame({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        right: 16,
        left: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: context.adaptiveTextPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
