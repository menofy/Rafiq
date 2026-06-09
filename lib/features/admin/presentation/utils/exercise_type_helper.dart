import 'package:flutter/material.dart';

class ExerciseTypeHelper {
  static IconData iconForType(String type) {
    if (type.contains('تنفس')) return Icons.air;
    if (type.contains('تواصل')) return Icons.record_voice_over_rounded;
    if (type.contains('توازن')) return Icons.balance_rounded;
    if (type.contains('حركي')) return Icons.accessibility_new_rounded;
    return Icons.fitness_center_rounded;
  }
}
