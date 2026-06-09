import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

class PendingAnalysisDialog {
  static Future<void> show({
    required BuildContext context,
    required String? failureMessage,
    required VoidCallback onRetry,
  }) async {
    final isFailure = failureMessage != null;

    return showDialog<void>(
      context: context,
      barrierDismissible: !isFailure,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Theme.of(dialogContext).colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColor.black.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isFailure
                        ? const Color(0xFFFFECE8)
                        : AppColor.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFailure
                        ? Icons.error_outline_rounded
                        : Icons.hourglass_top_rounded,
                    color: isFailure
                        ? const Color(0xFFD35D42)
                        : AppColor.primaryColor,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isFailure ? 'تعذر تحليل الفيديو' : 'التحليل قيد المعالجة',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  failureMessage ??
                      'تم إرسال الفيديو بنجاح، والتحليل الذكي ما زال قيد المعالجة.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF5E767A),
                    height: 1.7,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 18),
                if (isFailure)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            side: BorderSide(
                              color:
                                  Theme.of(dialogContext).colorScheme.outline,
                            ),
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('إلغاء'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            onRetry();
                          },
                          child: const Text('إعادة محاولة'),
                        ),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('حسنًا'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
