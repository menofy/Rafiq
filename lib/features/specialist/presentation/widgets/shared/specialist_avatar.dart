import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

class SpecialistAvatar extends StatelessWidget {
  const SpecialistAvatar({
    super.key,
    this.size = 48,
    this.color = AppColor.primaryColor,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(Icons.person_rounded, color: color, size: size * 0.55),
    );
  }
}
