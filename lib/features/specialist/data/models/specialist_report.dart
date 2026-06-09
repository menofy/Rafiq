class SpecialistReport {
  const SpecialistReport({
    required this.id,
    required this.patientId,
    required this.title,
    required this.patientName,
    required this.status,
    required this.type,
    required this.date,
    required this.summary,
    required this.diagnosis,
  });

  final String id;
  final String patientId;
  final String title;
  final String patientName;
  final String status;
  final String type;
  final String date;
  final String summary;
  final String diagnosis;
}
