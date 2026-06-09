import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/children/presentation/helpers/children_dialogs.dart';
import 'package:rafiq_app/features/children/presentation/widgets/child_form_sheet.dart';
import 'package:rafiq_app/features/children/presentation/widgets/child_list_card.dart';
import 'package:rafiq_app/features/children/presentation/widgets/specialist_picker_sheet.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';

class ChildrenListPage extends StatefulWidget {
  const ChildrenListPage({super.key});

  @override
  State<ChildrenListPage> createState() => _ChildrenListPageState();
}

class _ChildrenListPageState extends State<ChildrenListPage> {
  late AuthRole _role;

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  List<Child> _children = const [];
  List<SpecialistListItem> _specialists = const [];

  @override
  void initState() {
    super.initState();
    _role = context.read<AuthCubit>().state.session?.role ?? AuthRole.guardian;
    _loadData();
  }

  bool get _canCreate => _role == AuthRole.guardian || _role == AuthRole.admin;
  bool get _canEditOrDelete =>
      _role == AuthRole.guardian || _role == AuthRole.admin;
  bool get _canAssignSpecialist => _role == AuthRole.admin;

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _children = _fallbackChildren();
        _specialists = _fallbackSpecialists();
      } else {
        if (_role == AuthRole.specialist) {
          _children =
              await SpecialistScopeResolver.loadAssignedChildren(pageSize: 50);
        } else {
          final childrenPage = await sl<ChildrenService>().getChildren(
            pageNumber: 1,
            pageSize: 50,
          );
          _children = childrenPage.items;
        }

        if (_canAssignSpecialist) {
          final specialistsPage = await sl<AdminService>().getSpecialists(
            pageNumber: 1,
            pageSize: 50,
          );
          _specialists = specialistsPage.items;
        } else {
          _specialists = const [];
        }
      }
    } on ApiError catch (error) {
      _error = error.getDisplayMessage();
    } catch (_) {
      _error = 'تعذر تحميل قائمة الأطفال حاليًا.';
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _showChildForm({Child? existing}) async {
    if (!_canEditOrDelete && existing != null) {
      return;
    }

    final result = await showChildFormSheet(
      context,
      existing: existing,
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final fullName = result.fullName;
      final dateOfBirth = result.dateOfBirth;
      final diagnosis = result.diagnosis;
      final selectedGender = result.gender;

      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        if (existing == null) {
          final mockChild = Child(
            id: 'child_${DateTime.now().millisecondsSinceEpoch}',
            parentProfileId: 'parent_local',
            specialistProfileId: null,
            fullName: fullName,
            dateOfBirth: dateOfBirth,
            gender: selectedGender,
            diagnosis: diagnosis.isEmpty ? null : diagnosis,
          );
          _children = [mockChild, ..._children];
        } else {
          _children = _children
              .map(
                (item) => item.id == existing.id
                    ? Child(
                        id: item.id,
                        parentProfileId: item.parentProfileId,
                        specialistProfileId: item.specialistProfileId,
                        fullName: fullName,
                        dateOfBirth: dateOfBirth,
                        gender: selectedGender,
                        diagnosis: diagnosis.isEmpty ? null : diagnosis,
                      )
                    : item,
              )
              .toList();
        }
      } else {
        if (existing == null) {
          await sl<ChildrenService>().createChild(
            fullName: fullName,
            dateOfBirth: dateOfBirth,
            genderValue: selectedGender.value,
            diagnosis: diagnosis.isEmpty ? null : diagnosis,
          );
        } else {
          await sl<ChildrenService>().updateChild(
            childId: existing.id,
            fullName: fullName,
            dateOfBirth: dateOfBirth,
            genderValue: selectedGender.value,
            diagnosis: diagnosis.isEmpty ? null : diagnosis,
          );
        }
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null
                ? 'تم إنشاء الطفل بنجاح.'
                : 'تم تحديث بيانات الطفل.'),
          ),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حفظ البيانات حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _deleteChild(Child child) async {
    final confirm = await showDeleteChildConfirmation(
      context,
      childName: child.fullName,
    );

    if (!confirm || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _children = _children.where((item) => item.id != child.id).toList();
      } else {
        await sl<ChildrenService>().deleteChild(childId: child.id);
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الطفل.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حذف الطفل حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  Future<void> _assignSpecialist(Child child) async {
    final specialists =
        _specialists.isNotEmpty ? _specialists : _fallbackSpecialists();

    final specialist = await showSpecialistPickerSheet(
      context,
      specialists: specialists,
    );

    if (specialist == null || !mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _children = _children
            .map(
              (item) => item.id == child.id
                  ? Child(
                      id: item.id,
                      parentProfileId: item.parentProfileId,
                      specialistProfileId: specialist.specialistProfileId,
                      fullName: item.fullName,
                      dateOfBirth: item.dateOfBirth,
                      gender: item.gender,
                      diagnosis: item.diagnosis,
                    )
                  : item,
            )
            .toList();
      } else {
        await sl<ChildrenService>().assignSpecialist(
          childId: child.id,
          specialistProfileId: specialist.specialistProfileId,
        );
        await _loadData();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم إسناد ${specialist.fullName} بنجاح.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر إسناد الأخصائي حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });
  }

  String _pageTitle() {
    switch (_role) {
      case AuthRole.admin:
        return 'دليل الأطفال';
      case AuthRole.specialist:
        return 'الأطفال المكلفون';
      case AuthRole.guardian:
        return 'أطفالي';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(_pageTitle()),
          actions: [
            IconButton(
              onPressed: _isLoading ? null : _loadData,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'تحديث',
            ),
          ],
        ),
        floatingActionButton: _canCreate
            ? FloatingActionButton.extended(
                onPressed: _isSubmitting ? null : () => _showChildForm(),
                backgroundColor: AppColor.primaryColor,
                foregroundColor: AppColor.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة طفل'),
              )
            : null,
        body: Stack(
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppSkeletonList(count: 3),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppErrorState(
                  title: 'تعذر تحميل الأطفال',
                  subtitle: _error!,
                  onAction: _loadData,
                ),
              )
            else if (_children.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppEmptyState(
                  title: 'لا يوجد أطفال حاليًا',
                  subtitle: _canCreate
                      ? 'ابدأ بإضافة أول طفل للمتابعة.'
                      : 'ستظهر القائمة تلقائيًا بعد الإسناد.',
                  icon: Icons.child_care_rounded,
                  actionLabel: _canCreate ? 'إضافة طفل' : null,
                  onAction: _canCreate ? () => _showChildForm() : null,
                ),
              )
            else
              RefreshIndicator(
                onRefresh: _loadData,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.xxl,
                  ),
                  itemCount: _children.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final child = _children[index];

                    return ChildListCard(
                      child: child,
                      role: _role,
                      ageText: _calculateAge(child.dateOfBirth),
                      canEditOrDelete: _canEditOrDelete,
                      onEdit: () => _showChildForm(existing: child),
                      onDelete: () => _deleteChild(child),
                      onAssign: () => _assignSpecialist(child),
                      onOpenMessages: () {
                        Navigator.of(context).pushNamed(
                          Routes.childMessagesScreen,
                          arguments: {
                            'childId': child.id,
                            'childName': child.fullName,
                          },
                        );
                      },
                      onOpenAppointments: () {
                        Navigator.of(context).pushNamed(
                          Routes.childAppointmentsScreen,
                          arguments: {
                            'childId': child.id,
                            'childName': child.fullName,
                          },
                        );
                      },
                      onOpenWorkspace: () {
                        Navigator.of(context).pushNamed(
                          Routes.childWorkspaceScreen,
                          arguments: {
                            'childId': child.id,
                            'childName': child.fullName,
                          },
                        );
                      },
                      onSuspend: () {
                        // TODO: implement suspend
                      },
                    );
                  },
                ),
              ),
            if (_isSubmitting) _buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.08),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  String _calculateAge(String? dateOfBirth) {
    if (dateOfBirth == null || dateOfBirth.isEmpty) {
      return 'غير محدد';
    }
    try {
      final date = DateTime.parse(dateOfBirth);
      final now = DateTime.now();
      final age = now.year - date.year;
      if (now.month < date.month ||
          (now.month == date.month && now.day < date.day)) {
        return '${age - 1} سنوات';
      }
      return '$age سنوات';
    } catch (_) {
      return dateOfBirth;
    }
  }
}

