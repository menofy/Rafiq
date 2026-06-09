import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_child_item.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';
import 'package:rafiq_app/features/admin/presentation/mappers/user_mapper.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_shell.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_widgets.dart';

class UserLinkSheet {
  static Future<void> show({
    required BuildContext context,
    required UserCardViewModel vm,
    required List<Child> children,
    required List<SpecialistListItem> specialists,
    required Future<void> Function(
      ParentProfileChildItem child,
      SpecialistListItem specialist,
    ) onAssign,
    required ValueChanged<String> showMessage,
  }) async {
    final resolvedChildren =
        UserMapper.resolvedChildrenFor(vm: vm, allChildren: children);
    final specialistChoices = specialists
        .map(
          (item) => SheetOption(
            value: item.specialistProfileId,
            label: item.fullName,
          ),
        )
        .toList(growable: false);
    final childChoices = resolvedChildren
        .map(
            (child) => SheetOption(value: child.childId, label: child.fullName))
        .toList(growable: false);
    final planChoices = const [
      SheetOption(value: 'home', label: 'خطة التمارين المنزلية'),
      SheetOption(value: 'weekly', label: 'خطة المتابعة الأسبوعية'),
      SheetOption(value: 'quarter', label: 'خطة العلاج الربع سنوية'),
    ];

    String? selectedSpecialistId =
        specialistChoices.isNotEmpty ? specialistChoices.first.value : null;
    String? selectedChildId =
        childChoices.isNotEmpty ? childChoices.first.value : null;
    String? selectedPlan = planChoices.first.value;

    await UserSheetShell.show(
      context: context,
      builder: (sheetContext, setModalState) {
        return SheetOutlinePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SheetTitlePill(
                label: vm.isParent ? 'رابط الطفل' : 'رابط الأخصائي',
              ),
              const SizedBox(height: AppSpacing.md),
              SheetDropdownField(
                label: vm.isParent ? 'اختيار الطبيب المعالج' : 'الطفل',
                value: vm.isParent ? selectedSpecialistId : selectedChildId,
                options: vm.isParent ? specialistChoices : childChoices,
                onChanged: (value) {
                  setModalState(() {
                    if (vm.isParent) {
                      selectedSpecialistId = value;
                    } else {
                      selectedChildId = value;
                    }
                  });
                },
              ),
              if (!vm.isParent && childChoices.isEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'لا يوجد أطفال مرتبطون بهذا الأخصائي حاليًا.',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: sheetContext.semanticColors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              SheetDropdownField(
                label: 'إضافة خطة التمارين',
                value: selectedPlan,
                options: planChoices,
                onChanged: (value) {
                  setModalState(() => selectedPlan = value);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              SheetPrimaryActionButton(
                label: 'حفظ',
                compact: true,
                onTap: () async {
                  if (vm.isParent) {
                    final child = resolvedChildren.firstWhereOrNull(
                      (item) => item.childId == selectedChildId,
                    );
                    final specialist = specialists.firstWhereOrNull(
                      (item) =>
                          item.specialistProfileId == selectedSpecialistId,
                    );
                    if (child == null || specialist == null) {
                      showMessage('البيانات غير كافية لإتمام الربط.');
                      return;
                    }
                    Navigator.of(sheetContext).pop();
                    await onAssign(child, specialist);
                    return;
                  }

                  if (selectedChildId == null) {
                    showMessage('اختر الطفل أولًا.');
                    return;
                  }

                  Navigator.of(sheetContext).pop();
                  showMessage('ربط الخطط العلاجية المتقدمة قيد التطوير.');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
