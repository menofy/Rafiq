class Exercise {
  final String id;
  final String name;
  final String exerciseType;
  final String? description;
  final String mediaId;
  final String mediaUrl;
  final String? mediaThumbnailUrl;
  final bool isActive;

  Exercise({
    required this.id,
    required this.name,
    required this.exerciseType,
    required this.description,
    required this.mediaId,
    required this.mediaUrl,
    required this.mediaThumbnailUrl,
    required this.isActive,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      exerciseType: json['exerciseType']?.toString() ?? '',
      description: json['description']?.toString(),
      mediaId: json['mediaId']?.toString() ?? '',
      mediaUrl: json['mediaUrl']?.toString() ?? '',
      mediaThumbnailUrl: json['mediaThumbnailUrl']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'exerciseType': exerciseType,
      'description': description,
      'mediaId': mediaId,
      'mediaUrl': mediaUrl,
      'mediaThumbnailUrl': mediaThumbnailUrl,
      'isActive': isActive,
    };
  }
}
