import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class ExerciseVideoDialog extends StatefulWidget {
  const ExerciseVideoDialog({
    super.key,
    required this.videoUrl,
    required this.title,
  });

  final String videoUrl;
  final String title;

  @override
  State<ExerciseVideoDialog> createState() => _ExerciseVideoDialogState();
}

class _ExerciseVideoDialogState extends State<ExerciseVideoDialog> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _ready = false;

  @override
  void initState() {
    super.initState();

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrl),
    )..initialize().then((_) {
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: true,
        );
        if (mounted) setState(() => _ready = true);
      });
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      child: SizedBox(
        height: 320,
        child: _ready
            ? Chewie(controller: _chewieController!)
            : const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
      ),
    );
  }
}
