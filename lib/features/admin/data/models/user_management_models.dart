import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_list_item.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_child_item.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_status_helper.dart';

extension ListFirstWhereOrNull<T> on List<T> {
  T? firstWhereOrNull(bool Function(T item) test) {
    for (final item in this) {
      if (test(item)) {
        return item;
      }
    }
    return null;
  }
}

enum UsersFilter {
  all('الكل'),
  active('نشط'),
  newUser('جديد'),
  stopped('متوقف');

  const UsersFilter(this.label);
  final String label;
}

enum UserCardStatus {
  active,
  enabled,
  newUser,
  inactive,
}

enum UserCardMenuAction {
  edit,
  resetPassword,
  toggleStatus,
  deactivate;

  /// Translates the menu action to Arabic display label
  String get label => switch (this) {
        UserCardMenuAction.edit => 'تعديل البيانات',
        UserCardMenuAction.resetPassword => 'إعادة تعيين كلمة المرور',
        UserCardMenuAction.toggleStatus => 'تعديل حالة الحساب',
        UserCardMenuAction.deactivate => 'إيقاف الحساب مؤقتاً',
      };
}

enum CreateUserRole {
  parent('parent', 'ولي أمر', 'Parent'),
  specialist('specialist', 'أخصائي', 'Specialist');

  const CreateUserRole(this.value, this.label, this.apiRole);

  final String value;
  final String label;
  final String apiRole;
}

class CreateUserDraft {
  const CreateUserDraft({
    required this.role,
    required this.fullName,
    required this.email,
    required this.password,
    required this.phoneNumber,
    required this.address,
    required this.specialization,
    required this.bio,
  });

  final CreateUserRole role;
  final String fullName;
  final String email;
  final String password;
  final String phoneNumber;
  final String address;
  final String specialization;
  final String bio;
}

class GuardianProfileSheetData {
  const GuardianProfileSheetData({
    required this.profile,
    required this.email,
    required this.children,
  });

  final ParentProfileListItem profile;
  final String email;
  final List<Child> children;

  String get displayName {
    final value = profile.fullName.trim();
    return value.isEmpty ? 'ولي أمر' : value;
  }

  String get displayEmail {
    final value = email.trim();
    return value.isEmpty ? 'غير متوفر' : value;
  }
}

class SpecialistProfileSheetData {
  const SpecialistProfileSheetData({
    required this.rawProfile,
    required this.children,
  });

  final Map<String, dynamic> rawProfile;
  final List<Child> children;

  String get displayName => AdminStatusHelper.firstNonEmptyString(
        rawProfile,
        const ['fullName', 'name'],
        fallback: 'أخصائي',
      );

  String get displayEmail => AdminStatusHelper.firstNonEmptyString(
        rawProfile,
        const ['email'],
        fallback: 'غير متوفر',
      );

  String? get displaySpecialization {
    final value = AdminStatusHelper.firstNonEmptyString(
      rawProfile,
      const ['specialization', 'specialty'],
    );
    return value.trim().isEmpty ? null : value;
  }
}

class AdminAvatarVariant {
  const AdminAvatarVariant({
    required this.emoji,
    required this.background,
  });

  final String emoji;
  final Color background;
}

class UserCardViewModel {
  const UserCardViewModel({
    required this.source,
    required this.displayName,
    required this.secondaryLine,
    required this.statusKey,
    required this.avatar,
    required this.isParent,
    required this.isSpecialist,
    required this.relatedChildren,
    required this.specialist,
  });

  final UserManagementItem source;
  final String displayName;
  final String secondaryLine;
  final UserCardStatus statusKey;
  final AdminAvatarVariant avatar;
  final bool isParent;
  final bool isSpecialist;
  final List<ParentProfileChildItem> relatedChildren;
  final SpecialistListItem? specialist;

  String get statusLabel => switch (statusKey) {
        UserCardStatus.active => 'نشط',
        UserCardStatus.enabled => 'مفعل',
        UserCardStatus.newUser => 'جديد',
        UserCardStatus.inactive => 'غير مفعل',
      };

  Color get badgeBackground => switch (statusKey) {
        UserCardStatus.active => const Color(0xFFE5F7F2),
        UserCardStatus.enabled => const Color(0xFFEAF2FF),
        UserCardStatus.newUser => const Color(0xFFE9F7FF),
        UserCardStatus.inactive => const Color(0xFFFFEFE6),
      };

  Color get badgeForeground => switch (statusKey) {
        UserCardStatus.active => const Color(0xFF1A9D78),
        UserCardStatus.enabled => const Color(0xFF4D74FF),
        UserCardStatus.newUser => const Color(0xFF2E90FA),
        UserCardStatus.inactive => const Color(0xFFE67E22),
      };
}

class SheetOption {
  const SheetOption({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;
}

class SchedulePreviewItem {
  const SchedulePreviewItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.footerLabel,
    this.statusLabel,
    this.statusBackground,
    this.statusForeground,
    this.actionLabel,
    this.highlighted = false,
  });

  final String title;
  final String subtitle;
  final String time;
  final String footerLabel;
  final String? statusLabel;
  final Color? statusBackground;
  final Color? statusForeground;
  final String? actionLabel;
  final bool highlighted;
}
