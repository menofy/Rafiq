import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_notifications_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_certificates_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_settings_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_support_page.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/account/specialist_account_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/account/specialist_account_state.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_account_widgets.dart';

class SpecialistAccountTab extends StatefulWidget {
  const SpecialistAccountTab({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  State<SpecialistAccountTab> createState() => _SpecialistAccountTabState();
}

class _SpecialistAccountTabState extends State<SpecialistAccountTab> {
  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final specialistName = authState.session?.fullName ?? 'الأخصائي';

    return BlocProvider<SpecialistAccountCubit>(
      create: (_) => sl<SpecialistAccountCubit>()..loadAccountStatistics(),
      child: Builder(
        builder: (context) {
          return BlocBuilder<SpecialistAccountCubit, SpecialistAccountState>(
            builder: (context, state) {
              final metrics = state.metrics;

              return SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                  children: [
                    SpecialistGradientCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const SpecialistSettingsPage(),
                                    ),
                                  );
                                },
                                child: const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white24,
                                  child: Icon(
                                    Icons.settings_outlined,
                                    color: AppColor.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const Text(
                                'حسابي',
                                style: TextStyle(
                                  color: AppColor.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const SpecialistAvatar(size: 84, color: AppColor.white),
                          const SizedBox(height: 10),
                          Text(
                            specialistName,
                            style: const TextStyle(
                              color: AppColor.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'أخصائي علاجي',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'الحساب مرتبط ببيانات النظام',
                              style: TextStyle(color: AppColor.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SpecialistAccountStat(
                            label: 'المرضى',
                            value: metrics.childrenCountLabel,
                            icon: Icons.groups_rounded,
                            color: AppColor.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpecialistAccountStat(
                            label: 'الجلسات',
                            value: metrics.appointmentsCountLabel,
                            icon: Icons.calendar_today_rounded,
                            color: const Color(0xFFF0A72E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SpecialistSurfaceCard(
                      child: Column(
                        children: [
                          SpecialistAccountMenuTile(
                            title: 'المرضى',
                            icon: Icons.groups_rounded,
                            onTap: () => widget.onSelectTab(1),
                          ),
                          SpecialistAccountMenuTile(
                            title: 'الجدول',
                            icon: Icons.calendar_today_rounded,
                            onTap: () => widget.onSelectTab(2),
                          ),
                          SpecialistAccountMenuTile(
                            title: 'التقارير',
                            icon: Icons.description_outlined,
                            onTap: () => widget.onSelectTab(3),
                          ),
                          SpecialistAccountMenuTile(
                            title: 'إعدادات الحساب',
                            icon: Icons.manage_accounts_outlined,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SpecialistSettingsPage(),
                                ),
                              );
                            },
                          ),
                          SpecialistAccountMenuTile(
                            title: 'الإشعارات',
                            icon: Icons.notifications_none_rounded,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SpecialistNotificationsPage(),
                                ),
                              );
                            },
                          ),
                          SpecialistAccountMenuTile(
                            title: 'الشهادات والتراخيص',
                            icon: Icons.workspace_premium_outlined,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SpecialistCertificatesPage(),
                                ),
                              );
                            },
                          ),
                          SpecialistAccountMenuTile(
                            title: 'المساعدة والدعم',
                            icon: Icons.help_outline_rounded,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SpecialistSupportPage(),
                                ),
                              );
                            },
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const ThemeToggleButton(isIconOnly: true),
                                Text(
                                  'المظهر',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: context.adaptiveTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SpecialistOutlineButton(
                      label: 'تسجيل الخروج',
                      color: AppColor.error,
                      icon: Icons.logout_rounded,
                      onPressed: () async {
                        await context.read<AuthCubit>().logout();
                        if (context.mounted &&
                            !context.read<AuthCubit>().state.isAuthenticated) {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            Routes.loginScreen,
                            (route) => false,
                          );
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
