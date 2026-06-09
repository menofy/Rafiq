class MediaLibraryViewModel {
  const MediaLibraryViewModel({
    required this.title,
    required this.categoryLabel,
    required this.uploadDate,
    required this.isVideo,
  });

  final String title;
  final String categoryLabel;
  final String uploadDate;
  final bool isVideo;
}
