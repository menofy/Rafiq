import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/session_result.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/session.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/sessions_service.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/services/exercise_reminder_manager.dart';
import 'package:rafiq_app/features/guardian/presentation/utils/exercise_session_helper.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/analysis_result_dialog.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/pending_analysis_dialog.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/guardian_snackbar.dart';

class ExerciseAnalysisController {
  ExerciseAnalysisController({
    required this.exercise,
    SessionsService? sessionsService,
    MediaService? mediaService,
    SignalRService? signalRService,
    required this.onStateChanged,
  })  : _sessionsService = sessionsService ?? sl<SessionsService>(),
        _mediaService = mediaService ?? sl<MediaService>(),
        _signalRService = signalRService ?? sl<SignalRService>();

  final GuardianAssignedExercise exercise;
  final SessionsService _sessionsService;
  final MediaService _mediaService;
  final SignalRService _signalRService;
  final VoidCallback onStateChanged;

  bool _isSubmitting = false;
  bool _isAnalyzingSession = false;
  String? _analysisFailureMessage;
  String? _lastFailedSessionId;
  String? _lastUploadedMediaId;

  bool get isSubmitting => _isSubmitting;
  bool get isAnalyzingSession => _isAnalyzingSession;
  String? get analysisFailureMessage => _analysisFailureMessage;
  String? get lastFailedSessionId => _lastFailedSessionId;
  String? get lastUploadedMediaId => _lastUploadedMediaId;

  StreamSubscription<Map<String, dynamic>>? _sessionAnalyzedSubscription;
  Timer? _sessionResultFallbackTimer;
  Completer<SessionResult?>? _sessionResultCompleter;

  bool _disposed = false;

  void dispose() {
    _disposed = true;
    _completePendingSessionResult(null);
    _signalRService.leaveChildGroup(exercise.childId);
  }

  void _updateState({
    bool? isSubmitting,
    bool? isAnalyzingSession,
    String? analysisFailureMessage,
    bool clearFailureMessage = false,
  }) {
    if (_disposed) return;
    if (isSubmitting != null) _isSubmitting = isSubmitting;
    if (isAnalyzingSession != null) _isAnalyzingSession = isAnalyzingSession;
    if (analysisFailureMessage != null) {
      _analysisFailureMessage = analysisFailureMessage;
    } else if (clearFailureMessage) {
      _analysisFailureMessage = null;
    }
    onStateChanged();
  }

