class SpecialistReportViewData {
  const SpecialistReportViewData({
    required this.reportId,
    required this.childId,
    required this.childName,
    required this.date,
    required this.summary,
    required this.score,
    required this.fromDate,
    required this.toDate,
    required this.sessionFrequency,
    required this.accuracyTrendsJson,
  });

  final String reportId;
  final String childId;
  final String childName;
  final DateTime date;
  final String summary;
  final int score;
  final String fromDate;
  final String toDate;
  final int sessionFrequency;
  final String accuracyTrendsJson;
}
