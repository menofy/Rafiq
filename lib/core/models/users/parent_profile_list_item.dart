import 'package:rafiq_app/core/models/users/parent_profile_child_item.dart';

class ParentProfileListItem {
  final String parentProfileId;
  final String userId;
  final String fullName;
  final String? phoneNumber;
  final String? address;
  final List<ParentProfileChildItem> children;

  ParentProfileListItem({
    required this.parentProfileId,
    required this.userId,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.children,
  });

  factory ParentProfileListItem.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] ?? json['childrenSnapshot'];

    return ParentProfileListItem(
      parentProfileId:
          json['parentProfileId']?.toString() ?? json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ??
          json['applicationUserId']?.toString() ??
          '',
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      address: json['address']?.toString(),
      children: (rawChildren is List ? rawChildren : const [])
          .whereType<Map<String, dynamic>>()
          .map(ParentProfileChildItem.fromJson)
          .toList(),
    );
  }
}
