import 'dart:io';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_child_selection_helper.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_notifications_page.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_progress_page.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_reports_page.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/account/guardian_account_header.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/account/guardian_selected_child_card.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class GuardianAccountTab extends StatefulWidget {
  const GuardianAccountTab({
    super.key,
    required this.onSelectTab,
  });

  final ValueChanged<int> onSelectTab;

  @override
  State<GuardianAccountTab> createState() => _GuardianAccountTabState();
}

class _GuardianAccountTabState extends State<GuardianAccountTab> {
  bool _isLoading = true;
  bool _isLoggingOut = false;
  bool _backendConnected = true;
  String? _error;
  String? _selectedChildId;

  List<Child> _children = const [];
  String? _profileImageUrl;

  Child? get _selectedChild {
    return GuardianChildSelectionHelper.resolveSelectedChild(
      children: _children,
      selectedChildId: _selectedChildId,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final children = await _loadChildren();
      final profileImageUrl = await _loadProfileImageUrl();

      if (!mounted) return;

      setState(() {
        _children = children;
        _selectedChildId = GuardianChildSelectionHelper.resolveSelectedChildId(
          children: children,
          selectedChildId: _selectedChildId,
        );
        _profileImageUrl = profileImageUrl;
        _backendConnected = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _backendConnected = false;
        _children = [];
        _profileImageUrl = null;
        _error = e is ApiError
            ? e.getDisplayMessage()
            : 'تعذر تحميل بيانات الحساب حاليًا.';
      });
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  Future<List<Child>> _loadChildren() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      throw Exception();
    }

    final result = await sl<ChildrenService>().getChildren();

    final currentParentId = AuthStorage().getParentProfileId() ?? '';
    return result.items
        .where((child) => child.parentProfileId == currentParentId)
        .toList();
  }

  Future<String?> _loadProfileImageUrl() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return null;
    }

    try {
      final image = await sl<ProfileImagesService>().getParentProfileImage();
      final url = image.url.trim();
      return url.isEmpty ? null : url;
    } catch (_) {
      return null;
    }
  }

  Future<void> _openAccountSettings() async {
    await Navigator.of(context).pushNamed(Routes.accountSettingsScreen);
    if (mounted) {
      await _loadData();
    }
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _logout() async {
    setState(() {
      _isLoggingOut = true;
    });

    await context.read<AuthCubit>().logout();

    if (!mounted) return;

    setState(() {
      _isLoggingOut = false;
    });

    Navigator.of(context).pushNamedAndRemoveUntil(
      Routes.loginScreen,
      (route) => false,
    );
  }

  ImageProvider<Object>? _resolveImageProvider(String? value) {
    final url = value?.trim();
    if (url == null || url.isEmpty) return null;

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url);
    }

    final file = File(url);
    if (file.existsSync()) {
      return FileImage(file);
    }

    return null;
  }

  String _childrenCountLabel() {
    if (!_backendConnected) return 'بانتظار ربط بيانات الأطفال';

    final count = _children.length;
    if (count == 0) return 'لا يوجد أطفال';
    if (count == 1) return 'طفل واحد مسجل';
    if (count == 2) return 'طفلان مسجلان';
    return '$count أطفال مسجلين';
  }

  void _selectChild(String? childId) {
    final normalizedChildId = childId?.trim();
    if (normalizedChildId == null ||
        normalizedChildId.isEmpty ||
        normalizedChildId == _selectedChildId) {
      return;
    }

    setState(() {
      _selectedChildId = normalizedChildId;
    });
  }

  void _openSelectedChildWorkspace() {
    final child = _selectedChild;
    if (child == null) {
      return;
    }

    Navigator.of(context).pushNamed(
      Routes.childWorkspaceScreen,
      arguments: {
        'childId': child.id,
        'childName': child.fullName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select((AuthCubit cubit) => cubit.state.session);
    final fullName = (session?.fullName ?? '').trim().isNotEmpty
        ? session!.fullName
        : 'ولي الأمر';
    final email =
        (session?.email ?? '').trim().isNotEmpty ? session!.email : 'غير متاح';
    final imageProvider = _resolveImageProvider(_profileImageUrl);
    final selectedChild = _selectedChild;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            GuardianAccountHeader(
              fullName: fullName,
              email: email,
              imageProvider: imageProvider,
              childrenCountLabel: _childrenCountLabel(),
              onSettingsTap: _openAccountSettings,
            ),
            const SizedBox(height: 16),
            if (!_backendConnected && _error != null)
              AppOfflineBanner(
                onRetry: _loadData,
                message: _error!,
              ),
            const SizedBox(height: 12),
            GuardianSelectedChildCard(
              isLoading: _isLoading,
              children: _children,
              selectedChild: selectedChild,
              onSelectChild: _selectChild,
              onOpenWorkspace: _openSelectedChildWorkspace,
            ),
            const SizedBox(height: 16),
            GuardianSurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  GuardianAccountMenuTile(
                    title: 'التقارير الطبية',
                    icon: Icons.description_outlined,
                    onTap: () => _openPage(
                      GuardianReportsPage(
                        initialChildId: selectedChild?.id,
                      ),
                    ),
                  ),
                  GuardianAccountMenuTile(
                    title: 'المواعيد',
                    icon: Icons.calendar_month_outlined,
                    onTap: () => widget.onSelectTab(1),
                  ),
                  GuardianAccountMenuTile(
                    title: 'التمارين',
                    icon: Icons.menu_book_rounded,
                    onTap: () => widget.onSelectTab(2),
                  ),
                  GuardianAccountMenuTile(
                    title: 'الدردشة',
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () => widget.onSelectTab(3),
                  ),
                  GuardianAccountMenuTile(
                    title: 'الإشعارات',
                    icon: Icons.notifications_none_rounded,
                    onTap: () => _openPage(const GuardianNotificationsPage()),
                  ),
                  GuardianAccountMenuTile(
                    title: 'تقدم الطفل',
                    icon: Icons.favorite_border_rounded,
                    onTap: () => _openPage(
                      GuardianProgressPage(
                        initialChildId: selectedChild?.id,
                      ),
                    ),
                  ),
                  GuardianAccountMenuTile(
                    title: 'إعدادات الحساب',
                    icon: Icons.manage_accounts_outlined,
                    onTap: _openAccountSettings,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isLoggingOut ? null : _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.error,
                side: const BorderSide(color: Color(0xFFF6C9C9)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: _isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout_rounded),
              label: const Text(
                'تسجيل الخروج',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
