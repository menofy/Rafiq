import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_widgets.dart';

class GuardianProfileSheetContent extends StatefulWidget {
  const GuardianProfileSheetContent({
    super.key,
    required this.loadData,
  });

  final Future<GuardianProfileSheetData> Function() loadData;

  @override
  State<GuardianProfileSheetContent> createState() =>
      _GuardianProfileSheetContentState();
}

class _GuardianProfileSheetContentState
    extends State<GuardianProfileSheetContent> {
  late Future<GuardianProfileSheetData> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loadData();
  }

  void _retry() {
    setState(() {
      _future = widget.loadData();
    });
  }

  String _errorMessage(Object error) {
    if (error is ApiError) {
      return error.getDisplayMessage();
    }

    final message = error.toString().replaceFirst('Bad state: ', '').trim();
    return message.isEmpty ? 'تعذر تحميل ملف ولي الأمر حاليًا.' : message;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<GuardianProfileSheetData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SheetTitlePill(label: 'ملف ولي الأمر'),
              const SizedBox(height: AppSpacing.md),
              const SheetOutlinePanel(
                inner: true,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: AppSpacing.sm),
                        Text('جارٍ تحميل بيانات ولي الأمر...'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SheetTitlePill(label: 'ملف ولي الأمر'),
              const SizedBox(height: AppSpacing.md),
              SheetOutlinePanel(
                inner: true,
                child: AppErrorState(
                  title: 'تعذر تحميل الملف',
                  subtitle: _errorMessage(snapshot.error!),
                  onAction: _retry,
                ),
              ),
            ],
          );
        }

        final data = snapshot.data;
        if (data == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SheetTitlePill(label: 'ملف ولي الأمر'),
              const SizedBox(height: AppSpacing.md),
              SheetOutlinePanel(
                inner: true,
                child: AppErrorState(
                  title: 'البيانات غير متاحة',
                  subtitle: 'لم يتم العثور على بيانات صالحة لهذا المستخدم.',
                  onAction: _retry,
                ),
              ),
            ],
          );
        }

        return GuardianProfileDetailsView(data: data);
      },
    );
  }
}

class SpecialistProfileSheetContent extends StatefulWidget {
  const SpecialistProfileSheetContent({
    super.key,
    required this.loadData,
  });

  final Future<SpecialistProfileSheetData> Function() loadData;

  @override
  State<SpecialistProfileSheetContent> createState() =>
      _SpecialistProfileSheetContentState();
}

class _SpecialistProfileSheetContentState
    extends State<SpecialistProfileSheetContent> {
  late Future<SpecialistProfileSheetData> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loadData();
  }

  void _retry() {
    setState(() {
      _future = widget.loadData();
    });
  }

  String _errorMessage(Object error) {
    if (error is ApiError) {
      return error.getDisplayMessage();
    }

    final message = error.toString().replaceFirst('Bad state: ', '').trim();
    return message.isEmpty ? 'تعذر تحميل ملف الأخصائي حاليًا.' : message;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SpecialistProfileSheetData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SheetTitlePill(label: 'ملف الأخصائي'),
              const SizedBox(height: AppSpacing.md),
              const SheetOutlinePanel(
                inner: true,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: AppSpacing.sm),
                        Text('جارٍ تحميل بيانات الأخصائي...'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SheetTitlePill(label: 'ملف الأخصائي'),
              const SizedBox(height: AppSpacing.md),
              SheetOutlinePanel(
                inner: true,
                child: AppErrorState(
                  title: 'تعذر تحميل الملف',
                  subtitle: _errorMessage(snapshot.error!),
                  onAction: _retry,
                ),
              ),
            ],
          );
        }

        final data = snapshot.data;
        if (data == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SheetTitlePill(label: 'ملف الأخصائي'),
              const SizedBox(height: AppSpacing.md),
              SheetOutlinePanel(
                inner: true,
                child: AppErrorState(
                  title: 'البيانات غير متاحة',
                  subtitle: 'لم يتم العثور على بيانات صالحة لهذا الأخصائي.',
                  onAction: _retry,
                ),
              ),
            ],
          );
        }

        return SpecialistProfileDetailsView(data: data);
      },
    );
  }
}

