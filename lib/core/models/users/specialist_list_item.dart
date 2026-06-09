class SpecialistListItem {
  final String specialistProfileId;
  final String userId;
  final String fullName;
  final String email;
  final String? specialization;
  final String? profileImageUrl;

  SpecialistListItem({
    required this.specialistProfileId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.specialization,
    required this.profileImageUrl,
  });

  factory SpecialistListItem.fromJson(Map<String, dynamic> json) {
    return SpecialistListItem(
      specialistProfileId: json['specialistProfileId']?.toString() ??
          json['specialistId']?.toString() ??
          json['id']?.toString() ??
          '',
      userId: json['userId']?.toString() ??
          json['applicationUserId']?.toString() ??
          '',
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      specialization:
          json['specialization']?.toString() ?? json['specialty']?.toString(),
      profileImageUrl: json['profileImageUrl']?.toString() ??
          json['imageUrl']?.toString() ??
          json['avatarUrl']?.toString(),
    );
  }
}
