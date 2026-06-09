import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({
    super.key,
    this.size = 72,
    this.imageSize,
    this.withBackground = true,
    this.backgroundColor,
  });

  final double size;
  final double? imageSize;
  final bool withBackground;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/images/Logo.png',
      width: imageSize ?? size * 0.62,
      height: imageSize ?? size * 0.62,
      fit: BoxFit.contain,
    );

    if (!withBackground) {
      return SizedBox(width: size, height: size, child: Center(child: logo));
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColor.white.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: logo,
    );
  }
}
