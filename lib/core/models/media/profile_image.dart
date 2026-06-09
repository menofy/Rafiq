class ProfileImage {
  final String mediaId;
  final String url;
  final String? thumbnailUrl;

  ProfileImage({
    required this.mediaId,
    required this.url,
    required this.thumbnailUrl,
  });

  factory ProfileImage.fromJson(Map<String, dynamic> json) {
    return ProfileImage(
      mediaId: json['mediaId']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mediaId': mediaId,
      'url': url,
      'thumbnailUrl': thumbnailUrl,
    };
  }
}
