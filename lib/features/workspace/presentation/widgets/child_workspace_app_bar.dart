import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

class ChildWorkspaceAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ChildWorkspaceAppBar({
    super.key,
    required this.childId,
    required this.childName,
    required this.canManageChildProfileImage,
    required this.onRefresh,
    required this.onProfileImagePressed,
  });

  final String childId;
  final String childName;
  final bool canManageChildProfileImage;
  final VoidCallback onRefresh;
  final VoidCallback onProfileImagePressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 62);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      titleSpacing: AppSpacing.md,
      title: Row(
        children: [
          _ChildWorkspaceTitleAvatar(
            childId: childId,
            childName: childName,
            canManageChildProfileImage: canManageChildProfileImage,
            onTap: onProfileImagePressed,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  childName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'مساحة الطفل',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: context.isDarkMode
              ? AppGradients.darkBackdrop
              : AppGradients.softBackdrop,
        ),
      ),
      actions: [
        if (canManageChildProfileImage)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: _WorkspaceAppBarIconButton(
              icon: Icons.photo_camera_outlined,
              onPressed: onProfileImagePressed,
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: _WorkspaceAppBarIconButton(
            icon: Icons.refresh_rounded,
            onPressed: onRefresh,
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(62),
        child: _ChildWorkspaceTabBar(),
      ),
    );
  }
}

class _ChildWorkspaceTitleAvatar extends StatelessWidget {
  const _ChildWorkspaceTitleAvatar({
    required this.childId,
    required this.childName,
    required this.canManageChildProfileImage,
    required this.onTap,
  });

  final String childId;
  final String childName;
  final bool canManageChildProfileImage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = ChildProfileAvatar(
      childId: childId,
      childName: childName,
      size: 46,
    );

    if (!canManageChildProfileImage) {
      return avatar;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            left: -4,
            bottom: -4,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColor.primaryColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primaryColor.withValues(alpha: 0.24),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.photo_camera_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceAppBarIconButton extends StatelessWidget {
  const _WorkspaceAppBarIconButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: context.adaptiveSurface,
        foregroundColor: AppColor.primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: context.adaptiveStroke.withValues(alpha: 0.5),
          ),
        ),
      ),
      icon: Icon(icon),
    );
  }
}

class _ChildWorkspaceTabBar extends StatelessWidget {
  const _ChildWorkspaceTabBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.adaptiveSurface.withValues(
          alpha: context.isDarkMode ? 0.44 : 0.92,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.52),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: TabBar(
        isScrollable: true,
        labelColor: Colors.white,
        unselectedLabelColor:
            context.adaptiveTextSecondary.withValues(alpha: 0.82),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppColor.primaryColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColor.primaryColor.withValues(alpha: 0.24),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        tabs: const [
          Tab(text: 'نظرة عامة'),
          Tab(text: 'المواعيد'),
          Tab(text: 'التقارير الطبية'),
          Tab(text: 'خطط العلاج'),
          Tab(text: 'الجلسات'),
        ],
      ),
    );
  }
}
