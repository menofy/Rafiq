import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/session_result.dart';

class Session {
  final String id;
  final String childId;
  final String parentProfileId;
  final String exerciseId;
  final String? treatmentPlanExerciseId;
  final String? mediaId;
  final SessionStatus status;
  final DateTime createdAtUtc;
  final DateTime? submittedAtUtc;
  final SessionResult? result;

  Session({
    required this.id,
    required this.childId,
    required this.parentProfileId,
    required this.exerciseId,
    required this.treatmentPlanExerciseId,
    required this.mediaId,
    required this.status,
    required this.createdAtUtc,
    required this.submittedAtUtc,
    required this.result,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id']?.toString() ?? '',
      childId: json['childId']?.toString() ?? '',
      parentProfileId: json['parentProfileId']?.toString() ?? '',
      exerciseId: json['exerciseId']?.toString() ?? '',
      treatmentPlanExerciseId: json['treatmentPlanExerciseId']?.toString(),
      mediaId: json['mediaId']?.toString(),
      status: SessionStatus.fromValue(json['status'] as int? ?? 1) ??
          SessionStatus.created,
      createdAtUtc: DateTime.parse(
        json['createdAtUtc']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      submittedAtUtc: json['submittedAtUtc'] != null
          ? DateTime.parse(json['submittedAtUtc'].toString())
          : null,
      result: json['result'] is Map<String, dynamic>
          ? SessionResult.fromJson(json['result'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'parentProfileId': parentProfileId,
      'exerciseId': exerciseId,
      'treatmentPlanExerciseId': treatmentPlanExerciseId,
      'mediaId': mediaId,
      'status': status.value,
      'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
      'submittedAtUtc': submittedAtUtc?.toUtc().toIso8601String(),
      'result': result?.toJson(),
    };
  }
}
