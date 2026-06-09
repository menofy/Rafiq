import 'dart:io';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/reports/report_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_file_helper.dart';

// Modular Child Imports
import 'package:rafiq_app/features/admin/presentation/widgets/reports/report_form_fields.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/report_target_selector.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/reports/report_upload_panel.dart';

class CreateReportSheet extends StatelessWidget {
  const CreateReportSheet({
    super.key,
    required this.children,
    required this.specialists,
    required this.reportTargetType,
    required this.selectedChild,
    required this.selectedSpecialist,
    required this.titleController,
    required this.dateController,
    required this.selectedImage,
    required this.specialistNameForChild,
    required this.onReportTargetTypeChanged,
    required this.onChildChanged,
    required this.onSpecialistChanged,
    required this.onPickImage,
    required this.onClose,
    required this.onSubmit,
  });

  final List<Child> children;
  final List<SpecialistListItem> specialists;
  final AdminReportTargetType reportTargetType;
  final Child? selectedChild;
  final SpecialistListItem? selectedSpecialist;
  final TextEditingController titleController;
  final TextEditingController dateController;
  final File? selectedImage;
  final String Function(Child child) specialistNameForChild;
  final ValueChanged<AdminReportTargetType> onReportTargetTypeChanged;
  final ValueChanged<Child> onChildChanged;
  final ValueChanged<SpecialistListItem> onSpecialistChanged;
  final VoidCallback onPickImage;
  final VoidCallback onClose;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final isChildMode = reportTargetType == AdminReportTargetType.child;
    final linkedChildrenForSpecialist = selectedSpecialist == null
        ? const <Child>[]
        : children
            .where(
              (child) =>
                  (child.specialistProfileId?.trim() ?? '') ==
                  selectedSpecialist!.specialistProfileId.trim(),
            )
            .toList(growable: false);
    final effectiveLinkedChild = selectedChild != null &&
            linkedChildrenForSpecialist
                .any((child) => child.id == selectedChild!.id)
        ? selectedChild
        : (linkedChildrenForSpecialist.isNotEmpty
            ? linkedChildrenForSpecialist.first
            : null);
    final targetBadgeLabel = isChildMode ? 'موجّه لطفل' : 'موجّه لأخصائي';
    final selectedTargetName = isChildMode
        ? (selectedChild?.fullName ?? 'اختر الطفل المستهدف')
        : selectedSpecialist == null
            ? 'اختر الأخصائي المستهدف'
            : linkedChildrenForSpecialist.isEmpty
                ? selectedSpecialist!.fullName
                : '${selectedSpecialist!.fullName} (${linkedChildrenForSpecialist.length} أطفال)';
    final selectedTargetHint = isChildMode
        ? selectedChild == null
            ? 'بعد اختيار الطفل سيظهر لك الأخصائي المرتبط به مباشرة.'
            : 'الأخصائي المرتبط: ${specialistNameForChild(selectedChild!)}'
        : selectedSpecialist == null
            ? 'سيتم ربط التقرير بأحد الأطفال التابعين للأخصائي وقت الإنشاء.'
            : effectiveLinkedChild == null
                ? 'هذا الأخصائي غير مرتبط بأي طفل حاليًا، لذلك لن يكتمل إنشاء التقرير.'
                : 'سيتم حفظ التقرير للأخصائي ${selectedSpecialist!.fullName} وربطه بملف الطفل: ${effectiveLinkedChild.fullName}.';
    final selectedFileName = selectedImage == null
        ? null
        : AdminFileHelper.fileNameFromPath(selectedImage!.path);

