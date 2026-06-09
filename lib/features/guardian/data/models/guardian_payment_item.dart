import 'package:flutter/material.dart';

class GuardianPaymentItem {
  const GuardianPaymentItem({
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
    required this.statusColor,
  });

  final String title;
  final String amount;
  final String date;
  final String status;
  final Color statusColor;
}
