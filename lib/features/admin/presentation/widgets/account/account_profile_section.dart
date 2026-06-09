import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class AccountProfileSection extends StatelessWidget {
  const AccountProfileSection({
    required this.displayName,
    required this.email,
    required this.roleLabel,
    required this.imageProvider,
    required this.isSaving,
    required this.onPickImage,
    required this.onSaveImage,
    super.key,
  });

  final String displayName;
  final String email;
  final String roleLabel;
  final ImageProvider<Object>? imageProvider;
  final bool isSaving;
  final VoidCallback onPickImage;
  final VoidCallback onSaveImage;

  @override
  Widget build(BuildContext context) {
    return AdminSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _SectionTitle(
            title: 'الملف المهني',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 68,
                      backgroundColor: AppColor.primaryColor,
                      backgroundImage: imageProvider,
                      child: imageProvider == null
                          ? const Icon(
                              Icons.camera_alt_outlined,
                              size: 42,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    Positioned(
                      right: 4,
                      bottom: 0,
                      child: InkWell(
                        onTap: onPickImage,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: context.adaptiveSurface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColor.primaryColor,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: AppColor.primaryColor,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  displayName,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  roleLabel,
                  style: TextStyle(
                    color: AppColor.primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: onPickImage,
                  child: const Text('تغيير صورة'),
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  width: 150,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : onSaveImage,
                    child: Text(
                      isSaving ? 'جارٍ الحفظ...' : 'حفظ التغييرات',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColor.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColor.primaryColor,
            size: 18,
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: TextStyle(
            color: context.adaptiveTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
