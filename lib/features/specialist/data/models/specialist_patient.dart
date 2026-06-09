import 'package:flutter/material.dart';

class SpecialistPatient {
  const SpecialistPatient({
    required this.id,
    required this.name,
    required this.age,
    required this.diagnosis,
    this.parentName,
    this.parentPhone,
    required this.progress,
    required this.sessionsCount,
    this.status,
    required this.nextSession,
    this.lastReport,
    this.color,
    this.reportsCount,
  });

  final String id;
  final String name;
  final String age;
  final String diagnosis;
  final String? parentName;
  final String? parentPhone;
  final int progress;
  final int sessionsCount;
  final String? status;
  final String nextSession;
  final String? lastReport;
  final Color? color;
  final int? reportsCount;
}
