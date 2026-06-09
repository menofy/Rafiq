import 'dart:convert';

import 'package:rafiq_app/features/specialist/data/models/models.dart';

class SpecialistReportDetailsData {
  const SpecialistReportDetailsData({
    required this.report,
    required this.trend,
    required this.reportDateLabel,
    required this.periodLabel,
    required this.hasRange,
    required this.averageAccuracy,
    required this.highestAccuracy,
    required this.lowestAccuracy,
  });

  final SpecialistReportViewData report;
  final List<double> trend;
  final String reportDateLabel;
  final String periodLabel;
  final bool hasRange;
  final int? averageAccuracy;
  final int? highestAccuracy;
  final int? lowestAccuracy;

  bool get hasTrend => trend.isNotEmpty;

  factory SpecialistReportDetailsData.fromReport(
    SpecialistReportViewData report,
  ) {
    final trend = SpecialistReportDetailsHelpers.parseAccuracyTrend(
      report.accuracyTrendsJson,
    );
    final hasRange =
        report.fromDate.trim().isNotEmpty && report.toDate.trim().isNotEmpty;
    final reportDateLabel =
        SpecialistReportDetailsHelpers.formatReportDate(report.date);

    return SpecialistReportDetailsData(
      report: report,
      trend: trend,
      reportDateLabel: reportDateLabel,
      periodLabel:
          hasRange ? '${report.fromDate} ← ${report.toDate}' : reportDateLabel,
      hasRange: hasRange,
      averageAccuracy: SpecialistReportDetailsHelpers.averageAccuracy(trend),
      highestAccuracy: SpecialistReportDetailsHelpers.highestAccuracy(trend),
      lowestAccuracy: SpecialistReportDetailsHelpers.lowestAccuracy(trend),
    );
  }
}

class SpecialistReportDetailsHelpers {
  const SpecialistReportDetailsHelpers._();

  static List<double> parseAccuracyTrend(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return const [];
      }

      return decoded.map(_toDouble).whereType<double>().toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static String formatReportDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  static int? averageAccuracy(List<double> trend) {
    if (trend.isEmpty) {
      return null;
    }

    final sum = trend.reduce((left, right) => left + right);
    return (sum / trend.length).round();
  }

  static int? highestAccuracy(List<double> trend) {
    if (trend.isEmpty) {
      return null;
    }

    return trend.reduce((left, right) => left > right ? left : right).round();
  }

  static int? lowestAccuracy(List<double> trend) {
    if (trend.isEmpty) {
      return null;
    }

    return trend.reduce((left, right) => left < right ? left : right).round();
  }

  static double? _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }
}
