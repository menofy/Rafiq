import 'package:flutter/material.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_ui_components.dart';

class RegistrationSuccessPage extends StatelessWidget {
  const RegistrationSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: AuthPageFrame(
          child: AuthCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const AuthHeaderPanel(
                  title: 'تم إنشاء حسابك\nبنجاح',
                  showLogo: true,
                  height: 160,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 42, 24, 26),
                  child: Column(
                    children: [
                      Text(
                        'يتم مراجعة حساباتك الآن، وعندما تنتهي المراجعة سنتواصل معك عبر بريدك الإلكتروني أو رسالة نصية.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          height: 1.6,
                          color: context.adaptiveTextPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 48),
                      PrimaryActionButton(
                        label: 'تسجيل الدخول',
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            Routes.loginScreen,
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

