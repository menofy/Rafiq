import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

class WorkspaceListWithAction extends StatelessWidget {
  const WorkspaceListWithAction({
    super.key,
    required this.title,
    required this.buttonLabel,
    required this.onTap,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.children,
  });

  final String title;
  final String buttonLabel;
  final Future<void> Function()? onTap;
  final String emptyTitle;
  final String emptySubtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              if (onTap != null)
                TextButton.icon(
                  onPressed: () => onTap!(),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(buttonLabel),
                ),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (children.isEmpty)
            AppEmptyState(
              title: emptyTitle,
              subtitle: emptySubtitle,
              actionLabel: onTap != null ? buttonLabel : null,
              onAction: onTap != null ? () => onTap!() : null,
            )
          else
            ...children,
        ],
      ),
    );
  }
}
