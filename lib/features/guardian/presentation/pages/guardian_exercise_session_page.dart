import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/utils/helpers/media_picker_helper.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:video_player/video_player.dart';

// New Architecture Refactored Components
import 'package:rafiq_app/features/guardian/presentation/controllers/exercise_analysis_controller.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/exercise_analysis_overlay.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/exercise_video_player.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/captured_video_card.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/exercise_instructions_card.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/exercise/guardian_snackbar.dart';

class GuardianExerciseSessionPage extends StatefulWidget {
  const GuardianExerciseSessionPage({
    super.key,
    required this.exercise,
  });

  final GuardianAssignedExercise exercise;

  @override
  State<GuardianExerciseSessionPage> createState() =>
      _GuardianExerciseSessionPageState();
}

class _GuardianExerciseSessionPageState
    extends State<GuardianExerciseSessionPage> {
  final ImagePicker _picker = ImagePicker();
  late final ExerciseAnalysisController _analysisController;

  XFile? _capturedVideo;
  bool _isOpeningCamera = false;
  VideoPlayerController? _videoController;
  bool _videoReady = false;

  String get _capturedFileName {
    final path = _capturedVideo?.path ?? '';
    if (path.isEmpty) return '';
    final segments = path.split(RegExp(r'[\\/]'));
    return segments.isNotEmpty ? segments.last : path;
  }

  @override
  void initState() {
    super.initState();

    _analysisController = ExerciseAnalysisController(
      exercise: widget.exercise,
      onStateChanged: () {
        if (mounted) {
          setState(() {});
        }
      },
    );

    final mediaUrl = widget.exercise.mediaUrl?.trim() ?? '';
    if (mediaUrl.isNotEmpty) {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(mediaUrl))
        ..initialize().then((_) {
          if (!mounted) return;
          setState(() {
            _videoReady = true;
          });
        });
    }
  }

  @override
  void dispose() {
    _analysisController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _openCamera() async {
    if (_isOpeningCamera) return;

    setState(() {
      _isOpeningCamera = true;
    });

    try {
      final video = await _picker.pickVideo(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxDuration: const Duration(minutes: 5),
      );

      if (!mounted) return;

      setState(() {
        _capturedVideo = video;
      });

      if (video != null) {
        GuardianSnackBar.show(context, 'تم تسجيل فيديو التمرين بنجاح.');
      }
    } catch (_) {
      if (!mounted) return;
      GuardianSnackBar.show(
        context,
        'تعذر فتح الكاميرا. تأكد من صلاحيات الكاميرا أولًا.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningCamera = false;
        });
      }
    }
  }

  Future<void> _pickVideoFromDevice() async {
    if (_isOpeningCamera || _analysisController.isSubmitting) return;

    setState(() {
      _isOpeningCamera = true;
    });

    try {
      final file = await MediaPickerHelper.pickVideoFile();

      if (!mounted) return;

      setState(() {
        _capturedVideo = file == null ? null : XFile(file.path);
      });

      if (file != null) {
        GuardianSnackBar.show(context, 'تم اختيار فيديو الاختبار بنجاح.');
      }
    } catch (_) {
      if (!mounted) return;
      GuardianSnackBar.show(context, 'تعذر اختيار الفيديو من الجهاز.');
    } finally {
      if (mounted) {
        setState(() {
          _isOpeningCamera = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('بدء التمرين'),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                GuardianGradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        exercise.name,
                        style: const TextStyle(
                          color: AppColor.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        exercise.description.trim().isNotEmpty
                            ? exercise.description
                            : 'تمرين علاجي',
                        style:
                            const TextStyle(color: Colors.white70, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          GuardianStatusPill(
                            label: exercise.exerciseType,
                            color: Colors.white.withValues(alpha: 0.2),
                            textColor: AppColor.white,
                          ),
                          const SizedBox(width: 10),
                          GuardianStatusPill(
                            label: 'جلسة فيديو',
                            color: Colors.white.withValues(alpha: 0.2),
                            textColor: AppColor.white,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const ExerciseInstructionsCard(),
                const SizedBox(height: 14),
                if (_videoReady && _videoController != null) ...[
                  ExerciseVideoPlayer(controller: _videoController!),
                  const SizedBox(height: 14),
                ],
                if (_capturedVideo != null) ...[
                  CapturedVideoCard(fileName: _capturedFileName),
                  const SizedBox(height: 14),
                ],
                GuardianPrimaryButton(
                  label: _capturedVideo == null
                      ? 'افتح الكاميرا'
                      : 'إعادة التصوير',
                  icon: Icons.videocam_rounded,
                  onPressed: _isOpeningCamera ? () {} : _openCamera,
                ),
                const SizedBox(height: 10),
                GuardianOutlineButton(
                  label: 'اختيار فيديو من الجهاز (اختبار)',
                  icon: Icons.video_library_rounded,
                  onPressed: _isOpeningCamera || _analysisController.isSubmitting
                      ? () {}
                      : _pickVideoFromDevice,
                ),
                if (_capturedVideo != null) ...[
                  const SizedBox(height: 10),
                  GuardianOutlineButton(
                    label: _analysisController.isAnalyzingSession
                        ? 'جارٍ تحليل الجلسة...'
                        : _analysisController.isSubmitting
                            ? 'جارٍ الإرسال...'
                            : 'إرسال الجلسة',
                    icon: Icons.cloud_upload_rounded,
                    onPressed: _analysisController.isSubmitting
                        ? () {}
                        : () {
                            debugPrint('SUBMIT BUTTON PRESSED');
                            debugPrint(
                                'VIDEO FILE PATH => ${_capturedVideo?.path}');
                            _analysisController.startExerciseAnalysis(
                              context,
                              _capturedVideo!,
                            );
                          },
                  ),
                ],
              ],
            ),
            if (_analysisController.isAnalyzingSession)
              const ExerciseAnalysisOverlay(),
          ],
        ),
      ),
    );
  }
}
