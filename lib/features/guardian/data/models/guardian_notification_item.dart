import 'package:flutter/material.dart';

class GuardianNotificationItem {
  const GuardianNotificationItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color accent;
}
