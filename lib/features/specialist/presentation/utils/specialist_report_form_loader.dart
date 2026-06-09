import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/features/specialist/data/services/services.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';


class SpecialistReportFormException implements Exception {
  const SpecialistReportFormException(this.message);

  final String message;
}

class SpecialistReportFormLoader {
  const SpecialistReportFormLoader({
    required ProgressReportsService progressReportsService,
  }) : _progressReportsService = progressReportsService;

  factory SpecialistReportFormLoader.fromServiceLocator() {
    return SpecialistReportFormLoader(
      progressReportsService: sl<ProgressReportsService>(),
    );
  }

  final ProgressReportsService _progressReportsService;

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

  Future<void> generateProgressReport({
    required String childId,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      throw const SpecialistReportFormException('الخادم غير متصل حاليًا');
    }

    await _progressReportsService.generateProgressReport(
      childId: childId,
      fromDate: fromDate,
      toDate: toDate,
    );
  }
}
