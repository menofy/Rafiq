import 'package:flutter/material.dart';

class ExerciseTypeSection extends StatelessWidget {
  const ExerciseTypeSection({
    super.key,
    required this.selectedType,
    required this.exerciseTypeOptions,
    required this.onTypeChanged,
  });

  final String selectedType;
  final List<String> exerciseTypeOptions;
  final ValueChanged<String> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedType,
      items: exerciseTypeOptions
          .map((e) => DropdownMenuItem(
                value: e,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    e,
                    textAlign: TextAlign.right,
                  ),
                ),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) onTypeChanged(v);
      },
      decoration: const InputDecoration(
        labelText: 'تصنيف التمرين',
        border: OutlineInputBorder(),
      ),
    );
  }
}
