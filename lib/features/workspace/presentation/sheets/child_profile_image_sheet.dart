import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

enum ChildProfileImageAction {
  pickNew,
  removeCurrent,
}

Future<ChildProfileImageAction?> showChildProfileImageSheet(
  BuildContext context,
) async {
  return showModalBottomSheet<ChildProfileImageAction>(
    context: context,
    backgroundColor: context.adaptiveSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'صورة الطفل',
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'يمكنك إضافة صورة أو استبدالها لتظهر في الملف وقوائم المتابعة.',
                style: TextStyle(
                  color: context.adaptiveTextSecondary.withValues(alpha: 0.86),
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                tileColor: context.adaptiveInputFill,
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColor.primaryColor,
                ),
                title: const Text(
                  'اختيار صورة جديدة',
                  textAlign: TextAlign.right,
                ),
                subtitle: const Text(
                  'رفع صورة الطفل من المعرض',
                  textAlign: TextAlign.right,
                ),
                onTap: () => Navigator.of(sheetContext).pop(
                  ChildProfileImageAction.pickNew,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                tileColor: context.adaptiveInputFill,
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: context.semanticColors.error,
                ),
                title: const Text(
                  'حذف الصورة الحالية',
                  textAlign: TextAlign.right,
                ),
                subtitle: const Text(
                  'إزالة صورة الطفل من الملف',
                  textAlign: TextAlign.right,
                ),
                onTap: () => Navigator.of(sheetContext).pop(
                  ChildProfileImageAction.removeCurrent,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
