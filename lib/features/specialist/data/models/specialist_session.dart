import 'package:flutter/material.dart';

class SpecialistSession {
  const SpecialistSession({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.specialistName,
    required this.specialty,
    required this.date,
    required this.time,
    required this.mode,
    required this.status,
    required this.duration,
    required this.note,
    required this.color,
  });

  final String id;
  final String patientId;
  final String patientName;
  final String specialistName;
  final String specialty;
  final String date;
  final String time;
  final String mode;
  final String status;
  final String duration;
  final String note;
  final Color color;
}