List<Child> _fallbackChildren() {
  return [
    Child(
      id: '1',
      parentProfileId: '10',
      specialistProfileId: '200',
      fullName: 'أحمد محمد',
      dateOfBirth: '2019-07-11',
      gender: ChildGender.male,
      diagnosis: 'شلل دماغي - نوع تشنجي',
    ),
    Child(
      id: '2',
      parentProfileId: '10',
      specialistProfileId: null,
      fullName: 'سارة علي',
      dateOfBirth: '2018-03-02',
      gender: ChildGender.female,
      diagnosis: 'تأخر نطق',
    ),
    Child(
      id: '3',
      parentProfileId: '12',
      specialistProfileId: '201',
      fullName: 'يوسف سعيد',
      dateOfBirth: '2020-01-19',
      gender: ChildGender.male,
      diagnosis: 'تأخر حركي',
    ),
  ];
}

List<SpecialistListItem> _fallbackSpecialists() {
  return [
    SpecialistListItem(
      specialistProfileId: '200',
      userId: 's200',
      fullName: 'د. سارة أحمد',
      email: 'sara@example.com',
      specialization: 'علاج طبيعي',
      profileImageUrl: null,
    ),
    SpecialistListItem(
      specialistProfileId: '201',
      userId: 's201',
      fullName: 'د. محمد ناصر',
      email: 'mohamed@example.com',
      specialization: 'تخاطب',
      profileImageUrl: null,
    ),
  ];
}
