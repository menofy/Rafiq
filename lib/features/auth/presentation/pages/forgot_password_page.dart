import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_ui_components.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    String feedbackMessage;
    bool isSuccess = false;

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        await Future<void>.delayed(const Duration(milliseconds: 450));
      } else {
        await sl<AuthService>().forgotPassword(email: email);
      }

      feedbackMessage = 'إذا كان البريد مسجلًا فستصلك رسالة إعادة التعيين.';
      isSuccess = true;
    } on ApiError catch (error) {
      feedbackMessage = error.getDisplayMessage();
    } catch (_) {
      feedbackMessage = 'تعذر إرسال رابط إعادة التعيين حاليًا.';
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(feedbackMessage)));

    if (isSuccess) {
      Navigator.of(context).pushNamed(
        Routes.resetPasswordScreen,
        arguments: {'email': email},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('نسيت كلمة المرور')),
        body: AuthPageFrame(
          child: AuthCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'أدخل بريدك الإلكتروني لإرسال رابط استعادة كلمة المرور.',
                    style: TextStyle(fontSize: 14, height: 1.7),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 18),
                  AuthTextInput(
                    label: 'البريد الإلكتروني',
                    hint: 'example@mail.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return 'البريد الإلكتروني مطلوب';
                      if (!v.contains('@') || !v.contains('.')) {
                        return 'أدخل بريدًا صحيحًا';
                      }
                      return null;
                    },
                    suffixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: 18),
                  PrimaryActionButton(
                    label: 'إرسال الرابط',
                    onPressed: _isLoading ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