class GuardianProfileDetailsView extends StatelessWidget {
  const GuardianProfileDetailsView({
    super.key,
    required this.data,
  });

  final GuardianProfileSheetData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const SheetTitlePill(label: 'ملف ولي الأمر'),
        const SizedBox(height: AppSpacing.md),
        SheetReadOnlyField(
          label: 'اسم ولي الأمر',
          value: data.displayName,
        ),
        const SizedBox(height: AppSpacing.sm),
        SheetReadOnlyField(
          label: 'البريد الإلكتروني',
          value: data.displayEmail,
        ),
        const SizedBox(height: AppSpacing.md),
        SheetOutlinePanel(
          inner: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${data.children.length}',
                      style: const TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'الأطفال المرتبطون',
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (data.children.isEmpty)
                const AppEmptyState(
                  title: 'لا يوجد أطفال مرتبطون',
                  subtitle: 'لم يتم العثور على أطفال مرتبطين بملف ولي الأمر.',
                  icon: Icons.child_care_outlined,
                )
              else
                ...data.children.map(
                  (child) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: LinkedChildCard(child: child),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class SpecialistProfileDetailsView extends StatelessWidget {
  const SpecialistProfileDetailsView({
    super.key,
    required this.data,
  });

  final SpecialistProfileSheetData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const SheetTitlePill(label: 'ملف الأخصائي'),
        const SizedBox(height: AppSpacing.md),
        SheetReadOnlyField(
          label: 'اسم الأخصائي',
          value: data.displayName,
        ),
        const SizedBox(height: AppSpacing.sm),
        SheetReadOnlyField(
          label: 'البريد الإلكتروني',
          value: data.displayEmail,
        ),
        if (data.displaySpecialization != null) ...[
          const SizedBox(height: AppSpacing.sm),
          SheetReadOnlyField(
            label: 'التخصص',
            value: data.displaySpecialization!,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SheetOutlinePanel(
          inner: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${data.children.length}',
                      style: const TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'الأطفال المرتبطون',
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (data.children.isEmpty)
                const AppEmptyState(
                  title: 'لا يوجد أطفال مرتبطون',
                  subtitle: 'لم يتم العثور على أطفال مرتبطين بهذا الأخصائي.',
                  icon: Icons.child_care_outlined,
                )
              else
                ...data.children.map(
                  (child) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: LinkedChildCard(child: child),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class LinkedChildCard extends StatelessWidget {
  const LinkedChildCard({
    super.key,
    required this.child,
  });

  final Child child;

  @override
  Widget build(BuildContext context) {
    final condition = child.condition?.trim();

    return AdminSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            child.fullName.trim().isEmpty ? 'طفل بدون اسم' : child.fullName,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: context.adaptiveBackground,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Expanded(
                  child: Text(
                    condition == null || condition.isEmpty
                        ? 'غير محددة'
                        : condition,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'الحالة',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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

class SchedulePreviewCard extends StatelessWidget {
  const SchedulePreviewCard({
    super.key,
    required this.item,
    required this.specialistMode,
  });

  final SchedulePreviewItem item;
  final bool specialistMode;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = item.highlighted
        ? AppColor.primaryColor.withValues(alpha: 0.92)
        : context.adaptiveSurface;

    final textPrimary =
        item.highlighted ? Colors.white : context.adaptiveTextPrimary;
    final textSecondary = item.highlighted
        ? Colors.white.withValues(alpha: 0.8)
        : context.adaptiveTextSecondary;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.statusLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: item.statusBackground,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    item.statusLabel!,
                    style: TextStyle(
                      color: item.statusForeground ?? Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                Text(
                  item.footerLabel,
                  style: const TextStyle(
                    color: AppColor.primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.time,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (specialistMode)
                    Text(
                      'الجلسة الحالية',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (specialistMode) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: item.highlighted
                      ? Colors.white.withValues(alpha: 0.18)
                      : const Color(0xFFF5F7FC),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  item.actionLabel ?? 'تعديل',
                  style: TextStyle(
                    color: item.highlighted
                        ? Colors.white
                        : context.adaptiveTextPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
