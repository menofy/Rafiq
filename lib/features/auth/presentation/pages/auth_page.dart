import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/routing/routes.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_ui_components.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/role_toggle.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_form_fields.dart';
import 'package:rafiq_app/features/children/presentation/pages/child_registration_page.dart';

enum AuthMode { signup, login }

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.mode,
    this.forcedRole,
  });

  final AuthMode mode;
  final AuthRole? forcedRole;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSpecialist = false;
  bool _acceptedTerms = true;
  String? _specialty;

  bool get _isLogin => widget.mode == AuthMode.login;
  bool get _showRoleToggle => widget.forcedRole == null;
  AuthRole get _selectedRole =>
      widget.forcedRole ??
      (_isSpecialist ? AuthRole.specialist : AuthRole.guardian);

  @override
  void initState() {
    super.initState();
    _isSpecialist = widget.forcedRole == AuthRole.specialist;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isLogin) {
      context.read<AuthCubit>().login(
            email: _emailController.text,
            password: _passwordController.text,
            role: _selectedRole,
          );
      return;
    }

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('من فضلك وافق على الشروط والأحكام أولًا.')),
      );
      return;
    }

    // تسجيل جديد
    if (_isSpecialist) {
      context.read<AuthCubit>().registerSpecialist(
            email: _emailController.text,
            password: _passwordController.text,
            fullName: _fullNameController.text,
            phoneNumber: _phoneController.text,
            specialization: _specialty ?? 'أخصائي',
          );
      return;
    }

    // تسجيل ولي أمر
    context.read<AuthCubit>().registerParent(
          email: _emailController.text,
          password: _passwordController.text,
          fullName: _fullNameController.text,
          phoneNumber: _phoneController.text,
        );
  }

  void _navigateToOppositeMode() {
    Navigator.of(context).pushReplacementNamed(
      _isLogin ? Routes.signupScreen : Routes.loginScreen,
    );
  }

  void _submitGoogleAuth() {
    if (!_isLogin && _selectedRole == AuthRole.specialist) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('التسجيل باستخدام Google متاح لولي الأمر فقط حاليًا.'),
        ),
      );
      return;
    }

    context.read<AuthCubit>().loginWithGoogle(
          fallbackRole: _selectedRole,
        );
  }

  void _openGuardianChildRegistration() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const ChildRegistrationPage(),
      ),
      (route) => false,
    );
  }

  void _navigateByRole(AuthRole role) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      switch (role) {
        AuthRole.admin => Routes.adminDashboardScreen,
        AuthRole.specialist => Routes.specialistHomeScreen,
        AuthRole.guardian => Routes.homeScreen,
      },
      (route) => false,
    );
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    final email = value.trim();
    if (!email.contains('@') || !email.contains('.')) {
      return 'أدخل بريدًا إلكترونيًا صحيحًا';
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    final passwordError = _passwordValidator(value);
    if (passwordError != null) {
      return passwordError;
    }
    if (value != _passwordController.text) {
      return 'كلمتا المرور غير متطابقتين';
    }
    return null;
  }

  Widget _buildGoogleButton({required bool isLoading}) {
    return SecondaryOutlinedButton(
      label: _isLogin ? 'الدخول باستخدام Google' : 'التسجيل باستخدام Google',
      onPressed: isLoading ? null : _submitGoogleAuth,
      leading: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(11),
        ),
        child: const Text(
          'G',
          style: TextStyle(
            color: Color(0xFFDB4437),
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated && state.session != null) {
          if (!_isLogin && state.session!.role == AuthRole.guardian) {
            _openGuardianChildRegistration();
          } else {
            _navigateByRole(state.session!.role);
          }
        }
        if (state.status == AuthStatus.failure && state.errorMessage != null) {
          final requiresReset =
              state.errorMessage!.contains('يجب تغيير كلمة المرور');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
          if (requiresReset) {
            Navigator.of(context).pushNamed(Routes.resetPasswordScreen);
          }
          context.read<AuthCubit>().clearTransientError();
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final isLoading = state.status == AuthStatus.loading;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: Stack(
                children: [
                  AuthPageFrame(
                    child: AuthCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          AuthHeaderPanel(
                            title: _isLogin ? 'رفيق' : 'إنشاء حساب جديد',
                            subtitle: _isLogin
                                ? 'البرنامج الداعم لأطفال الشلل الدماغي'
                                : 'انضم إلى عائلة رفيق',
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  if (_showRoleToggle) ...[
                                    RoleToggle(
                                      isSpecialist: _isSpecialist,
                                      onChanged: (value) {
                                        setState(() {
                                          _isSpecialist = value;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                  if (_isLogin)
                                    ...AuthFormFields.buildLoginFields(
                                      emailController: _emailController,
                                      passwordController: _passwordController,
                                      context: context,
                                      emailValidator: _emailValidator,
                                      passwordValidator: _passwordValidator,
                                    )
                                  else
                                    ...AuthFormFields.buildSignupFields(
                                      fullNameController: _fullNameController,
                                      emailController: _emailController,
                                      phoneController: _phoneController,
                                      passwordController: _passwordController,
                                      confirmPasswordController:
                                          _confirmPasswordController,
                                      context: context,
                                      isSpecialist: _isSpecialist,
                                      specialty: _specialty,
                                      acceptedTerms: _acceptedTerms,
                                      emailValidator: _emailValidator,
                                      passwordValidator: _passwordValidator,
                                      confirmPasswordValidator:
                                          _confirmPasswordValidator,
                                      onSpecialtyChanged: (value) {
                                        setState(() {
                                          _specialty = value;
                                        });
                                      },
                                      onTermsChanged: (value) {
                                        setState(() {
                                          _acceptedTerms = value;
                                        });
                                      },
                                    ),
                                  if (!_isLogin &&
                                      _selectedRole == AuthRole.guardian) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color:
                                            context.semanticColors.surfaceSoft,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Text(
                                        'بعد تسجيل ولي الأمر سيتم الانتقال مباشرة إلى بيانات الطفل.',
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  PrimaryActionButton(
                                    label: _isLogin
                                        ? 'تسجيل الدخول'
                                        : 'إنشاء الحساب',
                                    backgroundColor: _isLogin
                                        ? const Color(0xFF89D9D8)
                                        : AppColor.primaryColor,
                                    onPressed: isLoading ? null : _submit,
                                  ),
                                  const SizedBox(height: 14),
                                  if (_isLogin) ...[
                                    TextButton(
                                      onPressed: isLoading
                                          ? null
                                          : _navigateToOppositeMode,
                                      child: Text.rich(
                                        TextSpan(
                                          text: 'ليس لديك حساب؟ ',
                                          style: TextStyle(
                                              fontSize: 15,
                                              color: context
                                                  .adaptiveTextSecondary),
                                          children: [
                                            const TextSpan(
                                              text: 'إنشاء حساب جديد',
                                              style: TextStyle(
                                                  color: AppColor.primaryColor,
                                                  fontWeight: FontWeight.w700),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const AuthDivider(),
                                    const SizedBox(height: 16),
                                    _buildGoogleButton(isLoading: isLoading),
                                  ] else ...[
                                    const AuthDivider(
                                      label: 'أو أكمل باستخدام',
                                    ),
                                    const SizedBox(height: 16),
                                    _buildGoogleButton(isLoading: isLoading),
                                    const SizedBox(height: 12),
                                    TextButton(
                                      onPressed: isLoading
                                          ? null
                                          : _navigateToOppositeMode,
                                      child: Text.rich(
                                        TextSpan(
                                          text: 'لديك حساب بالفعل؟ ',
                                          style: TextStyle(
                                              fontSize: 15,
                                              color: context
                                                  .adaptiveTextSecondary),
                                          children: [
                                            const TextSpan(
                                              text: 'تسجيل الدخول',
                                              style: TextStyle(
                                                  color: AppColor.primaryColor,
                                                  fontWeight: FontWeight.w700),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isLoading)
                    Positioned.fill(
                      child: ColoredBox(
                        color: AppColor.black.withValues(alpha: 0.08),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
