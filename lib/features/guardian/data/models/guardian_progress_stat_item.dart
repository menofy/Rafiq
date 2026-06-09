import 'package:flutter/material.dart';

class GuardianProgressStatItem {
  const GuardianProgressStatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}
