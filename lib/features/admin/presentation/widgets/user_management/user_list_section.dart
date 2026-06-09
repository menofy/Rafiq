import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({
    super.key,
    required this.onAddPressed,
  });

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return AdminGradientCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          const Text(
            'المستخدمين',
            style: TextStyle(
              color: AppColor.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: onAddPressed,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColor.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UsersSearchAndFilters extends StatelessWidget {
  const UsersSearchAndFilters({
    super.key,
    required this.controller,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onSearchChanged,
    required this.onResetPressed,
  });

  final TextEditingController controller;
  final UsersFilter selectedFilter;
  final ValueChanged<UsersFilter> onFilterChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onResetPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: context.adaptiveSurface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: context.adaptiveStroke.withValues(alpha: 0.7),
                  ),
                ),
                child: TextField(
                  controller: controller,
                  onChanged: onSearchChanged,
                  textAlign: TextAlign.right,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: 'ابحث بالاسم أو البريد',
                    hintStyle: TextStyle(
                      color: context.adaptiveTextSecondary.withValues(
                        alpha: 0.6,
                      ),
                      fontSize: 12,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 10,
                    ),
                    suffixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: context.adaptiveTextSecondary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            InkWell(
              onTap: onResetPressed,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: context.adaptiveSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.adaptiveStroke),
                ),
                child: Icon(
                  Icons.filter_alt_outlined,
                  size: 18,
                  color: context.adaptiveTextSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: Row(
            children: UsersFilter.values.map((filter) {
              return Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xs),
                child: AdminFilterPill(
                  label: filter.label,
                  selected: selectedFilter == filter,
                  onTap: () => onFilterChanged(filter),
                ),
              );
            }).toList(growable: false),
          ),
        ),
      ],
    );
  }
}

class UsersMetaRow extends StatelessWidget {
  const UsersMetaRow({
    super.key,
    required this.totalCount,
  });

  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          Text(
            '$totalCount مستخدمين',
            style: TextStyle(
              color: context.adaptiveTextSecondary,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Icon(
                Icons.people_outline_rounded,
                size: 14,
                color: context.adaptiveTextSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                'إجمالي $totalCount',
                style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class UserListCard extends StatelessWidget {
  const UserListCard({
    super.key,
    required this.user,
    required this.onOpenProfile,
    required this.onOpenAppointments,
    required this.onOpenLink,
    required this.onMenuSelected,
  });

  final UserCardViewModel user;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenAppointments;
  final VoidCallback onOpenLink;
  final ValueChanged<UserCardMenuAction> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    return AdminSurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: user.avatar.background,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    user.avatar.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        user.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      Text(
                        user.source.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        user.secondaryLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AdminStatusChip(
                        label: user.statusLabel,
                        color: user.badgeBackground,
                        textColor: user.badgeForeground,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                PopupMenuButton<UserCardMenuAction>(
                  padding: EdgeInsets.zero,
                  color: context.adaptiveSurface,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: const BorderSide(color: Color(0xFFB8CAE9)),
                  ),
                  onSelected: onMenuSelected,
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      enabled: user.source.isActive,
                      value: UserCardMenuAction.deactivate,
                      child: Center(
                        child: Text(
                          user.source.isActive
                              ? 'تعطيل الحساب'
                              : 'الحساب معطّل',
                          style: TextStyle(
                            color: context.semanticColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      value: UserCardMenuAction.toggleStatus,
                      child: Center(
                        child: Text(
                          user.source.isActive
                              ? 'تعليق الحساب'
                              : 'تفعيل الحساب',
                          style: TextStyle(
                            color: context.semanticColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      value: UserCardMenuAction.resetPassword,
                      child: Center(
                        child: Text(
                          'إعادة تعيين كلمة المرور',
                          style: TextStyle(
                            color: context.adaptiveTextPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      value: UserCardMenuAction.edit,
                      child: const Center(
                        child: Text(
                          'فتح الملف',
                          style: TextStyle(
                            color: AppColor.primaryColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: context.adaptiveTextSecondary.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: context.adaptiveStroke.withValues(alpha: 0.5),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Expanded(
                  child: CardActionItem(
                    icon: Icons.insert_drive_file_outlined,
                    label: 'الملف',
                    onTap: onOpenProfile,
                  ),
                ),
                const CardDivider(),
                // Expanded(
                //   child: CardActionItem(
                //     icon: Icons.calendar_today_outlined,
                //     label: 'المواعيد',
                //     onTap: onOpenAppointments,
                //   ),
                // ),
                const CardDivider(),
                Expanded(
                  child: CardActionItem(
                    icon: Icons.link_rounded,
                    label: 'رابط',
                    onTap: onOpenLink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CardActionItem extends StatelessWidget {
  const CardActionItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: context.adaptiveTextSecondary.withValues(alpha: 0.65),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              label,
              style: TextStyle(
                color: context.adaptiveTextSecondary.withValues(alpha: 0.7),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardDivider extends StatelessWidget {
  const CardDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: context.adaptiveStroke.withValues(alpha: 0.45),
    );
  }
}

class UsersPagination extends StatelessWidget {
  const UsersPagination({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentPage;
  final int pageCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PaginationButton(
            icon: Icons.chevron_right_rounded,
            onTap: onPrevious,
          ),
          const SizedBox(width: AppSpacing.lg),
          Text(
            '$currentPage',
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          PaginationButton(
            icon: Icons.chevron_left_rounded,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class PaginationButton extends StatelessWidget {
  const PaginationButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color:
              onTap == null ? context.adaptiveSurface : const Color(0xFFEFFFF8),
          shape: BoxShape.circle,
          border: Border.all(
            color: onTap == null
                ? context.adaptiveStroke
                : const Color(0xFFD7F4E8),
          ),
        ),
        child: Icon(
          icon,
          color: onTap == null
              ? context.adaptiveTextSecondary.withValues(alpha: 0.45)
              : AppColor.primaryColor,
        ),
      ),
    );
  }
}
