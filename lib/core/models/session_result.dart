class SessionResult {
  final String id;
  final String sessionId;
  final double accuracyScore;
  final int repetitionCount;
  final int mistakeCount;
  final String feedback;
  final String jointAnglesJson;

  SessionResult({
    required this.id,
    required this.sessionId,
    required this.accuracyScore,
    required this.repetitionCount,
    required this.mistakeCount,
    required this.feedback,
    required this.jointAnglesJson,
  });

  factory SessionResult.fromJson(Map<String, dynamic> json) {
    return SessionResult(
      id: json['id']?.toString() ?? '',
      sessionId: json['sessionId']?.toString() ?? '',
      accuracyScore: (json['accuracyScore'] as num?)?.toDouble() ?? 0,
      repetitionCount: json['repetitionCount'] as int? ?? 0,
      mistakeCount: json['mistakeCount'] as int? ?? 0,
      feedback: json['feedback']?.toString() ?? '',
      jointAnglesJson: json['jointAnglesJson']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionId': sessionId,
      'accuracyScore': accuracyScore,
      'repetitionCount': repetitionCount,
      'mistakeCount': mistakeCount,
      'feedback': feedback,
      'jointAnglesJson': jointAnglesJson,
    };
  }
}
