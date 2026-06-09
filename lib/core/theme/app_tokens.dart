import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 30;
  static const double pill = 999;
}

class AppGradients {
  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      AppColor.primaryColor,
      AppColor.primaryDark,
    ],
  );

  static const LinearGradient softBackdrop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFEFF8F8),
      Color(0xFFF8FBFC),
    ],
  );

  static const LinearGradient darkBackdrop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F181A),
      Color(0xFF121212),
    ],
  );
}

class AppShadows {
  static List<BoxShadow> card(bool isDark) => [
        BoxShadow(
          color:
              (isDark ? Colors.black : AppColor.black).withValues(alpha: 0.08),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> elevated(bool isDark) => [
        BoxShadow(
          color: (isDark ? Colors.black : AppColor.primaryColor)
              .withValues(alpha: isDark ? 0.24 : 0.18),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}

class AppMotionDurations {
  static const Duration instant = Duration.zero;
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration emphasized = Duration(milliseconds: 420);
  static const Duration skeletonPulse = Duration(milliseconds: 1100);
}

class AppMotionCurves {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubic;
  static const Curve entrance = Curves.easeOutQuart;
}
