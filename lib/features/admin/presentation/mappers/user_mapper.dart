import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_list_item.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/models/users/parent_profile_child_item.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/features/admin/data/models/user_management_models.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_status_helper.dart';

class UserMapper {
  static UserCardViewModel buildViewModel({
    required UserManagementItem user,
    required List<ParentProfileListItem> parentProfiles,
    required List<SpecialistListItem> specialists,
    required List<Child> children,
  }) {
    final normalizedRoles =
        user.roles.map((role) => role.trim().toLowerCase()).toList();

    final isParent = normalizedRoles.contains('parent');
    final isSpecialist = normalizedRoles.contains('specialist');

    List<ParentProfileChildItem> relatedChildren = [];

    if (isParent) {
      final parentProfile = parentProfiles.firstWhereOrNull(
        (item) => item.userId.trim() == user.userId.trim(),
      );

      relatedChildren = parentProfile?.children ?? [];
    }

    final specialist = specialists.firstWhereOrNull(
      (item) => item.userId.trim() == user.userId.trim(),
    );

    late final String displayName;
    late final String secondaryLine;
    late final AdminAvatarVariant avatar;
    late final UserCardStatus status;

    if (isParent) {
      final primaryChild =
          relatedChildren.isNotEmpty ? relatedChildren.first : null;

      final hasLinkedSpecialist = relatedChildren.any((item) {
        final linkedChild = children.firstWhereOrNull(
          (child) => child.id.trim() == item.childId.trim(),
        );
        final specialistId = linkedChild?.specialistProfileId?.trim() ?? '';
        return specialistId.isNotEmpty;
      });
      displayName = parentProfiles
              .firstWhereOrNull((p) => p.userId.trim() == user.userId.trim())
              ?.fullName ??
          AdminStatusHelper.nameFromEmail(user.email);

      secondaryLine = primaryChild != null
          ? 'طفل: ${primaryChild.fullName}'
          : 'ولي أمر بدون طفل مسجل';

      avatar = AdminStatusHelper.avatarForParent(primaryChild);

      status = !user.isActive
          ? UserCardStatus.inactive
          : hasLinkedSpecialist
              ? UserCardStatus.enabled
              : UserCardStatus.newUser;
    } else if (isSpecialist) {
      displayName = specialist?.fullName ??
          'د. ${AdminStatusHelper.nameFromEmail(user.email)}';
      secondaryLine = specialist?.specialization ?? 'أخصائي تأهيل';
      avatar = AdminStatusHelper.avatarForSpecialist(user.userId);
      status = user.isActive ? UserCardStatus.active : UserCardStatus.inactive;
    } else {
      displayName = AdminStatusHelper.nameFromEmail(user.email);
      secondaryLine =
          user.roles.isNotEmpty ? user.roles.join(' · ') : 'مستخدم على النظام';
      avatar = AdminStatusHelper.avatarForGeneric(user.userId);
      status = user.isActive ? UserCardStatus.active : UserCardStatus.inactive;
    }

    return UserCardViewModel(
      source: user,
      displayName: displayName,
      secondaryLine: secondaryLine,
      statusKey: status,
      avatar: avatar,
      isParent: isParent,
      isSpecialist: isSpecialist,
      relatedChildren: relatedChildren,
      specialist: specialist,
    );
  }

  static List<ParentProfileChildItem> resolvedChildrenFor({
    required UserCardViewModel vm,
    required List<Child> allChildren,
  }) {
    if (vm.relatedChildren.isNotEmpty) {
      return vm.relatedChildren;
    }

    if (vm.isSpecialist && vm.specialist != null) {
      final specialistChildren = allChildren
          .where(
            (child) =>
                child.specialistProfileId?.trim() ==
                vm.specialist!.specialistProfileId.trim(),
          )
          .map(
            (child) => ParentProfileChildItem(
              childId: child.id,
              fullName: child.fullName,
              dateOfBirth: child.dateOfBirth ?? '',
              gender: child.gender.name,
            ),
          )
          .toList(growable: false);

      if (specialistChildren.isNotEmpty) {
        return specialistChildren;
      }
    }

    return const [];
  }

  static Future<GuardianProfileSheetData> loadGuardianProfileSheetData({
    required UserCardViewModel vm,
    required List<ParentProfileListItem> parentProfiles,
    required List<Child> children,
  }) async {
    final parentProfileSummary = parentProfiles.firstWhereOrNull(
      (item) => item.userId.trim() == vm.source.userId.trim(),
    );
    final parentProfileId = parentProfileSummary?.parentProfileId.trim() ?? '';

    if (parentProfileId.isEmpty) {
      throw StateError('تعذر العثور على ملف ولي الأمر لهذا المستخدم.');
    }

    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return GuardianProfileSheetData(
        profile: parentProfileSummary!,
        email: vm.source.email,
        children: children
            .where(
              (child) => child.parentProfileId.trim() == parentProfileId,
            )
            .toList(growable: false),
      );
    }

    final adminService = sl<AdminService>();
    final profileFuture = adminService.getParentProfile(id: parentProfileId);
    final childrenFuture = adminService.getParentChildren(
      id: parentProfileId,
    );

    final profile = await profileFuture;
    final childrenResult = await childrenFuture;

