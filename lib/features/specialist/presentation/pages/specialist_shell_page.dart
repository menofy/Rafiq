import 'package:flutter/material.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_account_tab.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_dashboard_page.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_patients_tab.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_reports_tab.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_schedule_tab.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';

class SpecialistShellPage extends StatefulWidget {
  const SpecialistShellPage({super.key});

  @override
  State<SpecialistShellPage> createState() => _SpecialistShellPageState();
}

class _SpecialistShellPageState extends State<SpecialistShellPage> {
  static const String _tourKey = 'specialist_shell_tour_v3';

  static const List<SpecialistBottomNavItem> _navItems = [
    SpecialistBottomNavItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
    ),
    SpecialistBottomNavItem(
      label: 'المرضى',
      icon: Icons.groups_rounded,
    ),
    SpecialistBottomNavItem(
      label: 'الجدول',
      icon: Icons.calendar_today_outlined,
    ),
    SpecialistBottomNavItem(
      label: 'التقارير',
      icon: Icons.description_outlined,
    ),
    SpecialistBottomNavItem(
      label: 'حسابي',
      icon: Icons.person_outline_rounded,
    ),
  ];

  late final List<Widget Function()> _pageBuilders = [
    () => SpecialistDashboardPage(onSelectTab: _selectTab),
    () => const SpecialistPatientsTab(),
    () => const SpecialistScheduleTab(),
    () => const SpecialistReportsTab(),
    () => SpecialistAccountTab(onSelectTab: _selectTab),
  ];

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
    return _pageCache.putIfAbsent(index, _pageBuilders[index]);
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;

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
    if (!mounted) return;

    await showRoleQuickTour(
      context,
      title: 'لوحة الأخصائي',
      steps: const [
        'من الرئيسية راقب جلسات اليوم ومؤشرات الأداء العامة.',
        'من المرضى افتح ملفات الأطفال المكلّفين وتابع التقدم العلاجي.',
        'من الجدول راجع المواعيد اليومية والقادمة.',
        'من التقارير أنشئ وراجع التقارير الطبية بسهولة.',
        'من حسابي عدّل بياناتك وإعداداتك الشخصية.',
      ],
    );

    await AppPreferences().setData(_tourKey, true);
  }

  @override
  Widget build(BuildContext context) {
    final pages = List<Widget>.generate(5, (index) {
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
        bottomNavigationBar: SpecialistBottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          items: _navItems,
        ),
      ),
    );
  }
}
