import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/users/parent_profile_child_item.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';

class AdminStatusHelper {
  /// Extracts and cleans a user name from their email address.
  static String nameFromEmail(String email) {
    final localPart = email.split('@').first.trim();
    if (localPart.isEmpty) {
      return 'مستخدم';
    }

    final cleaned = localPart
        .replaceAll('.', ' ')
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .trim();
    if (cleaned.isEmpty) {
      return 'مستخدم';
    }

    return cleaned
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map(
          (part) => part[0].toUpperCase() + part.substring(1),
        )
        .join(' ');
  }

  /// Resolves the avatar variant for a parent based on child data.
  static AdminAvatarVariant avatarForParent(
    ParentProfileChildItem? child,
  ) {
    final isFemale = child?.gender.toLowerCase() == 'female';
    return AdminAvatarVariant(
      emoji: isFemale ? '🧕' : '👦',
      background: isFemale ? const Color(0xFFF1E5D6) : const Color(0xFFFFE0B2),
    );
  }

  /// Resolves the avatar variant for a specialist.
  static AdminAvatarVariant avatarForSpecialist(String userId) {
    final variants = <AdminAvatarVariant>[
      const AdminAvatarVariant(
        emoji: '👨‍⚕️',
        background: Color(0xFFFFD7C7),
      ),
      const AdminAvatarVariant(
        emoji: '👩‍⚕️',
        background: Color(0xFFFFE1EA),
      ),
    ];
    return variants[userId.hashCode.abs() % variants.length];
  }

  /// Resolves the avatar variant for a generic user.
  static AdminAvatarVariant avatarForGeneric(String userId) {
    final variants = <AdminAvatarVariant>[
      const AdminAvatarVariant(
        emoji: '👤',
        background: Color(0xFFE2E8F0),
      ),
      const AdminAvatarVariant(
        emoji: '👨',
        background: Color(0xFFE5F2FF),
      ),
    ];
    return variants[userId.hashCode.abs() % variants.length];
  }

  /// Resolves a first non-empty string from a map by trying multiple keys.
  static String firstNonEmptyString(
    Map<String, dynamic> source,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = source[key]?.toString().trim() ?? '';
      if (value.isNotEmpty) {
        return value;
      }
    }
    return fallback;
  }
}
