import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class FileDownloadService {
  final Dio _dio = Dio();

  /// Downloads a file from [url] and saves it permanently to the user's device.
  /// Reports progress via [onProgress] (0.0 to 1.0).
  /// Returns the absolute saved file path.
  Future<String> downloadFile({
    required String url,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    // 1. Handle permissions for Android
    if (Platform.isAndroid) {
      final status = await Permission.storage.status;
      if (!status.isGranted) {
        final result = await Permission.storage.request();
        if (!result.isGranted) {
          throw Exception('تم رفض صلاحية التخزين. يرجى تفعيلها لحفظ التقارير.');
        }
      }
    }

    // 2. Get permanent saving directory
    Directory? saveDir;
    if (Platform.isAndroid) {
      final downloadsPath = Directory('/storage/emulated/0/Download');
      if (await downloadsPath.exists()) {
        saveDir = downloadsPath;
      } else {
        saveDir = await getExternalStorageDirectory();
      }
    } else if (Platform.isIOS) {
      saveDir = await getApplicationDocumentsDirectory();
    } else {
      saveDir = await getDownloadsDirectory();
    }

    saveDir ??= await getApplicationDocumentsDirectory();

    final filePath = '${saveDir.path}/$fileName';

    // 3. Download using Dio with progress reporting
    await _dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total != -1 && onProgress != null) {
          final progress = received / total;
          onProgress(progress);
        }
      },
    );

    return filePath;
  }
}
