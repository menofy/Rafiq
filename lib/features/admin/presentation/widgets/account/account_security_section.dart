import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_account_validator.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';

class AccountSecuritySection extends StatelessWidget {
  const AccountSecuritySection({
    required this.formKey,
    required this.currentPasswordController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    required this.isSaving,
    required this.onChangePassword,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController currentPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final bool isSaving;
  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context) {
    return AdminSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _SectionTitle(
            title: 'الأمان',
            icon: Icons.lock_outline_rounded,
          ),
          const SizedBox(height: AppSpacing.md),
          Form(
            key: formKey,
            child: Column(
              children: [
                _PasswordInputField(
                  label: 'كلمة المرور الحالية',
                  controller: currentPasswordController,
                  validator: AdminAccountValidator.validateCurrentPassword,
                ),
                const SizedBox(height: AppSpacing.sm),
                _PasswordInputField(
                  label: 'كلمة المرور الجديدة',
                  controller: newPasswordController,
                  validator: AdminAccountValidator.validateNewPassword,
                ),
                const SizedBox(height: AppSpacing.sm),
                _PasswordInputField(
                  label: 'تأكيد كلمة المرور الجديدة',
                  controller: confirmPasswordController,
                  validator: (value) =>
                      AdminAccountValidator.validateConfirmPassword(
                    value,
                    newPasswordController.text,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isSaving ? null : onChangePassword,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      side: BorderSide(
                        color: AppColor.primaryColor.withValues(
                          alpha: 0.35,
                        ),
                      ),
                    ),
                    child: Text(
                      isSaving ? 'جارٍ التحديث...' : 'تغيير كلمة المرور',
                    ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColor.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColor.primaryColor,
            size: 18,
          ),
        ),
        const Spacer(),
        Text(
          title,
          style: TextStyle(
            color: context.adaptiveTextPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PasswordInputField extends StatelessWidget {
  const _PasswordInputField({
    required this.label,
    required this.controller,
    required this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      obscureText: true,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        filled: true,
        fillColor: context.adaptiveBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColor.primaryColor),
        ),
      ),
    );
  }
}