    return Container(
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(32),
        boxShadow: AppShadows.elevated(context.isDarkMode),
        border: Border.all(
          color: AppColor.primaryColor.withValues(
            alpha: context.isDarkMode ? 0.32 : 0.16,
          ),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          Positioned(
            top: -72,
            right: -26,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.primaryColor.withValues(
                  alpha: context.isDarkMode ? 0.14 : 0.08,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -48,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF61C7C9).withValues(
                  alpha: context.isDarkMode ? 0.10 : 0.07,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: AppGradients.brand,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.22),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.note_alt_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'إضافة تقرير جديد',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'فورم أسرع وأوضح لرفع تقارير PDF وربطها بالملف المناسب بدون لخبطة.',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextSecondary
                                  .withValues(alpha: 0.88),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    InkWell(
                      onTap: onClose,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: context.adaptiveInputFill,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.adaptiveStroke.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: context.adaptiveTextPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        AppColor.primaryColor.withValues(
                          alpha: context.isDarkMode ? 0.22 : 0.16,
                        ),
                        const Color(0xFF61C7C9).withValues(
                          alpha: context.isDarkMode ? 0.12 : 0.10,
                        ),
                        context.adaptiveSurface.withValues(alpha: 0.98),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: AppColor.primaryColor.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              const ReportMiniBadge(
                                icon: Icons.picture_as_pdf_outlined,
                                label: 'PDF فقط',
                              ),
                              ReportMiniBadge(
                                icon: isChildMode
                                    ? Icons.child_care_outlined
                                    : Icons.medical_services_outlined,
                                label: targetBadgeLabel,
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.72),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: const Text(
                              'نموذج سريع',
                              style: TextStyle(
                                color: AppColor.primaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'املأ التفاصيل الأساسية فقط، والباقي سيظهر بشكل مرتب ومهني داخل الصفحة.',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextPrimary
                              .withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const InlineSectionHeading(
                  title: 'نوع التقرير',
                  subtitle: 'حدد الجهة التي سيتم ربط التقرير بها.',
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: ReportTargetOptionCard(
                        label: 'طفل',
                        description: 'اربط التقرير مباشرة بملف طفل محدد.',
                        icon: Icons.child_care_outlined,
                        selected: isChildMode,
                        onTap: () => onReportTargetTypeChanged(
                          AdminReportTargetType.child,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ReportTargetOptionCard(
                        label: 'أخصائي',
                        description:
                            'مناسب للتقارير العامة المرتبطة بالأخصائي.',
                        icon: Icons.medical_services_outlined,
                        selected: !isChildMode,
                        onTap: () => onReportTargetTypeChanged(
                          AdminReportTargetType.specialist,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ReportSelectionBanner(
                  icon: isChildMode
                      ? Icons.verified_user_outlined
                      : Icons.assignment_ind_outlined,
                  title: selectedTargetName,
                  subtitle: selectedTargetHint,
                ),
                const SizedBox(height: AppSpacing.lg),
                const InlineSectionHeading(
                  title: 'تفاصيل التقرير',
                  subtitle: 'أدخل المعلومات الأساسية بصورة واضحة.',
                ),
                const SizedBox(height: AppSpacing.sm),
                InlineReportField(
                  label: 'التاريخ',
                  helper: 'يفضّل كتابة التاريخ بصيغة YYYY-MM-DD.',
                  icon: Icons.calendar_month_outlined,
                  child: TextField(
                    controller: dateController,
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.datetime,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      hintText: '2026-01-15',
                      hintStyle: TextStyle(
                        color: context.adaptiveTextSecondary.withValues(
                          alpha: 0.55,
                        ),
                      ),
                      border: InputBorder.none,
                      suffixIcon: Icon(
                        Icons.event_note_outlined,
                        color: context.adaptiveTextSecondary,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (isChildMode) ...[
                  InlineReportField(
                    label: 'الطفل',
                    helper: children.isEmpty
                        ? 'لا يوجد أطفال متاحون حاليًا.'
                        : 'اختر الطفل المراد إضافة التقرير إلى ملفه.',
                    icon: Icons.child_care_outlined,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Child>(
                        value: selectedChild,
                        isExpanded: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        dropdownColor: context.adaptiveSurface,
                        menuMaxHeight: 320,
                        hint: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            children.isEmpty ? 'لا يوجد أطفال' : 'اختر الطفل',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextSecondary.withValues(
                                alpha: 0.62,
                              ),
                            ),
                          ),
                        ),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: context.adaptiveTextSecondary,
                        ),
                        items: children
                            .map(
                              (child) => DropdownMenuItem<Child>(
                                value: child,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    child.fullName,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: context.adaptiveTextPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: children.isEmpty
                            ? null
                            : (value) {
                                if (value != null) {
                                  onChildChanged(value);
                                }
                              },
                      ),
                    ),
                  ),
                ] else ...[
                  InlineReportField(
                    label: 'الأخصائي',
                    helper: specialists.isEmpty
                        ? 'لا يوجد أخصائيون متاحون حاليًا.'
                        : 'اختر الأخصائي الذي سيظهر التقرير ضمن ملفه.',
                    icon: Icons.medical_services_outlined,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<SpecialistListItem>(
                        value: selectedSpecialist,
                        isExpanded: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        dropdownColor: context.adaptiveSurface,
                        menuMaxHeight: 320,
                        hint: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            specialists.isEmpty
                                ? 'لا يوجد أخصائيون'
                                : 'اختر الأخصائي',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: context.adaptiveTextSecondary.withValues(
                                alpha: 0.62,
                              ),
                            ),
                          ),
                        ),
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: context.adaptiveTextSecondary,
                        ),
                        items: specialists
                            .map(
                              (specialist) =>
                                  DropdownMenuItem<SpecialistListItem>(
                                value: specialist,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    specialist.fullName,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: context.adaptiveTextPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: specialists.isEmpty
                            ? null
                            : (value) {
                                if (value != null) {
                                  onSpecialistChanged(value);
                                }
                              },
                      ),
                    ),
                  ),
                  if (selectedSpecialist != null &&
                      linkedChildrenForSpecialist.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    InlineReportField(
                      label: 'الطفل المرتبط',
                      helper:
                          'هذا هو ملف الطفل الذي سيتم حفظ التقرير عليه للأخصائي المختار.',
                      icon: Icons.folder_shared_outlined,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Child>(
                          value: effectiveLinkedChild,
                          isExpanded: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          dropdownColor: context.adaptiveSurface,
                          menuMaxHeight: 320,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: context.adaptiveTextSecondary,
                          ),
                          items: linkedChildrenForSpecialist
                              .map(
                                (child) => DropdownMenuItem<Child>(
                                  value: child,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      child.fullName,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: context.adaptiveTextPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value != null) {
                              onChildChanged(value);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: AppSpacing.md),
                InlineReportField(
                  label: 'عنوان التقرير',
                  helper: 'مثال مناسب: تقرير متابعة شهرية أو تقييم أولي.',
                  icon: Icons.title_rounded,
                  child: TextField(
                    controller: titleController,
                    textAlign: TextAlign.right,
                    textInputAction: TextInputAction.done,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      hintText: 'مثال: تقرير متابعة شهرية',
                      hintStyle: TextStyle(
                        color: context.adaptiveTextSecondary.withValues(
                          alpha: 0.55,
                        ),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const InlineSectionHeading(
                  title: 'ملف التقرير',
                  subtitle: 'ارفع ملف الـ PDF النهائي قبل الإرسال.',
                ),
                const SizedBox(height: AppSpacing.sm),
                ReportUploadPanel(
                  selectedFileName: selectedFileName,
                  onTap: onPickImage,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onSubmit,
                    icon: Icon(
                      onSubmit == null
                          ? Icons.hourglass_top_rounded
                          : Icons.library_add_check_rounded,
                      size: 20,
                    ),
                    label: Text(
                      onSubmit == null
                          ? 'جارٍ إضافة التقرير...'
                          : 'إضافة التقرير الآن',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppColor.primaryColor.withValues(alpha: 0.55),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'سيتم رفع الملف وربطه بالجهة المحددة فور اكتمال الإرسال.',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color:
                        context.adaptiveTextSecondary.withValues(alpha: 0.72),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
