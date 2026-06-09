import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/specialist_cards.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

class SpecialistTopBar extends StatelessWidget {
  const SpecialistTopBar({
    super.key,
    required this.title,
    this.leadingIcon,
    this.onLeadingTap,
  });

  final String title;
  final IconData? leadingIcon;
  final VoidCallback? onLeadingTap;

  @override
  Widget build(BuildContext context) {
    return SpecialistGradientCard(
      child: Row(
        children: [
          if (leadingIcon != null)
            InkWell(
              onTap: onLeadingTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(leadingIcon, color: AppColor.white, size: 20),
              ),
            )
          else
            const SizedBox(width: 36),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              color: AppColor.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

typedef SpecialistSearchField = AppSearchField;
