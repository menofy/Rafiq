import 'package:flutter/material.dart';

class ExerciseCardData {
  const ExerciseCardData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.ratingLabel,
    required this.imageUrl,
    required this.videoUrl,
    required this.exerciseType,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String ratingLabel;
  final String? imageUrl;
  final String? videoUrl;
  final String exerciseType;
  final IconData icon;
}
