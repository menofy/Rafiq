import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_base_widgets.dart';

class GuardianAccountHeader extends StatelessWidget {
  const GuardianAccountHeader({
    super.key,
    required this.fullName,
    required this.email,
    required this.imageProvider,
    required this.childrenCountLabel,
    required this.onSettingsTap,
  });

  final String fullName;
  final String email;
  final ImageProvider<Object>? imageProvider;
  final String childrenCountLabel;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return GuardianGradientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onSettingsTap,
                child: const GuardianCircleHeaderIcon(
                  icon: Icons.settings_outlined,
                ),
              ),
              const Spacer(),
              const Text(
                'حسابي',
                style: TextStyle(
                  color: AppColor.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: CircleAvatar(
              radius: 38,
              backgroundColor: Colors.white24,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? const Icon(Icons.person_rounded,
                      color: AppColor.white, size: 42)
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              fullName,
              style: const TextStyle(
                color: AppColor.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              email,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                childrenCountLabel,
                style: const TextStyle(
                  color: AppColor.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
