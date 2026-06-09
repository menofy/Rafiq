import 'package:flutter/material.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_account_tab.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_appointments_tab.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_chats_tab.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_exercises_tab.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_home_tab.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_notifications_page.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_reports_page.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class GuardianShellPage extends StatefulWidget {
  const GuardianShellPage({super.key});

  @override
  State<GuardianShellPage> createState() => _GuardianShellPageState();
}

class _GuardianShellPageState extends State<GuardianShellPage> {
  static const String _tourKey = 'guardian_shell_tour_v2';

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

  void _openPage(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget _resolvePage(int index) {
    return _pageCache.putIfAbsent(index, () {
      switch (index) {
        case 0:
          return GuardianHomeTab(
            onOpenNotifications: () =>
                _openPage(const GuardianNotificationsPage()),
            onOpenReports: () => _openPage(const GuardianReportsPage()),
            onSelectTab: _selectTab,
          );
        case 1:
          return const GuardianAppointmentsTab();
        case 2:
          return const GuardianExercisesTab();
        case 3:
          return const GuardianChatsTab();
        case 4:
          return GuardianAccountTab(onSelectTab: _selectTab);
        default:
          return const SizedBox.shrink();
      }
    });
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

    if (seenTour || !mounted) return;

    await Future<void>.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;

    await showRoleQuickTour(
      context,
      title: 'لوحة ولي الأمر',
      steps: const [
        'ابدأ من الرئيسية لمراجعة مؤشرات طفلك بسرعة.',
        'تابع المواعيد والتمارين والدردشة مع الأخصائيين من الشريط السفلي.',
        'من حسابي ستجد بيانات ولي الأمر والأطفال المسجلين وروابط المتابعة.',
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
        bottomNavigationBar: GuardianBottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _selectTab,
          items: const [
            GuardianBottomNavItem(
              label: 'الرئيسية',
              icon: Icons.home_outlined,
            ),
            GuardianBottomNavItem(
              label: 'المواعيد',
              icon: Icons.calendar_today_rounded,
            ),
            GuardianBottomNavItem(
              label: 'التمارين',
              icon: Icons.menu_book_rounded,
            ),
            GuardianBottomNavItem(
              label: 'الدردشة',
              icon: Icons.chat_bubble_outline_rounded,
            ),
            GuardianBottomNavItem(
              label: 'حسابي',
              icon: Icons.person_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
