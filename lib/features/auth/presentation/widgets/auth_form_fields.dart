import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_ui_components.dart';

class AuthFormFields {
  /// Build login form fields
  static List<Widget> buildLoginFields({
    required TextEditingController emailController,
    required TextEditingController passwordController,
    required BuildContext context,
    required String? Function(String?) emailValidator,
    required String? Function(String?) passwordValidator,
  }) {
    return [
      AuthTextInput(
        label: 'البريد الإلكتروني',
        hint: 'أدخل البريد الإلكتروني',
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        validator: emailValidator,
        suffixIcon:
            Icon(Icons.email_outlined, color: context.adaptiveTextSecondary),
      ),
      const SizedBox(height: 14),
      AuthTextInput(
        label: 'كلمة المرور',
        hint: 'أدخل كلمة المرور',
        controller: passwordController,
        validator: passwordValidator,
        obscureText: true,
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed(Routes.forgotPasswordScreen),
          child: const Text(
            'نسيت كلمة المرور؟',
            style: TextStyle(
                color: AppColor.primaryColor, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ];
  }

  /// Build signup form fields
  static List<Widget> buildSignupFields({
    required TextEditingController fullNameController,
    required TextEditingController emailController,
    required TextEditingController phoneController,
    required TextEditingController passwordController,
    required TextEditingController confirmPasswordController,
    required BuildContext context,
    required bool isSpecialist,
    required String? specialty,
    required bool acceptedTerms,
    required String? Function(String?) emailValidator,
    required String? Function(String?) passwordValidator,
    required String? Function(String?) confirmPasswordValidator,
    required ValueChanged<String?> onSpecialtyChanged,
    required ValueChanged<bool> onTermsChanged,
  }) {
    return [
      AuthTextInput(
        label: 'الاسم الكامل',
        hint: 'أدخل اسمك كاملًا',
        controller: fullNameController,
        suffixIcon: Icon(Icons.person_outline_rounded,
            color: context.adaptiveTextSecondary),
      ),
      const SizedBox(height: 14),
      AuthTextInput(
        label: 'البريد الإلكتروني',
        hint: 'example@mail.com',
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        validator: emailValidator,
        suffixIcon:
            Icon(Icons.email_outlined, color: context.adaptiveTextSecondary),
      ),
      const SizedBox(height: 14),
      AuthTextInput(
        label: 'رقم الهاتف',
        hint: '01000000000',
        controller: phoneController,
        keyboardType: TextInputType.phone,
        suffixIcon:
            Icon(Icons.phone_outlined, color: context.adaptiveTextSecondary),
      ),
      if (isSpecialist) ...[
        const SizedBox(height: 14),
        AuthDropdownField(
          label: 'التخصص',
          hint: 'اختر التخصص',
          items: const ['علاج طبيعي', 'تخاطب', 'علاج وظيفي', 'تعديل سلوك'],
          value: specialty,
          onChanged: onSpecialtyChanged,
        ),
      ],
      const SizedBox(height: 14),
      AuthTextInput(
        label: 'كلمة المرور',
        hint: 'أدخل كلمة المرور',
        controller: passwordController,
        validator: passwordValidator,
        obscureText: true,
      ),
      const SizedBox(height: 14),
      AuthTextInput(
        label: 'تأكيد كلمة المرور',
        hint: 'أعد إدخال كلمة المرور',
        controller: confirmPasswordController,
        validator: confirmPasswordValidator,
        obscureText: true,
      ),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: acceptedTerms,
            activeColor: AppColor.primaryColor,
            onChanged: (value) {
              onTermsChanged(value ?? false);
            },
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text.rich(
                TextSpan(
                  text: 'أوافق على ',
                  style: TextStyle(
                      fontSize: 13, color: context.adaptiveTextSecondary),
                  children: [
                    const TextSpan(
                      text: 'الشروط والأحكام',
                      style: TextStyle(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' و'),
                    const TextSpan(
                      text: 'سياسة الخصوصية',
                      style: TextStyle(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
