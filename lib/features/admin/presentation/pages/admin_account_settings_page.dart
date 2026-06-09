import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/account/account_profile_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/account/account_notifications_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/account/account_security_section.dart';
import 'package:rafiq_app/features/admin/presentation/widgets/admin_shared_widgets.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';

class AdminAccountSettingsPage extends StatefulWidget {
  const AdminAccountSettingsPage({super.key});

  @override
  State<AdminAccountSettingsPage> createState() =>
      _AdminAccountSettingsPageState();
}

class _AdminAccountSettingsPageState extends State<AdminAccountSettingsPage> {
  final _passwordFormKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _appointmentNotifications = true;
  bool _messageNotifications = true;
  bool _isSavingPassword = false;
  bool _isSavingImage = false;

  String? _selectedImagePath;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _selectedImagePath = picked.path;
    });
  }

  Future<void> _saveProfileImage() async {
    if (_selectedImagePath == null || _selectedImagePath!.trim().isEmpty) {
      _showSnack('اختر صورة أولًا قبل الحفظ.');
      return;
    }

    setState(() {
      _isSavingImage = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 450));

    if (!mounted) {
      return;
    }

    setState(() {
      _isSavingImage = false;
    });

    _showSnack(
      'تم حفظ معاينة الصورة لهذه الجلسة. يمكن ربطها لاحقًا مع API الأدمن.',
    );
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSavingPassword = true;
    });

    String message;

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      } else {
        await sl<AuthService>().changePassword(
          currentPassword: _currentPasswordController.text.trim(),
          newPassword: _newPasswordController.text.trim(),
        );
      }

      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      message = 'تم تحديث كلمة المرور بنجاح.';
    } catch (_) {
      message = 'تعذر تحديث كلمة المرور حاليًا.';
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSavingPassword = false;
    });

    _showSnack(message);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  ImageProvider<Object>? _imageProvider() {
    final path = _selectedImagePath?.trim();
    if (path == null || path.isEmpty) {
      return null;
    }

    final file = File(path);
    if (!file.existsSync()) {
      return null;
    }

    return FileImage(file);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select((AuthCubit cubit) => cubit.state.session);
    final displayName = (session?.fullName ?? '').trim().isNotEmpty
        ? session!.fullName
        : 'مدير النظام';
    final email = (session?.email ?? '').trim().isNotEmpty
        ? session!.email
        : 'admin@rafiq.app';
    final roleLabel = session?.role.arabicLabel ?? 'أدمن';
    final imageProvider = _imageProvider();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('إعدادات الحساب'),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            AdminGradientCard(
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'إعدادات حساب الأدمن',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'إدارة الملف المهني والتنبيهات وكلمة المرور من مكان واحد.',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AccountProfileSection(
              displayName: displayName,
              email: email,
              roleLabel: roleLabel,
              imageProvider: imageProvider,
              isSaving: _isSavingImage,
              onPickImage: _pickProfileImage,
              onSaveImage: _saveProfileImage,
            ),
            const SizedBox(height: AppSpacing.md),
            AccountNotificationsSection(
              appointmentNotifications: _appointmentNotifications,
              messageNotifications: _messageNotifications,
              onAppointmentChanged: (value) {
                setState(() {
                  _appointmentNotifications = value;
                });
              },
              onMessageChanged: (value) {
                setState(() {
                  _messageNotifications = value;
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AccountSecuritySection(
              formKey: _passwordFormKey,
              currentPasswordController: _currentPasswordController,
              newPasswordController: _newPasswordController,
              confirmPasswordController: _confirmPasswordController,
              isSaving: _isSavingPassword,
              onChangePassword: _changePassword,
            ),
          ],
        ),
      ),
    );
  }
}
