import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/notifications/specialist_notifications_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/notifications/specialist_notifications_state.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistNotificationsPage extends StatefulWidget {
  const SpecialistNotificationsPage({super.key});

  @override
  State<SpecialistNotificationsPage> createState() =>
      _SpecialistNotificationsPageState();
}

class _SpecialistNotificationsPageState
    extends State<SpecialistNotificationsPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<SpecialistNotificationsCubit>(
      create: (_) => sl<SpecialistNotificationsCubit>()..loadNotifications(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('الإشعارات'),
          centerTitle: true,
        ),
        body: BlocBuilder<SpecialistNotificationsCubit,
            SpecialistNotificationsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final notifications = state.notifications;

            return RefreshIndicator(
              onRefresh: () => context
                  .read<SpecialistNotificationsCubit>()
                  .loadNotifications(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: notifications
                    .map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SpecialistSurfaceCard(
                            border: Border(
                              right: BorderSide(
                                color: item.color,
                                width: 3,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      item.color.withValues(alpha: 0.12),
                                  child: Icon(item.icon, color: item.color),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.subtitle,
                                        style: TextStyle(
                                          color: context.adaptiveTextSecondary,
                                          height: 1.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}
