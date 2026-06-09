import 'dart:io';

import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';

import 'package:rafiq_app/features/workspace/helpers/workspace_upload_workflows.dart';

class SpecialistMedicalReportFormException implements Exception {
  const SpecialistMedicalReportFormException(this.message);

  final String message;
}

class SpecialistMedicalReportFormLoader {
  const SpecialistMedicalReportFormLoader();

  Future<List<ChildOption>> loadChildOptions() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return const [];
    }

    try {
      final children =
          await SpecialistScopeResolver.loadAssignedChildren(pageSize: 30);

      return children
          .map((child) => ChildOption(id: child.id, name: child.fullName))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> uploadMedicalReport({
    required String childId,
    required File file,
    required String notes,
  }) async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      throw const SpecialistMedicalReportFormException(
        'الخادم غير متصل حاليًا',
      );
    }

    await WorkspaceUploadWorkflows.uploadMedicalReport(
      childId: childId,
      file: file,
      notes: notes,
    );
  }
}
