import 'package:rafiq_app/core/utils/enums/enums.dart';

class Media {
  final String id;
  final String url;
  final String? thumbnailUrl;
  final String publicId;
  final String? description;
  final MediaCategory category;
  final String uploadedByUserId;
  final String? childId;
  final DateTime uploadedAt;
  final bool isDeleted;

  Media({
    required this.id,
    required this.url,
    required this.thumbnailUrl,
    required this.publicId,
    required this.description,
    required this.category,
    required this.uploadedByUserId,
    required this.childId,
    required this.uploadedAt,
    required this.isDeleted,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['id']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString(),
      publicId: json['publicId']?.toString() ?? '',
      description: json['description']?.toString(),
      category: MediaCategory.fromValue(
            (json['category'] is int)
                ? json['category'] as int
                : int.tryParse(json['category']?.toString() ?? '1') ?? 1,
          ) ??
          MediaCategory.exerciseDemo,
      uploadedByUserId: json['uploadedByUserId']?.toString() ??
          json['createdByUserId']?.toString() ??
          '',
      childId: json['childId']?.toString(),
      uploadedAt: DateTime.tryParse(
            json['uploadedAt']?.toString() ??
                json['createdAtUtc']?.toString() ??
                DateTime.now().toUtc().toIso8601String(),
          ) ??
          DateTime.now().toUtc(),
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'thumbnailUrl': thumbnailUrl,
      'publicId': publicId,
      'description': description,
      'category': category.value,
      'uploadedByUserId': uploadedByUserId,
      'childId': childId,
      'uploadedAt': uploadedAt.toUtc().toIso8601String(),
      'isDeleted': isDeleted,
    };
  }
}
