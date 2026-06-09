import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class ChildFormResult {
  const ChildFormResult({
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.diagnosis,
  });

  final String fullName;
  final String dateOfBirth;
  final ChildGender gender;
  final String diagnosis;
}

Future<ChildFormResult?> showChildFormSheet(
  BuildContext context, {
  Child? existing,
}) async {
  final nameController = TextEditingController(text: existing?.fullName ?? '');
  final dateController =
      TextEditingController(text: existing?.dateOfBirth ?? '');
  final diagnosisController =
      TextEditingController(text: existing?.diagnosis ?? '');
  var selectedGender = existing?.gender ?? ChildGender.male;

  final result = await showModalBottomSheet<ChildFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final formKey = GlobalKey<FormState>();

      return Padding(
        padding: EdgeInsets.only(
          right: AppSpacing.md,
          left: AppSpacing.md,
          top: AppSpacing.md,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      existing == null
                          ? 'إضافة طفل جديد'
                          : 'تعديل بيانات الطفل',
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration:
                          const InputDecoration(labelText: 'الاسم الكامل'),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'الاسم مطلوب';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: dateController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'تاريخ الميلاد (YYYY-MM-DD)',
                      ),
                      validator: (value) {
                        final date = (value ?? '').trim();
                        if (date.isEmpty) {
                          return 'تاريخ الميلاد مطلوب';
                        }
                        final parsed = DateTime.tryParse(date);
                        if (parsed == null) {
                          return 'صيغة التاريخ غير صحيحة';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<ChildGender>(
                      initialValue: selectedGender,
                      decoration: const InputDecoration(labelText: 'النوع'),
                      items: ChildGender.values
                          .map(
                            (gender) => DropdownMenuItem<ChildGender>(
                              value: gender,
                              child: Text(gender.displayName),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setLocalState(() {
                          selectedGender = value;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: diagnosisController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'التشخيص'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState?.validate() != true) {
                            return;
                          }
                          Navigator.of(context).pop(
                            ChildFormResult(
                              fullName: nameController.text.trim(),
                              dateOfBirth: dateController.text.trim(),
                              gender: selectedGender,
                              diagnosis: diagnosisController.text.trim(),
                            ),
                          );
                        },
                        child: Text(
                          existing == null ? 'إنشاء الطفل' : 'حفظ التعديل',
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );

  nameController.dispose();
  dateController.dispose();
  diagnosisController.dispose();

  return result;
}
