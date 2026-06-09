import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/session_result.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/presentation/utils/exercise_accuracy_helper.dart';

class AnalysisResultDialog {
  static Future<void> show(
    BuildContext context,
    SessionResult result,
  ) async {
    final rawAccuracy = result.accuracyScore;
    debugPrint(
        '🔍 DEBUG_ACCURACY => Raw value: $rawAccuracy (type: ${rawAccuracy.runtimeType})');
    final accuracy = ExerciseAccuracyHelper.getNormalizedAccuracy(rawAccuracy);
    debugPrint('🔍 DEBUG_ACCURACY => Normalized value: $accuracy');

    final feedback = result.feedback.trim().isEmpty
        ? 'تم استلام التحليل الذكي بنجاح. يمكنك مراجعة المؤشرات التالية لمتابعة أداء الطفل.'
        : result.feedback.trim();

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(dialogContext).colorScheme.surface,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColor.black.withValues(alpha: 0.14),
                  blurRadius: 26,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColor.primaryColor, AppColor.primaryDark],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'نتيجة تقييم أداء الطفل',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'تم تحليل الفيديو بنجاح بواسطة نظام الذكاء الاصطناعي.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _AccuracyRing(accuracy: accuracy),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _AnalysisMetricCard(
                          title: 'التكرارات المكتشفة',
                          value: '${result.repetitionCount}',
                          icon: Icons.repeat_rounded,
                          accent: AppColor.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AnalysisMetricCard(
                          title: 'عدد الأخطاء',
                          value: '${result.mistakeCount}',
                          icon: Icons.report_gmailerrorred_rounded,
                          accent: const Color(0xFFEF8A62),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4FBFB),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColor.primaryColor.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: AppColor.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.psychology_alt_rounded,
                                color: AppColor.primaryColor,
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              'ملاحظات الذكاء الاصطناعي',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          feedback,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            height: 1.7,
                            fontSize: 14,
                            color: Color(0xFF355154),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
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
          ),
        );
      },
    );
  }
}

class _AccuracyRing extends StatelessWidget {
  const _AccuracyRing({required this.accuracy});

  final double accuracy;

  @override
  Widget build(BuildContext context) {
    final normalizedValue = (accuracy / 100).clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1200),
      tween: Tween<double>(begin: 0, end: normalizedValue),
      builder: (context, value, _) {
        final percentage = (value * 100).round();

        return Container(
          width: 170,
          height: 170,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFF4FBFB),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 138,
                height: 138,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 13,
                  backgroundColor: const Color(0xFFD8EEEE),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColor.primaryColor,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$percentage%',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColor.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'نسبة الدقة',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF537174),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnalysisMetricCard extends StatelessWidget {
  const _AnalysisMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: accent.withValues(alpha: 0.16),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF516F73),
            ),
          ),
        ],
      ),
    );
  }
}
