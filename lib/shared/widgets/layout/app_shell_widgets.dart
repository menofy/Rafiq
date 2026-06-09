import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';

class AppShellBackground extends StatelessWidget {
  const AppShellBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDarkMode;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient:
            isDark ? AppGradients.darkBackdrop : AppGradients.softBackdrop,
      ),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -30,
            child: _GlowOrb(
              size: 210,
              color:
                  AppColor.primaryColor.withValues(alpha: isDark ? 0.18 : 0.16),
            ),
          ),
          Positioned(
            top: 80,
            left: -60,
            child: _GlowOrb(
              size: 180,
              color:
                  AppColor.primaryDark.withValues(alpha: isDark ? 0.14 : 0.1),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showRoleQuickTour(
  BuildContext context, {
  required String title,
  required List<String> steps,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.adaptiveSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: context.adaptiveStroke,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.adaptiveTextPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'جولة سريعة على أهم 3 خطوات علشان تبدأ فورًا',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: context.adaptiveTextSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...List.generate(
              steps.length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _TourStepTile(
                  index: index + 1,
                  text: steps[index],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('تمام، ابدأ الآن'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _TourStepTile extends StatelessWidget {
  const _TourStepTile({
    required this.index,
    required this.text,
  });

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.semanticColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border:
            Border.all(color: context.adaptiveStroke.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: context.adaptiveTextPrimary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColor.primaryColor,
            child: Text(
              '$index',
              style: const TextStyle(
                color: AppColor.white,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
