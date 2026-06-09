import 'package:rafiq_app/features/specialist/data/models/models.dart';

enum SpecialistReportFilter { all, progress, medical }

extension SpecialistReportFilterX on SpecialistReportFilter {
  bool matches(UnifiedReport report) {
    return switch (this) {
      SpecialistReportFilter.all => true,
      SpecialistReportFilter.progress => report.isProgress,
      SpecialistReportFilter.medical => report.isMedical,
    };
  }
}

class SpecialistReportStats {
  const SpecialistReportStats({
    required this.totalCount,
    required this.progressCount,
    required this.medicalCount,
  });

  final int totalCount;
  final int progressCount;
  final int medicalCount;

  factory SpecialistReportStats.fromReports(List<UnifiedReport> reports) {
    final progressCount = reports.where((report) => report.isProgress).length;

    return SpecialistReportStats(
      totalCount: reports.length,
      progressCount: progressCount,
      medicalCount: reports.length - progressCount,
    );
  }

  List<UnifiedReport> applyFilter(
    List<UnifiedReport> reports,
    SpecialistReportFilter filter,
  ) {
    if (filter == SpecialistReportFilter.all) {
      return reports;
    }

    return reports.where(filter.matches).toList(growable: false);
  }
}
