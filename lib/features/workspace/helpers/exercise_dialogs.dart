import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';

Future<bool?> showDeactivateExerciseConfirmation(
  BuildContext context,
  Exercise exercise,
) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('تعطيل التمرين'),
      content: Text('هل تريد تعطيل التمرين ${exercise.name}؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('تعطيل'),
        ),
      ],
    ),
  );
}
