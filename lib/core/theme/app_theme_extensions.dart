import 'package:flutter/material.dart';

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.error,
    required this.surfaceSoft,
    required this.surfaceStrong,
    required this.offline,
  });

  final Color success;
  final Color warning;
  final Color info;
  final Color error;
  final Color surfaceSoft;
  final Color surfaceStrong;
  final Color offline;

  static const AppSemanticColors light = AppSemanticColors(
    success: Color(0xFF16A34A),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF2E90FA),
    error: Color(0xFFDC2626),
    surfaceSoft: Color(0xFFEAF4F3),
    surfaceStrong: Color(0xFFDDF1F1),
    offline: Color(0xFF6B7280),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    info: Color(0xFF60A5FA),
    error: Color(0xFFF87171),
    surfaceSoft: Color(0xFF1D3434),
    surfaceStrong: Color(0xFF1B2E30),
    offline: Color(0xFF9CA3AF),
  );

  @override
  ThemeExtension<AppSemanticColors> copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? error,
    Color? surfaceSoft,
    Color? surfaceStrong,
    Color? offline,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      error: error ?? this.error,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      offline: offline ?? this.offline,
    );
  }

  @override
  ThemeExtension<AppSemanticColors> lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) {
      return this;
    }

    return AppSemanticColors(
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      info: Color.lerp(info, other.info, t) ?? info,
      error: Color.lerp(error, other.error, t) ?? error,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t) ?? surfaceSoft,
      surfaceStrong:
          Color.lerp(surfaceStrong, other.surfaceStrong, t) ?? surfaceStrong,
      offline: Color.lerp(offline, other.offline, t) ?? offline,
    );
  }
}