  Future<void> startExerciseAnalysis(
    BuildContext context,
    XFile capturedVideo,
  ) async {
    try {
      debugPrint('=== ENTERED _startExerciseAnalysis ===');

      if (_isSubmitting) return;

      debugPrint('STARTING EXERCISE ANALYSIS NOW');

      _updateState(
        isSubmitting: true,
        clearFailureMessage: true,
      );
      debugPrint('_isSubmitting SET SUCCESS => $_isSubmitting');

      final childId = exercise.childId.trim();
      debugPrint('DIRECT CHILD_ID => $childId');
      final selectedExercise = exercise;
      debugPrint(
          'SELECTED ASSIGNED EXERCISE SUCCESS => ${selectedExercise.name}');
      final exerciseId = selectedExercise.exerciseId;
      debugPrint('SELECTED EXERCISE SUCCESS => $exerciseId');
      debugPrint('EXERCISE_ID => $exerciseId');
      final treatmentPlanExerciseId =
          selectedExercise.treatmentPlanExerciseId.trim();
      debugPrint('TREATMENT PLAN EXERCISE SUCCESS => $treatmentPlanExerciseId');
      debugPrint('TREATMENT_PLAN_EXERCISE_ID => $treatmentPlanExerciseId');

      if (childId.trim().isEmpty ||
          exerciseId.trim().isEmpty ||
          treatmentPlanExerciseId.isEmpty) {
        throw Exception('بيانات التمرين المعيّن غير مكتملة لبدء التحليل.');
      }
      debugPrint(
          '✅ CLIENT_VALIDATION_PASSED: All required data is present and valid');

      debugPrint('STARTING CLOUDINARY VIDEO UPLOAD');
      final videoFile = File(capturedVideo.path);
      final videoSize = videoFile.lengthSync();
      final videoSizeMB = (videoSize / (1024 * 1024)).toStringAsFixed(2);
      debugPrint('VIDEO_FILE_PATH => ${videoFile.path}');
      debugPrint('VIDEO_FILE_SIZE => ${videoSizeMB}MB');

      final media = await _mediaService.uploadVideo(
        file: videoFile,
        description: 'guardian exercise ai session',
        category: MediaCategory.sessionVideo,
        childId: childId,
      );
      debugPrint('VIDEO UPLOAD AWAIT SUCCESS');
      final uploadedMediaId = media.id.toString().trim();
      _lastUploadedMediaId = uploadedMediaId;
      if (!_disposed) {
        onStateChanged();
      }
      debugPrint('UPLOADED MEDIA OBJECT SUCCESS => ${media.id}');
      debugPrint('VIDEO_UPLOAD_SUCCESS MEDIA_ID => $uploadedMediaId');
      debugPrint('UPLOADED_VIDEO_URL => ${media.url}');

      debugPrint('CALLING createExerciseSession API');
      final createdSession = await _sessionsService.startSession(
        childId: childId,
        exerciseId: exerciseId,
        treatmentPlanExerciseId: treatmentPlanExerciseId,
      );
      debugPrint('CREATE EXERCISE SESSION API SUCCESS');
      debugPrint('CREATE SESSION RESPONSE ID => ${createdSession.id}');
      final sessionId = createdSession.id.toString().trim();
      final sessionResultCompleter = await _prepareSessionResultWait(
        sessionId: sessionId,
        childId: childId,
      );

      debugPrint('CALLING submitSessionVideo API');

      try {
        final sessionIdForSubmit = sessionId;
        final mediaIdForSubmit = uploadedMediaId.toString().trim();

        debugPrint('SUBMIT_SESSION_ID => $sessionIdForSubmit');
        debugPrint('SUBMIT_MEDIA_ID => $mediaIdForSubmit');

        debugPrint('🔗 MEDIA_URL_VERIFICATION => ${media.url}');
        debugPrint(
            '🔗 URL_STARTS_WITH_HTTPS => ${media.url.startsWith("https://")}');
        debugPrint(
            '🔗 URL_CONTAINS_CLOUDINARY => ${media.url.contains("cloudinary")}');
        debugPrint('🔗 MEDIA_PUBLIC_ID => ${media.publicId}');
        debugPrint('🔗 MEDIA_CATEGORY => ${media.category}');

        debugPrint(
            '🚀 SUBMISSION_STARTED_AT => ${DateTime.now().toIso8601String()}');

        final submittedSession = await _sessionsService.submitSessionVideo(
          sessionId: sessionIdForSubmit,
          mediaId: mediaIdForSubmit,
        );

        debugPrint('SUBMIT SESSION VIDEO API SUCCESS');
        debugPrint(
            'SUBMITTED SESSION STATUS => ${submittedSession.status.value}');
        debugPrint(
            '📸 SUBMISSION_COMPLETED_AT => ${DateTime.now().toIso8601String()}');
        debugPrint('SUBMITTED_SESSION_MEDIA_ID => ${submittedSession.mediaId}');

        debugPrint('🔄 BACKEND_SESSION_ID => ${submittedSession.id}');
        debugPrint(
            '🔄 BACKEND_MEDIA_MATCH => ${submittedSession.mediaId == mediaIdForSubmit}');
        debugPrint(
            '🔄 BACKEND_RECEIVED_MEDIA_ID => ${submittedSession.mediaId}');
        debugPrint('🔄 EXPECTED_MEDIA_ID => $mediaIdForSubmit');
      } catch (e, s) {
        debugPrint('SUBMIT VIDEO ERROR => $e');
        debugPrint('SUBMIT VIDEO STACK => $s');
        rethrow;
      }
      if (_disposed) {
        _completePendingSessionResult(null);
        return;
      }

      _updateState(isAnalyzingSession: true);
      debugPrint('_isAnalyzingSession SET SUCCESS => $_isAnalyzingSession');

      debugPrint('NOW WAITING FOR SESSION RESULT');

      debugPrint('═══════════════════════════════════════════════════════════');
      debugPrint(
          '✅ CLIENT-SIDE SUBMISSION COMPLETE - AWAITING BACKEND ANALYSIS');
      debugPrint('═══════════════════════════════════════════════════════════');

      final result = await sessionResultCompleter.future;
      debugPrint('SESSION RESULT WAIT COMPLETED');

      if (_disposed) return;

      _updateState(isAnalyzingSession: false);
      debugPrint('_isAnalyzingSession RESET SUCCESS => $_isAnalyzingSession');

      if (result != null) {
        try {
          final reminderManager = sl<ExerciseReminderManager>();
          await reminderManager.cancelRemindersForExercise(
            childId: exercise.childId,
            exerciseId: exercise.exerciseId,
          );
          debugPrint(
              'REMINDERS_CANCELLED for child=${exercise.childId} exercise=${exercise.exerciseId}');
        } catch (e) {
          debugPrint('REMINDER_CANCEL_ERROR => $e');
        }

        if (context.mounted) {
          await AnalysisResultDialog.show(context, result);
        }
        debugPrint('RESULT DIALOG SHOWN SUCCESS');
      } else {
        if (context.mounted) {
          await PendingAnalysisDialog.show(
            context: context,
            failureMessage: _analysisFailureMessage,
            onRetry: () => retrySessionAnalysis(context),
          );
        }
        debugPrint(_analysisFailureMessage == null
            ? 'PENDING DIALOG SHOWN SUCCESS'
            : 'FAILURE DIALOG SHOWN SUCCESS');
      }
    } catch (e, s) {
      _completePendingSessionResult(null);
      debugPrint('ANALYSIS FLOW ERROR => $e');
      debugPrint('ANALYSIS STACK => $s');
      if (_disposed) return;

      if (context.mounted) {
        GuardianSnackBar.show(
          context,
          e is ApiError ? e.toString() : 'فشل إرسال فيديو التمرين: $e',
        );
      }
    } finally {
      if (!_disposed) {
        _isSubmitting = false;
        _isAnalyzingSession = false;
        onStateChanged();
        debugPrint(
            'FINAL STATE RESET SUCCESS => isSubmitting: $_isSubmitting, isAnalyzingSession: $_isAnalyzingSession');
      }
    }
  }

