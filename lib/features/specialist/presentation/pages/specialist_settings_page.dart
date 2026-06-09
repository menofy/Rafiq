import 'package:flutter/material.dart';
import 'package:rafiq_app/core/services/account_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/utils/helpers/media_picker_helper.dart';
import 'package:rafiq_app/features/specialist/presentation/pages/specialist_notifications_page.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_change_password_dialog.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_settings_widgets.dart';

class SpecialistSettingsPage extends StatefulWidget {
  const SpecialistSettingsPage({super.key});

  @override
  State<SpecialistSettingsPage> createState() => _SpecialistSettingsPageState();
}

class _SpecialistSettingsPageState extends State<SpecialistSettingsPage> {
  final ProfileImagesService _profileImagesService = ProfileImagesService();
  final MediaService _mediaService = MediaService();
  final AccountService _accountService = AccountService();

  String? _profileImageUrl;
  bool _imageLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final image = await _profileImagesService.getSpecialistProfileImage();
      if (!mounted) return;
      setState(
          () => _profileImageUrl = image.url.trim().isEmpty ? null : image.url);
    } catch (_) {
      // Ignore failure; image is optional.
    }
  }

  Future<void> _changeProfileImage() async {
    setState(() => _imageLoading = true);

    try {
      final pickedFile = await MediaPickerHelper.pickImageFile();
      if (pickedFile == null) {
        if (mounted) setState(() => _imageLoading = false);
        return;
      }

      final media = await _mediaService.uploadImage(
        file: pickedFile,
        category: MediaCategory.profileImage,
      );

      await _profileImagesService.setSpecialistProfileImage(mediaId: media.id);
      await _loadProfileImage();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث الصورة')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر رفع الصورة: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _imageLoading = false);
    }
  }

  Future<void> _deleteProfileImage() async {
    try {
      await _profileImagesService.deleteSpecialistProfileImage();

      if (!mounted) return;
      setState(() => _profileImageUrl = null);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف الصورة')),
      );
    } catch (_) {
      // Ignore failure; deletion is best-effort.
    }
  }

  Future<void> _changePassword() async {
    await showSpecialistChangePasswordDialog(
      context,
      accountService: _accountService,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات الحساب')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SpecialistProfileHeader(
            profileImageUrl: _profileImageUrl,
            isImageLoading: _imageLoading,
            onChangeProfileImage: _changeProfileImage,
            onDeleteProfileImage: _deleteProfileImage,
          ),
          const SizedBox(height: 16),
          SpecialistSettingsMenu(
            items: [
              SpecialistSettingsMenuItemData(
                title: 'تغيير كلمة المرور',
                onTap: _changePassword,
              ),
              SpecialistSettingsMenuItemData(
                title: 'الإشعارات',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SpecialistNotificationsPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
