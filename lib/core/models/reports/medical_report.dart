class MedicalReport {
  final String id;
  final String childId;
  final String? mediaId;
  final String uploadedByUserId;
  final String? notes;
  final DateTime createdAtUtc;

  MedicalReport({
    required this.id,
    required this.childId,
    required this.mediaId,
    required this.uploadedByUserId,
    required this.notes,
    required this.createdAtUtc,
  });

  factory MedicalReport.fromJson(Map<String, dynamic> json) {
    return MedicalReport(
      id: json['id']?.toString() ?? '',
      childId: json['childId']?.toString() ?? '',
      mediaId: json['mediaId']?.toString(),
      uploadedByUserId: json['uploadedByUserId']?.toString() ?? '',
      notes: json['notes']?.toString(),
      createdAtUtc: DateTime.parse(
        json['createdAtUtc']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'mediaId': mediaId,
      'uploadedByUserId': uploadedByUserId,
      'notes': notes,
      'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
    };
  }
}
