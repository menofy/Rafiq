import 'package:flutter/material.dart';

class GuardianReportItem {
  const GuardianReportItem({
    required this.title,
    required this.type,
    required this.date,
    required this.status,
    required this.statusColor,
  });

  final String title;
  final String type;
  final String date;
  final String status;
  final Color statusColor;
}
