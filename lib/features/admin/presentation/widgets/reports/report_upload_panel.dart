import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class ReportUploadPanel extends StatelessWidget {
  const ReportUploadPanel({
    super.key,
    required this.selectedFileName,
    required this.onTap,
  });

  final String? selectedFileName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasFile = selectedFileName != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: hasFile
              ? AppColor.primaryColor.withValues(
                  alpha: context.isDarkMode ? 0.18 : 0.10,
                )
              : context.adaptiveInputFill.withValues(
                  alpha: context.isDarkMode ? 1 : 0.72,
                ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: hasFile
                ? AppColor.primaryColor.withValues(alpha: 0.24)
                : context.adaptiveStroke.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color:
                    hasFile ? AppColor.primaryColor : context.adaptiveSurface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                hasFile ? 'تغيير الملف' : 'اختيار ملف',
                style: TextStyle(
                  color: hasFile ? Colors.white : AppColor.primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    hasFile ? selectedFileName! : 'لم يتم اختيار ملف بعد',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasFile
                        ? 'الملف جاهز للإرسال ويمكنك استبداله إذا لزم الأمر.'
                        : 'ارفع ملف التقرير بصيغة PDF فقط.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextSecondary.withValues(
                        alpha: 0.74,
                      ),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: hasFile
                    ? AppColor.primaryColor
                    : AppColor.primaryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                hasFile ? Icons.task_alt_rounded : Icons.cloud_upload_outlined,
                color: hasFile ? Colors.white : AppColor.primaryColor,
                size: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