    return GuardianProfileSheetData(
      profile: ParentProfileListItem(
        parentProfileId: profile.parentProfileId.trim().isNotEmpty
            ? profile.parentProfileId
            : parentProfileId,
        userId: profile.userId.trim().isNotEmpty
            ? profile.userId
            : vm.source.userId,
        fullName: profile.fullName.trim().isNotEmpty
            ? profile.fullName
            : (parentProfileSummary?.fullName ?? vm.displayName),
        phoneNumber: profile.phoneNumber ?? parentProfileSummary?.phoneNumber,
        address: profile.address ?? parentProfileSummary?.address,
        children: profile.children,
      ),
      email: vm.source.email,
      children: childrenResult.toList(growable: false),
    );
  }

  static Future<SpecialistProfileSheetData> loadSpecialistProfileSheetData({
    required UserCardViewModel vm,
    required List<SpecialistListItem> specialists,
    required List<Child> children,
  }) async {
    final specialistSummary = vm.specialist ??
        specialists.firstWhereOrNull(
          (item) => item.userId.trim() == vm.source.userId.trim(),
        );
    final specialistProfileId =
        specialistSummary?.specialistProfileId.trim() ?? '';

    if (specialistProfileId.isEmpty) {
      throw StateError('تعذر العثور على ملف الأخصائي لهذا المستخدم.');
    }

    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return SpecialistProfileSheetData(
        rawProfile: _buildMockSpecialistProfileData(
          vm: vm,
          specialistSummary: specialistSummary,
          specialistProfileId: specialistProfileId,
        ),
        children: children
            .where(
              (child) =>
                  child.specialistProfileId?.trim() == specialistProfileId,
            )
            .toList(growable: false),
      );
    }

    final adminService = sl<AdminService>();
    final profileFuture = adminService.getSpecialistProfileData(
      id: specialistProfileId,
    );
    final childrenFuture = adminService.getSpecialistChildren(
      id: specialistProfileId,
    );

    final rawProfile = await profileFuture;
    final childrenResult = await childrenFuture;
    final resolvedChildren = _resolveSpecialistChildren(
      specialistProfileId: specialistProfileId,
      remoteChildren: childrenResult,
      localChildren: children,
    );

    return SpecialistProfileSheetData(
      rawProfile: _mergeSpecialistProfileData(
        rawProfile: rawProfile,
        vm: vm,
        specialistSummary: specialistSummary,
        specialistProfileId: specialistProfileId,
      ),
      children: resolvedChildren,
    );
  }

  static List<Child> _resolveSpecialistChildren({
    required String specialistProfileId,
    required List<Child> remoteChildren,
    required List<Child> localChildren,
  }) {
    final remoteFiltered = remoteChildren
        .where(
          (child) => child.specialistProfileId?.trim() == specialistProfileId,
        )
        .toList(growable: false);

    if (remoteFiltered.isNotEmpty) {
      return remoteFiltered;
    }

    final localFiltered = localChildren
        .where(
          (child) => child.specialistProfileId?.trim() == specialistProfileId,
        )
        .toList(growable: false);

    if (localFiltered.isNotEmpty) {
      return localFiltered;
    }

    final remoteHasNoAssignments = remoteChildren.every(
      (child) => (child.specialistProfileId?.trim().isEmpty ?? true),
    );

    if (remoteHasNoAssignments) {
      return remoteChildren.toList(growable: false);
    }

    return const [];
  }

  static Map<String, dynamic> _buildMockSpecialistProfileData({
    required UserCardViewModel vm,
    required SpecialistListItem? specialistSummary,
    required String specialistProfileId,
  }) {
    return {
      'specialistProfileId': specialistProfileId,
      'userId': vm.source.userId,
      'fullName': specialistSummary?.fullName ?? vm.displayName,
      'email': specialistSummary?.email ?? vm.source.email,
      'specialization':
          specialistSummary?.specialization ?? vm.secondaryLine.trim(),
      'isActive': vm.source.isActive,
      if (specialistSummary?.profileImageUrl?.trim().isNotEmpty == true)
        'profileImageUrl': specialistSummary!.profileImageUrl,
    };
  }

  static Map<String, dynamic> _mergeSpecialistProfileData({
    required Map<String, dynamic> rawProfile,
    required UserCardViewModel vm,
    required SpecialistListItem? specialistSummary,
    required String specialistProfileId,
  }) {
    final resolved = Map<String, dynamic>.from(rawProfile);

    if ((resolved['specialistProfileId']?.toString().trim().isEmpty ?? true) &&
        (resolved['specialistId']?.toString().trim().isEmpty ?? true) &&
        (resolved['id']?.toString().trim().isEmpty ?? true)) {
      resolved['specialistProfileId'] = specialistProfileId;
    }

    if ((resolved['userId']?.toString().trim().isEmpty ?? true) &&
        (resolved['applicationUserId']?.toString().trim().isEmpty ?? true)) {
      resolved['userId'] = vm.source.userId;
    }

    if ((resolved['fullName']?.toString().trim().isEmpty ?? true) &&
        (resolved['name']?.toString().trim().isEmpty ?? true)) {
      resolved['fullName'] = specialistSummary?.fullName ?? vm.displayName;
    }

    if ((resolved['email']?.toString().trim().isEmpty ?? true)) {
      resolved['email'] = specialistSummary?.email ?? vm.source.email;
    }

    if ((resolved['specialization']?.toString().trim().isEmpty ?? true) &&
        (resolved['specialty']?.toString().trim().isEmpty ?? true)) {
      resolved['specialization'] =
          specialistSummary?.specialization ?? vm.secondaryLine.trim();
    }

    if ((resolved['profileImageUrl']?.toString().trim().isEmpty ?? true) &&
        specialistSummary?.profileImageUrl?.trim().isNotEmpty == true) {
      resolved['profileImageUrl'] = specialistSummary!.profileImageUrl;
    }

    if (!resolved.containsKey('isActive') && !resolved.containsKey('active')) {
      resolved['isActive'] = vm.source.isActive;
    }

    return resolved;
  }
}
