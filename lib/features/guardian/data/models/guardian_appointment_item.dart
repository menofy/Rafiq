import 'package:flutter/material.dart';

class GuardianAppointmentItem {
  const GuardianAppointmentItem({
    required this.name,
    required this.subtitle,
    required this.date,
    required this.time,
    required this.mode,
    required this.modeColor,
    required this.accent,
    required this.icon,
    this.status = 'مجدول',
    this.specialistName,
    this.specialistRole,
    this.note,
    this.timelineLabel,
  });

  final String name;
  final String subtitle;
  final String date;
  final String time;
  final String mode;
  final Color modeColor;
  final Color accent;
  final IconData icon;
  final String status;
  final String? specialistName;
  final String? specialistRole;
  final String? note;
  final String? timelineLabel;
}
