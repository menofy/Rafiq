import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/specialist_cards.dart';

enum AppMetricCardLayout {
  trailingIcon,
  headerIcon,
  plainIcon,
  centeredIcon,
}

class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color = AppColor.primaryColor,
    this.subtitle,
    this.layout = AppMetricCardLayout.headerIcon,
    this.useSurfaceCard = true,
    this.showCardShadow = false,
    this.showProgressIndicator = false,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderRadius = 20,
    this.iconContainerSize = 38,
    this.iconBorderRadius = 14,
    this.iconSize = 20,
    this.titleFontSize = 13,
    this.valueFontSize = 24,
    this.subtitleFontSize = 12,
    this.valueFontWeight = FontWeight.w900,
    this.valueHeight,
    this.valueMaxLines,
    this.valueOverflow,
    this.titleColor,
    this.valueColor,
    this.subtitleColor,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final AppMetricCardLayout layout;
  final bool useSurfaceCard;
  final bool showCardShadow;
  final bool showProgressIndicator;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final double borderRadius;
  final double iconContainerSize;
  final double iconBorderRadius;
  final double iconSize;
  final double titleFontSize;
  final double valueFontSize;
  final double subtitleFontSize;
  final FontWeight valueFontWeight;
  final double? valueHeight;
  final int? valueMaxLines;
  final TextOverflow? valueOverflow;
  final Color? titleColor;
  final Color? valueColor;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final content = switch (layout) {
      AppMetricCardLayout.trailingIcon => _buildTrailingIconLayout(context),
      AppMetricCardLayout.headerIcon => _buildHeaderIconLayout(context),
      AppMetricCardLayout.plainIcon => _buildPlainIconLayout(context),
      AppMetricCardLayout.centeredIcon => _buildCenteredIconLayout(context),
    };

    if (useSurfaceCard) {
      return SpecialistSurfaceCard(
        padding: padding,
        child: content,
      );
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.adaptiveSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showCardShadow ? AppShadows.card(context.isDarkMode) : null,
      ),
      child: content,
    );
  }

  Widget _buildTrailingIconLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(),
            _IconBox(
              icon: icon,
              color: color,
              size: iconContainerSize,
              iconSize: iconSize,
              borderRadius: iconBorderRadius,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: titleColor ?? context.adaptiveTextSecondary,
            fontSize: titleFontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        _ValueText(
          value: value,
          color: valueColor ?? context.adaptiveTextPrimary,
          fontSize: valueFontSize,
          fontWeight: valueFontWeight,
          height: valueHeight,
          maxLines: valueMaxLines,
          overflow: valueOverflow,
        ),
        if (showProgressIndicator) ...[
          const SizedBox(height: 8),
          _MetricProgressStrip(color: color),
        ],
      ],
    );
  }

  Widget _buildHeaderIconLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            _IconBox(
              icon: icon,
              color: color,
              size: iconContainerSize,
              iconSize: iconSize,
              borderRadius: iconBorderRadius,
            ),
            const Spacer(),
            Text(
              title,
              style: TextStyle(
                color: titleColor ?? context.adaptiveTextSecondary,
                fontSize: titleFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ValueText(
          value: value,
          color: valueColor ?? context.adaptiveTextPrimary,
          fontSize: valueFontSize,
          fontWeight: valueFontWeight,
          height: valueHeight,
          maxLines: valueMaxLines,
          overflow: valueOverflow,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: subtitleColor ?? context.adaptiveTextSecondary,
              fontSize: subtitleFontSize,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlainIconLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Icon(
          icon,
          size: iconSize,
          color: color,
        ),
        const SizedBox(height: AppSpacing.xs),
        _ValueText(
          value: value,
          color: valueColor ?? context.adaptiveTextPrimary,
          fontSize: valueFontSize,
          fontWeight: valueFontWeight,
          height: valueHeight,
          maxLines: valueMaxLines,
          overflow: valueOverflow,
        ),
        const SizedBox(height: 2),
        Text(
          title,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: titleColor ?? context.adaptiveTextSecondary,
            fontSize: titleFontSize,
          ),
        ),
      ],
    );
  }

  Widget _buildCenteredIconLayout(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: iconContainerSize / 2,
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color, size: iconSize),
        ),
        const SizedBox(height: 10),
        _ValueText(
          value: value,
          color: valueColor ?? context.adaptiveTextPrimary,
          fontSize: valueFontSize,
          fontWeight: valueFontWeight,
          height: valueHeight,
          maxLines: valueMaxLines,
          overflow: valueOverflow,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: titleColor ?? context.adaptiveTextSecondary,
            fontSize: titleFontSize,
          ),
        ),
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.color,
    required this.size,
    required this.iconSize,
    required this.borderRadius,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

class _ValueText extends StatelessWidget {
  const _ValueText({
    required this.value,
    required this.color,
    required this.fontSize,
    required this.fontWeight,
    required this.height,
    required this.maxLines,
    required this.overflow,
  });

  final String value;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;
  final double? height;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: TextAlign.right,
      style: TextStyle(
        color: color,
        fontWeight: fontWeight,
        fontSize: fontSize,
        height: height,
      ),
    );
  }
}

class _MetricProgressStrip extends StatelessWidget {
  const _MetricProgressStrip({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 4,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerRight,
        widthFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
