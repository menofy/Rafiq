import 'dart:io';

import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/sessions_service.dart';

class WorkspaceUploadWorkflows {
  static Future<void> uploadMedicalReport({
    required String childId,
    required File file,
    required String notes,
  }) async {
    final media = await sl<MediaService>().uploadFile(
      file: file,
      description: 'medical report',
      category: MediaCategory.reportFile,
      childId: childId,
    );

    await sl<MedicalReportsService>().createMedicalReport(
      childId: childId,
      mediaId: media.id,
      notes: notes,
    );
  }

  static Future<void> uploadSessionVideo({
    required String childId,
    required String sessionId,
    required File file,
  }) async {
    final media = await sl<MediaService>().uploadVideo(
      file: file,
      description: 'session video',
      category: MediaCategory.sessionVideo,
      childId: childId,
    );

    await sl<SessionsService>().submitSessionVideo(
      sessionId: sessionId,
      mediaId: media.id,
    );
  }
}
