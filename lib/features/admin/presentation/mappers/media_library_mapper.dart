import 'package:rafiq_app/core/models/media/media.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/features/admin/presentation/utils/admin_date_helper.dart';
import 'package:rafiq_app/features/admin/data/models/library/media_library_models.dart';

class MediaLibraryMapper {
  static MediaLibraryViewModel buildViewModel(Media item) {
    final title = item.description?.trim().isNotEmpty == true
        ? item.description!
        : 'وسيط #${item.id}';

    return MediaLibraryViewModel(
      title: title,
      categoryLabel: item.category.displayName,
      uploadDate: AdminDateHelper.formatDate(item.uploadedAt),
      isVideo: item.url.toLowerCase().contains('.mp4') ||
          item.category == MediaCategory.exerciseDemo ||
          item.category == MediaCategory.sessionVideo,
    );
  }
}
