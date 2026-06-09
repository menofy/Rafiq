class ProgressReport {
  final String id;
  final String childId;
  final String specialistProfileId;
  final String fromDate; // DateOnly
  final String toDate; // DateOnly
  final double improvementPercentage;
  final String accuracyTrendsJson;
  final int sessionFrequency;
  final String summary;
  final DateTime createdAtUtc;

  ProgressReport({
    required this.id,
    required this.childId,
    required this.specialistProfileId,
    required this.fromDate,
    required this.toDate,
    required this.improvementPercentage,
    required this.accuracyTrendsJson,
    required this.sessionFrequency,
    required this.summary,
    required this.createdAtUtc,
  });

  factory ProgressReport.fromJson(Map<String, dynamic> json) {
    return ProgressReport(
      id: json['id']?.toString() ?? '',
      childId: json['childId']?.toString() ?? '',
      specialistProfileId: json['specialistProfileId']?.toString() ?? '',
      fromDate: json['fromDate']?.toString() ?? '',
      toDate: json['toDate']?.toString() ?? '',
      improvementPercentage:
          (json['improvementPercentage'] as num?)?.toDouble() ?? 0,
      accuracyTrendsJson: json['accuracyTrendsJson']?.toString() ?? '',
      sessionFrequency: json['sessionFrequency'] as int? ?? 0,
      summary: json['summary']?.toString() ?? '',
      createdAtUtc: DateTime.parse(
        json['createdAtUtc']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}
