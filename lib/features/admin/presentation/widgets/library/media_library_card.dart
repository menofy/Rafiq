import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/media/media.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/library/media_library_models.dart';

class MediaLibraryCard extends StatelessWidget {
  const MediaLibraryCard({
    super.key,
    required this.item,
    required this.vm,
    required this.isSubmitting,
    required this.onDelete,
    required this.onOpen,
  });

  final Media item;
  final MediaLibraryViewModel vm;
  final bool isSubmitting;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: item.thumbnailUrl?.trim().isNotEmpty == true
                      ? Image.network(
                          item.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _mediaFallback(vm.isVideo),
                        )
                      : _mediaFallback(vm.isVideo),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      vm.title,
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'الفئة: ${vm.categoryLabel}',
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'تاريخ الرفع: ${vm.uploadDate}',
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isSubmitting ? null : onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('حذف'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColor.error,
                    side: const BorderSide(color: AppColor.error),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('فتح الرابط'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mediaFallback(bool isVideo) {
    return Container(
      color: AppColor.primarySoft,
      alignment: Alignment.center,
      child: Icon(
        isVideo ? Icons.videocam_outlined : Icons.image_outlined,
        color: AppColor.primaryColor,
      ),
    );
  }
}
