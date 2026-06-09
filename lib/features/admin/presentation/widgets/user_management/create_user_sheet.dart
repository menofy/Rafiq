import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/user_management/user_sheet_widgets.dart';

class CreateUserSheet {
  static Future<CreateUserDraft?> show(
    BuildContext context,
  ) async {
    final fullNameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final specializationController = TextEditingController();
    final bioController = TextEditingController();
    var selectedRole = CreateUserRole.parent;

    final draft = await showModalBottomSheet<CreateUserDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final bottomInset = MediaQuery.of(sheetContext).viewInsets.bottom;
        final formKey = GlobalKey<FormState>();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              bottomInset + AppSpacing.md,
            ),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                final isParent = selectedRole == CreateUserRole.parent;

                return Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.adaptiveSurface,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadows.elevated(context.isDarkMode),
                  ),
                  child: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Center(
                            child: Container(
                              width: 42,
                              height: 4,
                              decoration: BoxDecoration(
                                color: context.adaptiveStroke,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'إضافة مستخدم جديد',
                            style: TextStyle(
                              color: context.adaptiveTextPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SheetDropdownField(
                            label: 'نوع المستخدم',
                            value: selectedRole.value,
                            options: CreateUserRole.values
                                .map(
                                  (role) => SheetOption(
                                    value: role.value,
                                    label: role.label,
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (value) {
                              final nextRole = CreateUserRole.values
                                  .firstWhereOrNull(
                                      (role) => role.value == value);
                              if (nextRole == null) {
                                return;
                              }

                              setModalState(() {
                                selectedRole = nextRole;
                              });
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CreateUserField(
                            controller: fullNameController,
                            label: 'الاسم الكامل',
                            hintText: 'اكتب الاسم الكامل',
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'الاسم مطلوب';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CreateUserField(
                            controller: emailController,
                            label: 'البريد الإلكتروني',
                            hintText: 'example@rafiq.app',
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              final email = (value ?? '').trim();
                              if (email.isEmpty) {
                                return 'البريد الإلكتروني مطلوب';
                              }
                              if (!email.contains('@') ||
                                  !email.contains('.')) {
                                return 'صيغة البريد غير صحيحة';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CreateUserField(
                            controller: passwordController,
                            label: 'كلمة المرور',
                            hintText: '6 أحرف على الأقل',
                            obscureText: true,
                            validator: (value) {
                              if ((value ?? '').trim().length < 6) {
                                return 'كلمة المرور يجب ألا تقل عن 6 أحرف';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CreateUserField(
                            controller: phoneController,
                            label: 'رقم الهاتف',
                            hintText: '01xxxxxxxxx',
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if ((value ?? '').trim().isEmpty) {
                                return 'رقم الهاتف مطلوب';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CreateUserField(
                            controller: isParent
                                ? addressController
                                : specializationController,
                            label: isParent ? 'العنوان' : 'التخصص',
                            hintText: isParent ? 'اختياري' : 'مثال: علاج طبيعي',
                            validator: (value) {
                              if (!isParent && (value ?? '').trim().isEmpty) {
                                return 'التخصص مطلوب';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          CreateUserField(
                            controller: bioController,
                            label: isParent ? 'ملاحظات' : 'نبذة مختصرة',
                            hintText: 'اختياري',
                            maxLines: 3,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SheetPrimaryActionButton(
                            label: 'إنشاء المستخدم',
                            onTap: () {
                              if (formKey.currentState?.validate() != true) {
                                return;
                              }

                              Navigator.of(sheetContext).pop(
                                CreateUserDraft(
                                  role: selectedRole,
                                  fullName: fullNameController.text.trim(),
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                  phoneNumber: phoneController.text.trim(),
                                  address: addressController.text.trim(),
                                  specialization:
                                      specializationController.text.trim(),
                                  bio: bioController.text.trim(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    addressController.dispose();
    specializationController.dispose();
    bioController.dispose();

    return draft;
  }
}
