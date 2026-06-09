import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

/// Profile header card displaying specialist image, name, and image management options
class SpecialistProfileHeader extends StatelessWidget {
  const SpecialistProfileHeader({
    required this.profileImageUrl,
    required this.isImageLoading,
    required this.onChangeProfileImage,
    required this.onDeleteProfileImage,
    super.key,
  });

  final String? profileImageUrl;
  final bool isImageLoading;
  final VoidCallback onChangeProfileImage;
  final VoidCallback onDeleteProfileImage;

  @override
  Widget build(BuildContext context) {
    final name =
        context.read<AuthCubit>().state.session?.fullName ?? 'الأخصائي';

    return SpecialistGradientCard(
      child: Column(
        children: [
          // Profile image with edit button
          Stack(
            children: [
              CircleAvatar(
                radius: 45,
                backgroundImage: profileImageUrl != null
                    ? NetworkImage(profileImageUrl!)
                    : null,
                child: profileImageUrl == null
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
              if (isImageLoading)
                const Positioned.fill(
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: isImageLoading ? null : onChangeProfileImage,
                  child: const CircleAvatar(
                    radius: 14,
                    child: Icon(Icons.edit, size: 14),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          // Specialist name
          Text(
            name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Delete image button
          TextButton(
            onPressed: onDeleteProfileImage,
            child: const Text('حذف الصورة'),
          )
        ],
      ),
    );
  }
}

/// Settings menu item - reusable list tile for settings options
class SpecialistSettingsMenuItem extends StatelessWidget {
  const SpecialistSettingsMenuItem({
    required this.title,
    required this.onTap,
    super.key,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, textAlign: TextAlign.right),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}

/// Settings menu card containing multiple menu items
class SpecialistSettingsMenu extends StatelessWidget {
  const SpecialistSettingsMenu({
    required this.items,
    super.key,
  });

  final List<SpecialistSettingsMenuItemData> items;

  @override
  Widget build(BuildContext context) {
    return SpecialistSurfaceCard(
      child: Column(
        children: items
            .map((item) => SpecialistSettingsMenuItem(
                  title: item.title,
                  onTap: item.onTap,
                ))
            .toList(),
      ),
    );
  }
}

/// Data class for settings menu items
class SpecialistSettingsMenuItemData {
  SpecialistSettingsMenuItemData({
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;
}