  Future<Completer<SessionResult?>> _prepareSessionResultWait({
    required String sessionId,
    required String childId,
  }) async {
    _completePendingSessionResult(null);

    final completer = Completer<SessionResult?>();
    _sessionResultCompleter = completer;

    final immediateResult = await _readSessionResultWithRetries(
      sessionId,
      maxAttempts: 1,
    );
    if (immediateResult != null || _analysisFailureMessage != null) {
      _completePendingSessionResult(immediateResult);
      return completer;
    }

    try {
      await _signalRService.connect();
      await _signalRService.joinChildGroup(childId);

      _sessionAnalyzedSubscription =
          _signalRService.sessionAnalyzedStream.listen((event) async {
        if (!_matchesSessionAnalyzedEvent(
          event,
          sessionId: sessionId,
          childId: childId,
        )) {
          return;
        }

        debugPrint('SIGNALR_SESSION_MATCH => $sessionId');

        final realtimeResult = await _readSessionResultWithRetries(
          sessionId,
          maxAttempts: 3,
          retryDelay: const Duration(seconds: 1),
        );

        if (realtimeResult != null || _analysisFailureMessage != null) {
          _completePendingSessionResult(realtimeResult);
        }
      });
    } catch (e) {
      debugPrint('SIGNALR_WAIT_SETUP_ERROR => $e');
    }

    _sessionResultFallbackTimer = Timer(const Duration(seconds: 36), () async {
      if (_sessionResultCompleter != completer || completer.isCompleted) {
        return;
      }

      debugPrint('SIGNALR_TIMEOUT => fallback polling for $sessionId');
      final fallbackResult = await _pollForSessionResult(
        sessionId,
        maxRetries: 4,
        retryDelay: const Duration(seconds: 4),
      );
      _completePendingSessionResult(fallbackResult);
    });

    return completer;
  }

  bool _matchesSessionAnalyzedEvent(
    Map<String, dynamic> event, {
    required String sessionId,
    required String childId,
  }) {
    final eventSessionId = event['sessionId']?.toString().trim() ?? '';
    final eventChildId = event['childId']?.toString().trim() ?? '';

    if (eventSessionId != sessionId) {
      return false;
    }

    if (eventChildId.isNotEmpty && eventChildId != childId) {
      return false;
    }

    return true;
  }

  Future<SessionResult?> _readSessionResultWithRetries(
    String sessionId, {
    int maxAttempts = 3,
    Duration retryDelay = const Duration(seconds: 1),
  }) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final result = await _readSessionResultOnce(sessionId);
      if (result != null || _analysisFailureMessage != null) {
        return result;
      }

