import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_ui_components.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _didLoadArguments = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadArguments) {
      return;
    }
    _didLoadArguments = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      final routeEmail = args['email']?.toString();
      if (routeEmail != null && routeEmail.trim().isNotEmpty) {
        _emailController.text = routeEmail.trim();
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    String message;
    bool isSuccess = false;

    try {
      final email = _emailController.text.trim();
      final token = _tokenController.text.trim();
      final newPassword = _newPasswordController.text;

      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        await Future<void>.delayed(const Duration(milliseconds: 550));
      } else {
        await sl<AuthService>().resetPassword(
          email: email,
          token: token,
          newPassword: newPassword,
        );
      }

      message = 'تم تغيير كلمة المرور بنجاح.';
      isSuccess = true;
    } on ApiError catch (error) {
      message = error.getDisplayMessage();
    } catch (_) {
      message = 'تعذر إعادة تعيين كلمة المرور حاليًا.';
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

    if (isSuccess) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.loginScreen,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('إعادة تعيين كلمة المرور')),
        body: AuthPageFrame(
          child: AuthCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'أدخل كود إعادة التعيين وكلمة المرور الجديدة.',
                    style: TextStyle(fontSize: 14, height: 1.7),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 16),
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
                  ),
                  const SizedBox(height: 12),
                  AuthTextInput(
                    label: 'كود التحقق',
                    hint: 'أدخل الكود',
                    controller: _tokenController,
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'كود التحقق مطلوب';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  AuthTextInput(
                    label: 'كلمة المرور الجديدة',
                    hint: '********',
                    controller: _newPasswordController,
                    obscureText: true,
                    validator: (value) {
                      if ((value ?? '').length < 6) {
                        return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  AuthTextInput(
                    label: 'تأكيد كلمة المرور',
                    hint: '********',
                    controller: _confirmPasswordController,
                    obscureText: true,
                    validator: (value) {
                      if (value != _newPasswordController.text) {
                        return 'كلمتا المرور غير متطابقتين';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  PrimaryActionButton(
                    label: 'حفظ كلمة المرور',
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
