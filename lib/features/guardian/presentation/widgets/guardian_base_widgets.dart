import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

typedef GuardianPageFrame = AppPageFrame;

typedef GuardianGradientCard = AppGradientCard;

typedef GuardianSurfaceCard = AppSurfaceCard;

class GuardianTopBar extends StatelessWidget {
  const GuardianTopBar({
    super.key,
    required this.title,
    this.leadingIcon,
    this.onLeadingTap,
  });

  final String title;
  final IconData? leadingIcon;
  final VoidCallback? onLeadingTap;

  @override
  Widget build(BuildContext context) {
    return GuardianGradientCard(
      radius: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          if (leadingIcon != null)
            InkWell(
              onTap: onLeadingTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: GuardianCircleHeaderIcon(icon: leadingIcon!),
            )
          else
            const SizedBox(width: 36),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              color: AppColor.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class GuardianCircleHeaderIcon extends StatelessWidget {
  const GuardianCircleHeaderIcon({
    super.key,
    required this.icon,
  });

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColor.white, size: 20),
    );
  }
}

class GuardianRoundIconButton extends StatelessWidget {
  const GuardianRoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColor.white),
      ),
    );
  }
}

class GuardianBottomNavItem {
  const GuardianBottomNavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class GuardianBottomNavigationBar extends StatelessWidget {
  const GuardianBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GuardianBottomNavItem> items;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: context.adaptiveSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: context.adaptiveStroke.withValues(alpha: 0.5),
            ),
            boxShadow: AppShadows.card(context.isDarkMode),
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = currentIndex == index;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () {
                    if (currentIndex == index) return;
                    onTap(index);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color:
                          selected ? AppColor.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          color: selected
                              ? AppColor.primaryColor
                              : context.adaptiveTextSecondary,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: selected
                                ? AppColor.primaryColor
                                : context.adaptiveTextSecondary,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

typedef GuardianSectionHeader = AppSectionHeader;

typedef GuardianPrimaryButton = AppPrimaryButton;

typedef GuardianOutlineButton = AppOutlineButton;

typedef GuardianIconActionButton = AppIconActionButton;

typedef GuardianSearchField = AppSearchField;

typedef GuardianFilterPill = AppFilterPill;

class GuardianChildSelector extends StatelessWidget {
  const GuardianChildSelector({
    super.key,
    required this.children,
    required this.selectedChildId,
    required this.onSelected,
    this.showAllOption = false,
    this.allLabel = 'كل الأطفال',
  });

  final List<Child> children;
  final String? selectedChildId;
  final ValueChanged<String?> onSelected;
  final bool showAllOption;
  final String allLabel;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showAllOption)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: _GuardianChildChip(
                label: allLabel,
                selected: selectedChildId == null,
                onTap: () => onSelected(null),
              ),
            ),
          ...children.map((child) {
            final isSelected = selectedChildId == child.id;

            return Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: _GuardianChildChip(
                label: child.fullName,
                selected: isSelected,
                onTap: () => onSelected(child.id),
                leading: ChildProfileAvatar(
                  childId: child.id,
                  childName: child.fullName,
                  size: 28,
                  showFrame: false,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _GuardianChildChip extends StatelessWidget {
  const _GuardianChildChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.accessibleDuration(AppMotionDurations.quick),
        curve: AppMotionCurves.standard,
        padding: EdgeInsetsDirectional.fromSTEB(
          leading == null ? 14 : 10,
          8,
          14,
          8,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColor.primaryColor : context.adaptiveSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColor.primaryColor : context.adaptiveStroke,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColor.primaryColor.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: TextStyle(
                color:
                    selected ? AppColor.white : context.adaptiveTextSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GuardianStatusPill extends StatelessWidget {
  const GuardianStatusPill({
    super.key,
    required this.label,
    required this.color,
    this.textColor,
  });

  final String label;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor ?? context.adaptiveTextPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class GuardianInfoLine extends StatelessWidget {
  const GuardianInfoLine({
    super.key,
    required this.text,
    required this.icon,
    this.color,
  });

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? context.adaptiveTextSecondary;

    return Row(
      children: [
        Icon(icon, size: 14, color: resolvedColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: resolvedColor, fontSize: 12),
        ),
      ],
    );
  }
}

class GuardianSegmentedHeader extends StatelessWidget {
  const GuardianSegmentedHeader({
    super.key,
    required this.first,
    required this.second,
    required this.firstSelected,
  });

  final String first;
  final String second;
  final bool firstSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFF1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: firstSelected ? AppColor.white : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                first,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: firstSelected
                      ? AppColor.primaryColor
                      : context.adaptiveTextSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: !firstSelected ? AppColor.white : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                second,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: !firstSelected
                      ? AppColor.primaryColor
                      : context.adaptiveTextSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GuardianDetailRow extends StatelessWidget {
  const GuardianDetailRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(value, textAlign: TextAlign.right)),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: context.adaptiveTextSecondary)),
        ],
      ),
    );
  }
}
