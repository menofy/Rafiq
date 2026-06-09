import 'package:flutter/material.dart';

class ExerciseBasicInfoSection extends StatelessWidget {
  const ExerciseBasicInfoSection({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.instructionsController,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController instructionsController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _field(nameController, 'اسم التمرين'),
        const SizedBox(height: 10),
        _field(descriptionController, 'وصف التمرين', maxLines: 3),
        const SizedBox(height: 10),
        _field(instructionsController, 'تعليمات إضافية', maxLines: 2),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
