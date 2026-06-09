import 'package:flutter/material.dart';
import 'package:rafiq_app/features/guardian/data/services/guardian_notifications_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';

class GuardianNotificationsPage extends StatefulWidget {
  const GuardianNotificationsPage({super.key});

  @override
  State<GuardianNotificationsPage> createState() =>
      _GuardianNotificationsPageState();
}

class _GuardianNotificationsPageState extends State<GuardianNotificationsPage> {
  final GuardianNotificationsService _notificationsService =
      GuardianNotificationsService();

  bool _showUnreadOnly = false;
  bool _isLoading = true;

  List<GuardianNotificationData> _notifications = [];

  String get _currentUserId =>
      (AppPreferences().getData(AppConstants.parentProfileIdKey) as String?) ??
      '';
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _notificationsService.loadNotifications(
        currentUserId: _currentUserId,
      );

      if (!mounted) return;

      setState(() {
        _notifications = result;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _notifications = [];
        _isLoading = false;
      });
    }
  }

  IconData _resolveIcon(GuardianNotificationType type) {
    switch (type) {
      case GuardianNotificationType.message:
        return Icons.message_outlined;
      case GuardianNotificationType.appointment:
        return Icons.calendar_today_outlined;
      case GuardianNotificationType.medicalReport:
        return Icons.description_outlined;
      case GuardianNotificationType.progressReport:
        return Icons.trending_up_rounded;
    }
  }

  Widget _buildInfoCard(GuardianNotificationData item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: item.unread ? const Color(0xFFEAF8F8) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColor.primarySoft,
            child: Icon(_resolveIcon(item.type), color: AppColor.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.subtitle,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _showUnreadOnly
        ? _notifications.where((e) => e.unread).toList()
        : _notifications;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('الإشعارات'),
          centerTitle: true,
        ),
        body: RefreshIndicator(
          onRefresh: _loadNotifications,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showUnreadOnly = false;
                      });
                    },
                    child: GuardianFilterPill(
                      label: 'الكل',
                      selected: !_showUnreadOnly,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showUnreadOnly = true;
                      });
                    },
                    child: GuardianFilterPill(
                      label: 'غير مقروءة',
                      selected: _showUnreadOnly,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const GuardianLoadingStateWidget()
              else if (visible.isEmpty)
                const GuardianEmptyStateWidget(
                  title: 'لا توجد إشعارات حاليًا',
                  subtitle: 'ستظهر هنا الرسائل والتنبيهات الجديدة فور وصولها.',
                  icon: Icons.notifications_none_rounded,
                )
              else
                ...visible.map(_buildInfoCard),
            ],
          ),
        ),
      ),
    );
  }
}
