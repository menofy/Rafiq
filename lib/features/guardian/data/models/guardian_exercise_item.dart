import 'package:flutter/material.dart';

class GuardianExerciseItem {
  const GuardianExerciseItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.duration,
    required this.icon,
    required this.progress,
    required this.actionLabel,
    required this.actionColor,
    required this.rating,
  });

  final String title;
  final String subtitle;
  final String category;
  final String duration;
  final IconData icon;
  final double progress;
  final String actionLabel;
  final Color actionColor;
  final String rating;
}
