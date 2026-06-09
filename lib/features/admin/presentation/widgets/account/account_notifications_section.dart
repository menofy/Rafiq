import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class AccountNotificationsSection extends StatelessWidget {
  const AccountNotificationsSection({
    required this.appointmentNotifications,
    required this.messageNotifications,
    required this.onAppointmentChanged,
    required this.onMessageChanged,
    super.key,
  });

  final bool appointmentNotifications;
  final bool messageNotifications;
  final ValueChanged<bool> onAppointmentChanged;
  final ValueChanged<bool> onMessageChanged;

  @override
  Widget build(BuildContext context) {
    return AdminSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _SectionTitle(
            title: 'الإشعارات والتنبيهات',
            icon: Icons.notifications_none_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          _NotificationToggleTile(
            title: 'تنبيهات المواعيد',
            subtitle: 'استلام تذكير عند وجود موعد جديد',
            value: appointmentNotifications,
            onChanged: onAppointmentChanged,
          ),
          const Divider(height: AppSpacing.lg),
          _NotificationToggleTile(
            title: 'رسائل المستخدمين',
            subtitle: 'إشعار عند استقبال رسالة جديدة',
            value: messageNotifications,
            onChanged: onMessageChanged,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColor.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColor.primaryColor,
            size: 18,
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: TextStyle(
            color: context.adaptiveTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _NotificationToggleTile extends StatelessWidget {
  const _NotificationToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Switch.adaptive(
          value: value,
          activeThumbColor: AppColor.primaryColor,
          activeTrackColor: AppColor.primaryColor.withValues(alpha: 0.35),
          onChanged: onChanged,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.adaptiveTextSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
