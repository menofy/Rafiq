import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

/// A labelled field container used in the medical report form.
class MedicalFieldShell extends StatelessWidget {
  const MedicalFieldShell({
    super.key,
    required this.label,
    required this.icon,
    required this.child,
  });

  final String label;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppFieldShell(label: label, icon: icon, child: child);
  }
}

/// A numbered step indicator pill used in the medical report form header.
class MedicalStepPill extends StatelessWidget {
  const MedicalStepPill({
    super.key,
    required this.step,
    required this.label,
    required this.icon,
  });

  final String step;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border:
            Border.all(color: context.adaptiveStroke.withValues(alpha: 0.75)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  color: AppColor.primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 15, color: AppColor.primaryColor),
        ],
      ),
    );
  }
}
