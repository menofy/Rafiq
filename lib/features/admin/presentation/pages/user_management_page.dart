import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_list_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_child_item.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';
import 'package:rafiq_app/features/admin/presentation/mappers/user_mapper.dart';
import 'package:rafiq_app/features/admin/data/services/admin_data_loader.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_list_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_profile_sheets.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/create_user_sheet.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_appointments_sheet.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_link_sheet.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_shell.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  static const int _pageSize = 5;

  final TextEditingController _searchController = TextEditingController();
  final AppointmentsService _appointmentsService = AppointmentsService();
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  int _currentPage = 1;
  UsersFilter _selectedFilter = UsersFilter.all;

  List<UserManagementItem> _users = const [];
  List<ParentProfileListItem> _parentProfiles = const [];
  List<SpecialistListItem> _specialists = const [];
  List<Child> _children = const [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      _users = const [];
      _parentProfiles = const [];
      _specialists = const [];
      _children = const [];
    } else {
      final result = await AdminDataLoader.loadUserManagementData();

      _users = result.usersPage.items;
      _parentProfiles = result.parentProfilesPage.items;
      _specialists = result.specialistsPage.items;
      _children = result.childrenPage.items;

      if (_users.isEmpty) {
        _error = result.initialError?.getDisplayMessage() ??
            'تعذر تحميل المستخدمين حاليًا.';
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
      _currentPage = 1;
    });
  }

  List<UserCardViewModel> get _viewModels => _users
      .map((user) => UserMapper.buildViewModel(
            user: user,
            parentProfiles: _parentProfiles,
            specialists: _specialists,
            children: _children,
          ))
      .toList(growable: false);

  List<UserCardViewModel> get _filteredUsers {
    final query = _searchController.text.trim().toLowerCase();

    return _viewModels.where((user) {
      final matchesFilter = switch (_selectedFilter) {
        UsersFilter.all => true,
        UsersFilter.active => user.statusKey == UserCardStatus.active ||
            user.statusKey == UserCardStatus.enabled,
        UsersFilter.newUser => user.statusKey == UserCardStatus.newUser,
        UsersFilter.stopped => user.statusKey == UserCardStatus.inactive,
      };

      if (!matchesFilter) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      return user.displayName.toLowerCase().contains(query) ||
          user.secondaryLine.toLowerCase().contains(query) ||
          user.source.email.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  int get _pageCount => math.max(
        1,
        (_filteredUsers.length / _pageSize).ceil(),
      );

  int get _safeCurrentPage => _currentPage.clamp(1, _pageCount);

  List<UserCardViewModel> get _pagedUsers {
    final page = _safeCurrentPage;
    final start = (page - 1) * _pageSize;
    final end = math.min(start + _pageSize, _filteredUsers.length);
    if (start >= _filteredUsers.length) {
      return const [];
    }
    return _filteredUsers.sublist(start, end);
  }

  void _setFilter(UsersFilter filter) {
    if (_selectedFilter == filter) {
      return;
    }

    setState(() {
      _selectedFilter = filter;
      _currentPage = 1;
    });
  }

  void _onSearchChanged(String _) {
    setState(() {
      _currentPage = 1;
    });
  }

  void _resetSearchAndFilters() {
    if (_selectedFilter == UsersFilter.all && _searchController.text.isEmpty) {
      return;
    }

    setState(() {
      _selectedFilter = UsersFilter.all;
      _searchController.clear();
      _currentPage = 1;
    });
  }

  Future<void> _setUserStatus(UserManagementItem item, bool active) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _users = _users
            .map(
              (user) => user.userId == item.userId
                  ? UserManagementItem(
                      userId: user.userId,
                      email: user.email,
                      isActive: active,
                      roles: user.roles,
                    )
                  : user,
            )
            .toList(growable: false);
      } else {
        await sl<AdminService>().setUserStatus(
          userId: item.userId,
          isActive: active,
        );
        await _loadData();
      }

      if (!mounted) {
        return;
      }

      _showSnack(active ? 'تم تفعيل المستخدم.' : 'تم تعليق الحساب.');
    } on ApiError catch (error) {
      if (mounted) {
        _showSnack(error.getDisplayMessage());
      }
    } catch (_) {
      if (mounted) {
        _showSnack('تعذر تحديث حالة المستخدم.');
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _forceResetUser(UserManagementItem item) async {
    final confirmed = await _confirmAction(
      title: 'إعادة تعيين كلمة المرور',
      message:
          'سيتم إرسال المستخدم إلى مسار إعادة التعيين من الخادم. هل تريد المتابعة؟',
      confirmLabel: 'تأكيد',
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (!AppConstants.useMockAuth && AppConfig.isApiConfigured) {
        await sl<AdminService>().forceReset(userId: item.userId);
      }

      if (!mounted) {
        return;
      }

      _showSnack('تم تنفيذ إعادة التعيين بنجاح.');
    } on ApiError catch (error) {
      if (mounted) {
        _showSnack(error.getDisplayMessage());
      }
    } catch (_) {
      if (mounted) {
        _showSnack('تعذر تنفيذ إعادة التعيين حاليًا.');
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _assignChildToSpecialist({
    required ParentProfileChildItem selectedChild,
    required SpecialistListItem selectedSpecialist,
  }) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      await sl<ChildrenService>().assignSpecialist(
        childId: selectedChild.childId,
        specialistProfileId: selectedSpecialist.specialistProfileId,
      );

      await _loadData();

      if (mounted) {
        _showSnack(
          'تم ربط ${selectedChild.fullName} بالأخصائي ${selectedSpecialist.fullName}.',
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        _showSnack(error.getDisplayMessage());
      }
    } catch (_) {
      if (mounted) {
        _showSnack('تعذر تنفيذ الربط حاليًا.');
      }
    }

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _deactivateAccount(UserCardViewModel vm) async {
    if (!vm.source.isActive) {
      _showSnack('الحساب معطل بالفعل.');
      return;
    }

    final confirmed = await _confirmAction(
      title: 'تعطيل الحساب',
      message:
          'سيظل المستخدم ظاهرًا في لوحة الإدارة لكن لن يكون الحساب نشطًا. هل تريد المتابعة؟',
      confirmLabel: 'تعطيل',
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _users = _users
            .map(
              (user) => user.userId == vm.source.userId
                  ? UserManagementItem(
                      userId: user.userId,
                      email: user.email,
                      isActive: false,
                      roles: user.roles,
                    )
                  : user,
            )
            .toList(growable: false);
      } else {
        await sl<AdminService>().softDeleteUser(userId: vm.source.userId);
        await _loadData();
      }

      if (mounted) {
        _showSnack('تم تعطيل الحساب بنجاح.');
      }
    } on ApiError catch (error) {
      if (mounted) {
        _showSnack(error.getDisplayMessage());
      }
    } catch (_) {
      if (mounted) {
        _showSnack('تعذر تعطيل الحساب حاليًا.');
      }
    }

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _showCreateUserSheet() async {
    final draft = await CreateUserSheet.show(context);

    if (draft == null) {
      return;
    }

    await _createUser(draft);
  }

  Future<void> _createUser(CreateUserDraft draft) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _users = [
          UserManagementItem(
            userId: DateTime.now().millisecondsSinceEpoch.toString(),
            email: draft.email,
            isActive: true,
            roles: [draft.role.apiRole],
          ),
          ..._users,
        ];
        _selectedFilter = UsersFilter.all;
        _currentPage = 1;
      } else {
        if (draft.role == CreateUserRole.parent) {
          await sl<AdminService>().createParentUser(
            email: draft.email,
            password: draft.password,
            fullName: draft.fullName,
            phoneNumber: draft.phoneNumber,
            address: draft.address.isEmpty ? null : draft.address,
          );
        } else {
          await sl<AdminService>().createSpecialistUser(
            email: draft.email,
            password: draft.password,
            fullName: draft.fullName,
            phoneNumber: draft.phoneNumber,
            specialization: draft.specialization,
            bio: draft.bio.isEmpty ? null : draft.bio,
          );
        }

        await _loadData();
      }

      if (!mounted) {
        return;
      }

      _showSnack('تم إنشاء المستخدم بنجاح.');
    } on ApiError catch (error) {
      if (mounted) {
        _showSnack(error.getDisplayMessage());
      }
    } catch (_) {
      if (mounted) {
        _showSnack('تعذر إنشاء المستخدم حاليًا.');
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<bool?> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(title, textAlign: TextAlign.right),
            content: Text(message, textAlign: TextAlign.right),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(confirmLabel),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openProfileSheet(UserCardViewModel vm) {
    if (!vm.isParent && !vm.isSpecialist) {
      _showSnack('لا توجد بيانات ملف متاحة لهذا المستخدم حاليًا.');
      return;
    }

    UserSheetShell.show(
      context: context,
      builder: (sheetContext, _) {
        return Column(
          children: [
            SheetOutlinePanel(
              child: vm.isParent
                  ? GuardianProfileSheetContent(
                      loadData: () => UserMapper.loadGuardianProfileSheetData(
                        vm: vm,
                        parentProfiles: _parentProfiles,
                        children: _children,
                      ),
                    )
                  : SpecialistProfileSheetContent(
                      loadData: () => UserMapper.loadSpecialistProfileSheetData(
                        vm: vm,
                        specialists: _specialists,
                        children: _children,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openAppointmentsSheet(UserCardViewModel vm) async {
    await UserAppointmentsSheet.show(
      context: context,
      vm: vm,
      children: _children,
      specialists: _specialists,
      appointmentsService: _appointmentsService,
      onRefresh: () => setState(() {}),
      showMessage: _showSnack,
    );
  }

  void _openLinkAction(UserCardViewModel vm) {
    UserLinkSheet.show(
      context: context,
      vm: vm,
      children: _children,
      specialists: _specialists,
      onAssign: (child, specialist) => _assignChildToSpecialist(
        selectedChild: child,
        selectedSpecialist: specialist,
      ),
      showMessage: _showSnack,
    );
  }

  Future<void> _onMenuSelected(
      UserCardMenuAction action, UserCardViewModel vm) async {
    switch (action) {
      case UserCardMenuAction.edit:
        _openProfileSheet(vm);
        break;

      case UserCardMenuAction.resetPassword:
        await _forceResetUser(vm.source);
        break;

      case UserCardMenuAction.toggleStatus:
        _setUserStatus(vm.source, !vm.source.isActive);
        break;

      case UserCardMenuAction.deactivate:
        await _deactivateAccount(vm);
        break;
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textAlign: TextAlign.right)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;
    final visibleUsers = _pagedUsers;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: UsersHeader(
                    onAddPressed: _showCreateUserSheet,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: UsersSearchAndFilters(
                    controller: _searchController,
                    selectedFilter: _selectedFilter,
                    onFilterChanged: _setFilter,
                    onSearchChanged: _onSearchChanged,
                    onResetPressed: _resetSearchAndFilters,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    0,
                  ),
                  child: UsersMetaRow(
                    totalCount: filteredUsers.length,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: _buildBody(visibleUsers),
                  ),
                ),
                UsersPagination(
                  currentPage: _safeCurrentPage,
                  pageCount: _pageCount,
                  onPrevious: _safeCurrentPage > 1
                      ? () => setState(() => _currentPage--)
                      : null,
                  onNext: _safeCurrentPage < _pageCount
                      ? () => setState(() => _currentPage++)
                      : null,
                ),
              ],
            ),
          ),
          if (_isSubmitting)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.08),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(List<UserCardViewModel> visibleUsers) {
    if (_isLoading) {
      return const SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: AppSkeletonList(count: 5),
        ),
      );
    }

    if (_error != null) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: AppOfflineBanner(
            message: _error!,
            onRetry: _loadData,
          ),
        ),
      );
    }

    if (_filteredUsers.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: AppEmptyState(
            title: 'لا يوجد مستخدمون',
            subtitle: 'جرّب تغيير الفلتر أو البحث بكلمة مختلفة.',
            icon: Icons.people_alt_outlined,
            actionLabel: 'إعادة ضبط الفلاتر',
            onAction: _resetSearchAndFilters,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        itemCount: visibleUsers.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final item = visibleUsers[index];
          return UserListCard(
            user: item,
            onOpenProfile: () => _openProfileSheet(item),
            onOpenAppointments: () => _openAppointmentsSheet(item),
            onOpenLink: () => _openLinkAction(item),
            onMenuSelected: (action) => _onMenuSelected(action, item),
          );
        },
      ),
    );
  }
}
