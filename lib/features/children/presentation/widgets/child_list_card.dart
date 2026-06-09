import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';

class ChildListCard extends StatelessWidget {
  const ChildListCard({
    super.key,
    required this.child,
    required this.role,
    required this.ageText,
    required this.canEditOrDelete,
    required this.onEdit,
    required this.onDelete,
    required this.onAssign,
    required this.onOpenMessages,
    required this.onOpenAppointments,
    required this.onOpenWorkspace,
    required this.onSuspend,
  });

  final Child child;
  final AuthRole role;
  final String ageText;
  final bool canEditOrDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAssign;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenAppointments;
  final VoidCallback onOpenWorkspace;
  final VoidCallback onSuspend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              _ChildQuickActionsMenu(
                canEditOrDelete: canEditOrDelete,
                onEdit: onEdit,
                onDelete: onDelete,
                onSuspend: onSuspend,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ChildInfoBlock(
                  child: child,
                  ageText: ageText,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const _ChildAvatarIcon(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (child.diagnosis?.trim().isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                child.diagnosis!,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionIconChild(
                icon: role == AuthRole.admin
                    ? Icons.link_rounded
                    : Icons.chat_bubble_outline_rounded,
                label: role == AuthRole.admin ? 'إسناد' : 'الرسائل',
                onTap: role == AuthRole.admin ? onAssign : onOpenMessages,
              ),
              _ActionIconChild(
                icon: Icons.calendar_today_rounded,
                label: 'المواعيد',
                onTap: onOpenAppointments,
              ),
              _ActionIconChild(
                icon: Icons.assignment_rounded,
                label: 'المساحة',
                onTap: onOpenWorkspace,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChildQuickActionsMenu extends StatelessWidget {
  const _ChildQuickActionsMenu({
    required this.canEditOrDelete,
    required this.onEdit,
    required this.onDelete,
    required this.onSuspend,
  });

  final bool canEditOrDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSuspend;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      itemBuilder: (context) => [
        if (canEditOrDelete)
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                const Icon(Icons.edit_rounded, size: 16),
                const SizedBox(width: AppSpacing.sm),
                const Text('تعديل الملف'),
              ],
            ),
          ),
        if (canEditOrDelete)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                const Icon(
                  Icons.delete_rounded,
                  size: 16,
                  color: AppColor.error,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Text(
                  'حذف الحساب',
                  style: TextStyle(color: AppColor.error),
                ),
              ],
            ),
          ),
        if (canEditOrDelete) const PopupMenuDivider(),
        PopupMenuItem(
          value: 'suspend',
          child: Row(
            children: [
              const Icon(Icons.pause_circle_outline_rounded, size: 16),
              const SizedBox(width: AppSpacing.sm),
              const Text('تعليق الحساب'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'edit':
            onEdit();
            break;
          case 'delete':
            onDelete();
            break;
          case 'suspend':
            onSuspend();
            break;
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          Icons.more_vert_rounded,
          color: context.adaptiveTextSecondary,
        ),
      ),
    );
  }
}

class _ChildInfoBlock extends StatelessWidget {
  const _ChildInfoBlock({
    required this.child,
    required this.ageText,
  });

  final Child child;
  final String ageText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          child.fullName,
          style: TextStyle(
            color: context.adaptiveTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          '$ageText • ${child.gender.displayName}',
          style: TextStyle(
            color: context.adaptiveTextSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColor.primarySoft,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: const Text(
                'مستقر',
                style: TextStyle(
                  color: AppColor.primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChildAvatarIcon extends StatelessWidget {
  const _ChildAvatarIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColor.primaryColor.withValues(alpha: 0.2),
        border: Border.all(
          color: AppColor.primaryColor.withValues(alpha: 0.4),
          width: 2,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.child_friendly_rounded,
          color: AppColor.primaryColor,
          size: 28,
        ),
      ),
    );
  }
}

class _ActionIconChild extends StatelessWidget {
  const _ActionIconChild({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Center(
              child: Icon(
                icon,
                color: AppColor.primaryColor,
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