      if (attempt < maxAttempts - 1) {
        await Future.delayed(retryDelay);
      }
    }

    return null;
  }

  Future<SessionResult?> _readSessionResultOnce(String sessionId) async {
    try {
      final analyzedSession = await _sessionsService.getSessionById(
        sessionId: sessionId,
      );

      final statusEnum = analyzedSession.status;
      final statusName = ExerciseSessionHelper.getStatusName(statusEnum);

      debugPrint('================ SESSION CHECK ================');
      debugPrint('SESSION_ID_NOW => ${analyzedSession.id}');
      debugPrint(
          'SESSION_STATUS_NOW => ${analyzedSession.status.value} ($statusName)');
      debugPrint('SESSION_RESULT_OBJECT => ${analyzedSession.result}');
      debugPrint('SESSION_FEEDBACK_NOW => ${analyzedSession.result?.feedback}');
      debugPrint(
          'SESSION_ACCURACY_NOW => ${analyzedSession.result?.accuracyScore}');
      debugPrint('SESSION_MEDIA_ID => ${analyzedSession.mediaId}');
      debugPrint('SESSION_CREATED_AT => ${analyzedSession.createdAtUtc}');
      debugPrint('SESSION_SUBMITTED_AT => ${analyzedSession.submittedAtUtc}');
      debugPrint('===============================================');

      if (analyzedSession.status == SessionStatus.failed) {
        _analysisFailureMessage =
            'فشلت معالجة الفيديو. هذا قد يكون بسبب جودة الفيديو أو الإضاءة. حاول إعادة التقاط الفيديو بوضوح أكبر.';
        _lastFailedSessionId = sessionId;
        if (!_disposed) {
          onStateChanged();
        }
        debugPrint('❌ ANALYSIS_FAILED for session $sessionId');
        return null;
      }

      return analyzedSession.result;
    } catch (e) {
      debugPrint('SESSION_CHECK_ERROR => $e');
      return null;
    }
  }

  void _completePendingSessionResult(SessionResult? result) {
    _sessionResultFallbackTimer?.cancel();
    _sessionResultFallbackTimer = null;
    _sessionAnalyzedSubscription?.cancel();
    _sessionAnalyzedSubscription = null;

    final completer = _sessionResultCompleter;
    _sessionResultCompleter = null;

    if (completer != null && !completer.isCompleted) {
      completer.complete(result);
    }
  }

  Future<SessionResult?> _pollForSessionResult(
    String sessionId, {
    int maxRetries = 8,
    Duration retryDelay = const Duration(seconds: 4),
  }) async {
    debugPrint('POLLING STARTED FOR SESSION => $sessionId');
    debugPrint('🔄 POLLING_START_TIME => ${DateTime.now().toIso8601String()}');

    final firstResult = await _readSessionResultOnce(sessionId);
    if (firstResult != null || _analysisFailureMessage != null) {
      return firstResult;
    }

    for (var retry = 0; retry < maxRetries; retry++) {
      await Future.delayed(retryDelay);
      if (_disposed) return null;

      debugPrint(
          '🔄 POLLING_RETRY_${retry + 1} at ${DateTime.now().toIso8601String()}');
      final polledResult = await _readSessionResultOnce(sessionId);
      if (polledResult != null || _analysisFailureMessage != null) {
        debugPrint(
            '✅ POLLING_COMPLETED_AT => ${DateTime.now().toIso8601String()}');
        return polledResult;
      }
    }

    debugPrint('⚠️ POLLING_TIMEOUT after $maxRetries retries');
    return null;
  }

  Future<void> retrySessionAnalysis(BuildContext context) async {
    if (_lastFailedSessionId == null || _lastUploadedMediaId == null) {
      if (_disposed) return;
      if (context.mounted) {
        GuardianSnackBar.show(context, 'تعذر استعادة بيانات الجلسة السابقة');
      }
      return;
    }

    try {
      debugPrint('RETRY_ANALYSIS_STARTED for session $_lastFailedSessionId');

      _updateState(
        isAnalyzingSession: true,
        clearFailureMessage: true,
      );

      final result = await _pollForSessionResult(
        _lastFailedSessionId!,
        maxRetries: 6,
        retryDelay: const Duration(seconds: 3),
      );

      if (_disposed) return;

      _updateState(isAnalyzingSession: false);

      if (result != null) {
        if (context.mounted) {
          await AnalysisResultDialog.show(context, result);
        }
        debugPrint('RETRY_RESULT_DIALOG_SHOWN');
      } else {
        if (_analysisFailureMessage == null) {
          _analysisFailureMessage =
              'انتهت المحاولة دون الحصول على نتيجة. يرجى الانتظار قليلاً ثم إعادة المحاولة.';
          if (!_disposed) {
            onStateChanged();
          }
        }
        if (context.mounted) {
          await PendingAnalysisDialog.show(
            context: context,
            failureMessage: _analysisFailureMessage,
            onRetry: () => retrySessionAnalysis(context),
          );
        }
      }
    } catch (e) {
      debugPrint('RETRY_ANALYSIS_ERROR => $e');
      if (_disposed) return;
      if (context.mounted) {
        GuardianSnackBar.show(context, 'خطأ أثناء إعادة المحاولة: $e');
      }
    } finally {
      if (!_disposed) {
        _isAnalyzingSession = false;
        onStateChanged();
      }
    }
  }
}
