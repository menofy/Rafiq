import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistCertificateItem {
  const SpecialistCertificateItem({
    required this.title,
    required this.subTitle,
    required this.icon,
    this.localPath,
  });

  final String title;
  final String subTitle;
  final IconData icon;
  final String? localPath;
}

class SpecialistCertificateSummaryCard extends StatelessWidget {
  const SpecialistCertificateSummaryCard({
    super.key,
    required this.documentCount,
  });

  final int documentCount;

  @override
  Widget build(BuildContext context) {
    return SpecialistGradientCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white24,
            child: Icon(Icons.verified_outlined, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'إجمالي المستندات المهنية',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '$documentCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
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

class SpecialistCertificateTile extends StatelessWidget {
  const SpecialistCertificateTile({
    super.key,
    required this.item,
  });

  final SpecialistCertificateItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.chevron_left_rounded,
              color: context.adaptiveTextSecondary),
          const Spacer(),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  item.subTitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.adaptiveTextSecondary,
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColor.primaryColor.withValues(alpha: 0.12),
            child: Icon(item.icon, color: AppColor.primaryColor),
          ),
        ],
      ),
    );
  }
}

class SpecialistCertificateUploadSection extends StatelessWidget {
  const SpecialistCertificateUploadSection({
    super.key,
    required this.uploading,
    required this.onUpload,
  });

  final bool uploading;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'رفع مستند جديد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'يمكنك رفع PDF أو صور الشهادات والتراخيص المهنية.',
            style: TextStyle(color: context.adaptiveTextSecondary),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 16),
          SpecialistPrimaryButton(
            label: uploading ? 'جارٍ الرفع...' : 'رفع شهادة',
            onPressed: uploading ? () {} : onUpload,
          ),
        ],
      ),
    );
  }
}
