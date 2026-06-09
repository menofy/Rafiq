import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class ReportsPagination extends StatelessWidget {
  const ReportsPagination({
    super.key,
    required this.currentPage,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentPage;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ReportsPaginationButton(
            icon: Icons.chevron_right_rounded,
            onTap: onPrevious,
          ),
          const SizedBox(width: AppSpacing.lg),
          Text(
            '$currentPage',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          _ReportsPaginationButton(
            icon: Icons.chevron_left_rounded,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _ReportsPaginationButton extends StatelessWidget {
  const _ReportsPaginationButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color:
              onTap == null ? context.adaptiveSurface : const Color(0xFFEFFFF8),
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap == null
                ? context.adaptiveStroke
                : const Color(0xFFD7F4E8),
          ),
        ),
        child: Icon(
          icon,
          color: onTap == null
              ? context.adaptiveTextSecondary.withValues(alpha: 0.45)
              : AppColor.primaryColor,
        ),
      ),
    );
  }
}
