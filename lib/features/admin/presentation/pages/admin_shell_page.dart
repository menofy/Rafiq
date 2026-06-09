import 'package:flutter/material.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:rafiq_app/features/admin/presentation/pages/admin_library_page.dart';
import 'package:rafiq_app/features/admin/presentation/pages/admin_reports_page.dart';
import 'package:rafiq_app/features/admin/presentation/pages/user_management_page.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  static const String _tourKey = 'admin_shell_tour_v1';

  int _selectedIndex = 0;
  final Map<int, Widget> _pageCache = <int, Widget>{};

  @override
  void initState() {
    super.initState();
    _resolvePage(0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTourIfNeeded();
    });
  }

  Widget _resolvePage(int index) {
    return _pageCache.putIfAbsent(index, () {
      switch (index) {
        case 0:
          return const AdminDashboardPage();
        case 1:
          return const UserManagementPage();
        case 2:
          return const AdminReportsPage();
        case 3:
          return const AdminLibraryPage();
        default:
          return const AdminDashboardPage();
      }
    });
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) {
      return;
    }

    _resolvePage(index);
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _showTourIfNeeded() async {
    final bool seenTour =
        (AppPreferences().getData(_tourKey) as bool?) ?? false;
    if (seenTour || !mounted) {
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) {
      return;
    }

    await showRoleQuickTour(
      context,
      title: 'لوحة الأدمن',
      steps: const [
        'ابدأ من الرئيسية لمراقبة صحة النظام والمؤشرات التشغيلية بسرعة.',
        'من المستخدمين اربط أولياء الأمور بالأخصائيين واضبط الأدوار والحالات.',
        'من هنا ركز على إدارة المستخدمين والتقارير والمكتبة بدون تشتيت في تفاصيل الجلسات اليومية.',
      ],
    );

    await AppPreferences().setData(_tourKey, true);
  }

  @override
  Widget build(BuildContext context) {
    final pages = List<Widget>.generate(4, (index) {
      final shouldBuild =
          index == _selectedIndex || _pageCache.containsKey(index);
      if (!shouldBuild) {
        return const SizedBox.shrink();
      }

      return Offstage(
        offstage: _selectedIndex != index,
        child: TickerMode(
          enabled: _selectedIndex == index,
          child: _resolvePage(index),
        ),
      );
    });

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: AppShellBackground(
          child: Stack(children: pages),
        ),
        bottomNavigationBar: AdminBottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          items: const [
            AdminBottomNavItem(
              label: 'الرئيسية',
              icon: Icons.home_outlined,
            ),
            AdminBottomNavItem(
              label: 'المستخدمين',
              icon: Icons.people_alt_outlined,
            ),
            AdminBottomNavItem(
              label: 'التقارير',
              icon: Icons.description_outlined,
            ),
            AdminBottomNavItem(
              label: 'المكتبة',
              icon: Icons.video_library_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
