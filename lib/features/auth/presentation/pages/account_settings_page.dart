import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/auth/presentation/widgets/auth_ui_components.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  final _passwordFormKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSavingPassword = false;
  bool _isLoadingImage = false;
  bool _isUpdatingImage = false;

  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  AuthRole _currentRole() {
    return context.read<AuthCubit>().state.session?.role ?? AuthRole.guardian;
  }

  bool _supportsProfileImage(AuthRole role) {
    return role == AuthRole.guardian || role == AuthRole.specialist;
  }

  Future<void> _loadProfileImage() async {
    final role = _currentRole();
    if (!_supportsProfileImage(role)) {
      return;
    }

    setState(() {
      _isLoadingImage = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _profileImageUrl = null;
      } else {
        final profileService = sl<ProfileImagesService>();
        final response = role == AuthRole.guardian
            ? await profileService.getParentProfileImage()
            : await profileService.getSpecialistProfileImage();
        _profileImageUrl = response.url.trim().isEmpty ? null : response.url;
      }
    } on ApiError catch (error) {
      if (error.status == 404) {
        _profileImageUrl = null;
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحميل صورة الملف الشخصي.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isLoadingImage = false;
    });
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSavingPassword = true);
    String message;

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      } else {
        await sl<AuthService>().changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );
      }

      message = 'تم تحديث كلمة المرور بنجاح.';
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    } on ApiError catch (error) {
      message = error.getDisplayMessage();
    } catch (_) {
      message = 'تعذر تحديث كلمة المرور حاليًا.';
    }

    if (!mounted) {
      return;
    }
    setState(() => _isSavingPassword = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _uploadProfileImage() async {
    final role = _currentRole();
    if (!_supportsProfileImage(role)) {
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      _isUpdatingImage = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _profileImageUrl = picked.path;
      } else {
        final media = await sl<MediaService>().uploadImage(
          file: File(picked.path),
          category: MediaCategory.profileImage,
          description: 'Profile Image',
        );

        final profileService = sl<ProfileImagesService>();
        if (role == AuthRole.guardian) {
          await profileService.setParentProfileImage(mediaId: media.id);
        } else {
          await profileService.setSpecialistProfileImage(mediaId: media.id);
        }

        await _loadProfileImage();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث الصورة الشخصية بنجاح.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر رفع الصورة الشخصية حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isUpdatingImage = false;
    });
  }

  Future<void> _removeProfileImage() async {
    final role = _currentRole();
    if (!_supportsProfileImage(role)) {
      return;
    }

    setState(() {
      _isUpdatingImage = true;
    });

    try {
      if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
        _profileImageUrl = null;
      } else {
        final profileService = sl<ProfileImagesService>();
        if (role == AuthRole.guardian) {
          await profileService.deleteParentProfileImage();
        } else {
          await profileService.deleteSpecialistProfileImage();
        }
        _profileImageUrl = null;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف الصورة الشخصية.')),
        );
      }
    } on ApiError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.getDisplayMessage())),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حذف الصورة الشخصية حاليًا.')),
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isUpdatingImage = false;
    });
  }

  ImageProvider<Object>? _resolveImageProvider(String? value) {
    final url = value?.trim();
    if (url == null || url.isEmpty) {
      return null;
    }

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url);
    }

    final file = File(url);
    if (file.existsSync()) {
      return FileImage(file);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select((AuthCubit cubit) => cubit.state.session);
    final fullName = (session?.fullName ?? '').trim().isNotEmpty
        ? session!.fullName
        : 'مستخدم التطبيق';
    final email =
        (session?.email ?? '').trim().isNotEmpty ? session!.email : 'غير متاح';
    final role = session?.role.arabicLabel ?? 'غير محدد';
    final supportsImage = _supportsProfileImage(_currentRole());
    final imageProvider = _resolveImageProvider(_profileImageUrl);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(title: const Text('إعدادات الحساب')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.adaptiveSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: const Color(0xFFE8F5F4),
                    backgroundImage: imageProvider,
                    child: imageProvider == null
                        ? const Icon(
                            Icons.person_rounded,
                            color: AppColor.primaryColor,
                            size: 34,
                          )
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    fullName,
                    style: TextStyle(
                      color: context.adaptiveTextPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    email,
                    style: TextStyle(
                      color: context.adaptiveTextSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      role,
                      style: const TextStyle(
                        color: AppColor.primaryColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (supportsImage) ...[
              const SizedBox(height: 14),
              AuthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'الصورة الشخصية',
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isLoadingImage
                          ? 'جارٍ تحميل الصورة الحالية...'
                          : (_profileImageUrl == null || _profileImageUrl!.isEmpty)
                              ? 'لا توجد صورة شخصية مضافة.'
                              : 'الصورة الشخصية محدثة.',
                      style: TextStyle(
                        color: context.adaptiveTextSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: (_isUpdatingImage || _isLoadingImage)
                                ? null
                                : _removeProfileImage,
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('حذف الصورة'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: (_isUpdatingImage || _isLoadingImage)
                                ? null
                                : _uploadProfileImage,
                            icon: const Icon(Icons.upload_rounded),
                            label: const Text('رفع صورة'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            AuthCard(
              child: Form(
                key: _passwordFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'تغيير كلمة المرور',
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AuthTextInput(
                      label: 'كلمة المرور الحالية',
                      controller: _currentPasswordController,
                      obscureText: true,
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'أدخل كلمة المرور الحالية';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AuthTextInput(
                      label: 'كلمة المرور الجديدة',
                      controller: _newPasswordController,
                      obscureText: true,
                      validator: (value) {
                        if ((value ?? '').trim().length < 6) {
                          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AuthTextInput(
                      label: 'تأكيد كلمة المرور الجديدة',
                      controller: _confirmPasswordController,
                      obscureText: true,
                      validator: (value) {
                        if (value != _newPasswordController.text) {
                          return 'كلمتا المرور غير متطابقتين';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    PrimaryActionButton(
                      label: 'تحديث كلمة المرور',
                      onPressed: _isSavingPassword ? null : _changePassword,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'كل تدفقات الصفحة جاهزة للـ API: تغيير كلمة المرور + إدارة صورة الملف الشخصي (رفع/تعيين/حذف).',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.adaptiveTextSecondary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
