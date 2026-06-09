import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/cubit/theme/theme_cubit.dart';

/// Theme toggle button widget
/// Shows current theme mode and allows switching between Light/Dark/System
class ThemeToggleButton extends StatelessWidget {
  final bool isIconOnly;
  final double? size;

  const ThemeToggleButton({
    super.key,
    this.isIconOnly = false,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState.themeMode == ThemeMode.dark;
        final isSystem = themeState.themeMode == ThemeMode.system;

        if (isIconOnly) {
          return IconButton(
            icon: Icon(
              isDark
                  ? Icons.light_mode_rounded
                  : isSystem
                      ? Icons.brightness_auto_rounded
                      : Icons.dark_mode_rounded,
              size: size ?? 24,
            ),
            onPressed: () {
              _showThemeMenu(context, themeState);
            },
            tooltip: 'تبديل المظهر',
          );
        }

        return PopupMenuButton<ThemeMode>(
          initialValue: themeState.themeMode,
          onSelected: (ThemeMode value) {
            context.read<ThemeCubit>().changeTheme(value);
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<ThemeMode>(
              value: ThemeMode.light,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.light_mode_rounded,
                    color: themeState.themeMode == ThemeMode.light
                        ? Theme.of(context).primaryColor
                        : null,
                  ),
                  const SizedBox(width: 12),
                  const Text('الوضع الفاتح'),
                  if (themeState.themeMode == ThemeMode.light)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child: Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuItem<ThemeMode>(
              value: ThemeMode.dark,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.dark_mode_rounded,
                    color: themeState.themeMode == ThemeMode.dark
                        ? Theme.of(context).primaryColor
                        : null,
                  ),
                  const SizedBox(width: 12),
                  const Text('الوضع الداكن'),
                  if (themeState.themeMode == ThemeMode.dark)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child: Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuItem<ThemeMode>(
              value: ThemeMode.system,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.brightness_auto_rounded,
                    color: themeState.themeMode == ThemeMode.system
                        ? Theme.of(context).primaryColor
                        : null,
                  ),
                  const SizedBox(width: 12),
                  const Text('حسب إعدادات النظام'),
                  if (themeState.themeMode == ThemeMode.system)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child: Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showThemeMenu(BuildContext context, ThemeState themeState) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'اختر المظهر',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            _buildThemeTile(
              context: context,
              icon: Icons.light_mode_rounded,
              title: 'الوضع الفاتح',
              isSelected: themeState.themeMode == ThemeMode.light,
              onTap: () {
                context.read<ThemeCubit>().changeTheme(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 12),
            _buildThemeTile(
              context: context,
              icon: Icons.dark_mode_rounded,
              title: 'الوضع الداكن',
              isSelected: themeState.themeMode == ThemeMode.dark,
              onTap: () {
                context.read<ThemeCubit>().changeTheme(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 12),
            _buildThemeTile(
              context: context,
              icon: Icons.brightness_auto_rounded,
              title: 'حسب إعدادات النظام',
              isSelected: themeState.themeMode == ThemeMode.system,
              onTap: () {
                context.read<ThemeCubit>().changeTheme(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected
                ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color:
                            isSelected ? Theme.of(context).primaryColor : null,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle_rounded,
                  color: Theme.of(context).primaryColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
