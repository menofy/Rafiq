import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/admin/data/models/dashboard/dashboard_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/dashboard_payload_helper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/dashboard/dashboard_section_title.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/dashboard/dashboard_alert_banner.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/dashboard/dashboard_hero_card.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/dashboard/dashboard_metrics_grid.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/dashboard/dashboard_status_block.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/dashboard/dashboard_activity_timeline.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/admin/data/services/admin_data_loader.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<DashboardViewModel> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Future<DashboardViewModel> _loadDashboard() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return DashboardViewModel.fallback();
    }

    final result = await AdminDataLoader.loadDashboardData();

    var successfulSources = 0;
    if (result.dashboardData.isNotEmpty) {
      successfulSources++;
    }
    if (result.usersPage.items.isNotEmpty || result.usersPage.totalCount > 0) {
      successfulSources++;
    }
    if (result.monitoringData.isNotEmpty) {
      successfulSources++;
    }
    if (result.parentProfilesPage.items.isNotEmpty ||
        result.parentProfilesPage.totalCount > 0) {
      successfulSources++;
    }
    if (result.specialistsPage.items.isNotEmpty ||
        result.specialistsPage.totalCount > 0) {
      successfulSources++;
    }
    if (result.childrenPage.items.isNotEmpty ||
        result.childrenPage.totalCount > 0) {
      successfulSources++;
    }

    if (successfulSources == 0) {
      throw Exception('تعذر تحميل بيانات لوحة الإدارة.');
    }

    final dashboardData = result.dashboardData;
    final monitoringData = result.monitoringData;
    final usersPage = result.usersPage;
    final parentProfilesPage = result.parentProfilesPage;
    final specialistsPage = result.specialistsPage;
    final childrenPage = result.childrenPage;

    final dashboardRoot = rootPayload(dashboardData);
    final overview = readMap(
      dashboardRoot,
      const ['overview', 'summary', 'stats'],
      fallback: dashboardRoot,
    );
    final alerts = readMap(
      dashboardRoot,
      const ['alerts', 'issues', 'warnings'],
    );

    final totalUsers = readIntAcross(
      [monitoringData, overview, dashboardRoot],
      const ['totalUsers', 'usersCount'],
      fallback: usersPage.totalCount,
    );
    final totalParents = readIntAcross(
      [overview, dashboardRoot],
      const ['totalParents', 'parentsCount'],
      fallback: parentProfilesPage.totalCount,
    );
    final totalSpecialists = readIntAcross(
      [overview, dashboardRoot],
      const ['totalSpecialists', 'specialistsCount'],
      fallback: specialistsPage.totalCount,
    );
    final totalChildren = readIntAcross(
      [overview, dashboardRoot],
      const ['totalChildren', 'childrenCount'],
      fallback: childrenPage.totalCount,
    );
    final todaySessions = readIntAcross(
      [overview, monitoringData, dashboardRoot],
      const [
        'todaySessions',
        'sessionsToday',
        'totalSessions',
        'appointmentsToday',
      ],
      fallback: countTodayAppointments(dashboardRoot),
    );
    final pendingReports = readIntAcross(
      [overview, alerts, monitoringData, dashboardRoot],
      const [
        'pendingReports',
        'medicalReportsPending',
        'reportsPending',
        'totalMedicalReports',
      ],
      fallback: 0,
    );
    final activeIssues = resolveActiveIssues(
      alerts: alerts,
      monitoringData: monitoringData,
      dashboardRoot: dashboardRoot,
    );
    final apiHealth = resolveApiHealth(
      monitoringData: monitoringData,
      dashboardRoot: dashboardRoot,
      activeIssues: activeIssues,
    );
    final signalRState = resolveSignalRState(
      signalRService: SignalRService(),
      monitoringData: monitoringData,
      dashboardRoot: dashboardRoot,
    );
    final queueJobs = resolveQueueJobs(
      monitoringData: monitoringData,
      dashboardRoot: dashboardRoot,
    );

    return DashboardViewModel(
      totalUsers: totalUsers,
      todaySessions: todaySessions,
      pendingReports: pendingReports,
      activeIssues: activeIssues,
      apiHealth: apiHealth,
      signalRState: signalRState,
      queueJobs: queueJobs,
      recentActivities: readRecentActivities(
        dashboardRoot: dashboardRoot,
        monitoringData: monitoringData,
        totalUsers: totalUsers,
        totalParents: totalParents,
        totalSpecialists: totalSpecialists,
        totalChildren: totalChildren,
      ),
      loadedAt: readDateTimeAcross(
            [monitoringData, dashboardRoot],
            const [
              'generatedAtUtc',
              'updatedAtUtc',
              'lastUpdatedUtc',
              'timestamp'
            ],
          ) ??
          DateTime.now(),
    );
  }

  Future<void> _logout() async {
    final authCubit = context.read<AuthCubit>();
    await authCubit.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.loginScreen,
      (route) => false,
    );
  }

  void _refreshDashboard() {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('لوحة تحكم الأدمن'),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'تسجيل الخروج',
            ),
            IconButton(
              onPressed: _refreshDashboard,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'تحديث',
            ),
          ],
        ),
        body: FutureBuilder<DashboardViewModel>(
          future: _dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppSkeletonList(count: 4),
              );
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppErrorState(
                  title: 'تعذر تحميل لوحة الإدارة',
                  subtitle: 'تحقق من اتصال الإنترنت ثم أعد المحاولة.',
                  onAction: _refreshDashboard,
                ),
              );
            }

            final data = snapshot.data ?? DashboardViewModel.fallback();
            final tone = dashboardTone(data);

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              children: [
                DashboardHeroCard(
                  data: data,
                  tone: tone,
                  onRefresh: _refreshDashboard,
                ),
                if (data.hasOperationalAlert) ...[
                  const SizedBox(height: AppSpacing.md),
                  DashboardAlertBanner(data: data, tone: tone),
                ],
                const SizedBox(height: AppSpacing.md),
                const DashboardSectionTitle(
                  title: 'المؤشرات الرئيسية',
                  subtitle:
                      'متابعة شاملة لأداء النظام والعمليات الحيوية في الوقت الفعلي.',
                ),
                const SizedBox(height: AppSpacing.md),
                DashboardMetricsGrid(data: data),
                const SizedBox(height: AppSpacing.lg),
                const DashboardSectionTitle(
                  title: 'حالة المنظومة',
                  subtitle: 'حالة الخدمات الرئيسية والمؤشرات الفنية للنظام.',
                ),
                const SizedBox(height: AppSpacing.md),
                DashboardStatusBlock(data: data),
                const SizedBox(height: AppSpacing.lg),
                const DashboardSectionTitle(
                  title: 'آخر الأنشطة',
                  subtitle: 'أحدث الأحداث والعمليات في النظام.',
                ),
                const SizedBox(height: AppSpacing.md),
                DashboardActivityTimeline(activities: data.recentActivities),
              ],
            );
          },
        ),
      ),
    );
  }
}
