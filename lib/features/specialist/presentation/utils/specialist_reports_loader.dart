import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/specialist/data/services/services.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';

class SpecialistReportsLoader {
  const SpecialistReportsLoader({
    required ProgressReportsService progressReportsService,
    required MedicalReportsService medicalReportsService,
  })  : _progressReportsService = progressReportsService,
        _medicalReportsService = medicalReportsService;

  factory SpecialistReportsLoader.fromServiceLocator() {
    return SpecialistReportsLoader(
      progressReportsService: sl<ProgressReportsService>(),
      medicalReportsService: sl<MedicalReportsService>(),
    );
  }

  final ProgressReportsService _progressReportsService;
  final MedicalReportsService _medicalReportsService;

  Future<List<UnifiedReport>> loadReports() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return const [];
    }

    try {
      final children =
          await SpecialistScopeResolver.loadAssignedChildren(pageSize: 20);
      final results = await Future.wait<List<UnifiedReport>>(
        children.map(_loadReportsForChild),
        eagerError: false,
      );
      final reports = results.expand((item) => item).toList(growable: false);

      reports.sort((a, b) => b.date.compareTo(a.date));
      return reports;
    } on ApiError {
      return const [];
    } catch (_) {
      return const [];
    }
  }

  Future<List<UnifiedReport>> _loadReportsForChild(Child child) async {
    final results = await Future.wait<List<UnifiedReport>>([
      _loadProgressReports(child),
      _loadMedicalReports(child),
    ]);

    return results.expand((item) => item).toList(growable: false);
  }

  Future<List<UnifiedReport>> _loadProgressReports(Child child) async {
    try {
      final progress = await _progressReportsService.getProgressReportsByChild(
        childId: child.id,
        pageSize: 10,
      );

      return progress.items
          .map(
            (item) => UnifiedReport.progress(
              report: item,
              childName: child.fullName,
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<List<UnifiedReport>> _loadMedicalReports(Child child) async {
    try {
      final medical = await _medicalReportsService.getMedicalReportsByChild(
        childId: child.id,
        pageSize: 10,
      );

      return medical.items
          .map(
            (item) => UnifiedReport.medical(
              report: item,
              childName: child.fullName,
            ),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }
}
