import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class RoleToggle extends StatelessWidget {
  const RoleToggle({
    required this.isSpecialist,
    required this.onChanged,
  });

  final bool isSpecialist;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.adaptiveInputFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: RoleTab(
              title: 'ولي أمر',
              isSelected: !isSpecialist,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: RoleTab(
              title: 'أخصائي',
              isSelected: isSpecialist,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class RoleTab extends StatelessWidget {
  const RoleTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? context.adaptiveSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? AppColor.primaryColor
                : context.adaptiveTextSecondary,
          ),
        ),
      ),
    );
  }
}
