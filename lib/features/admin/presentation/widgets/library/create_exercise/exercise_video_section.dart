import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ExerciseVideoSection extends StatelessWidget {
  const ExerciseVideoSection({
    super.key,
    required this.selectedVideo,
    required this.onPickVideo,
  });

  final PlatformFile? selectedVideo;
  final VoidCallback onPickVideo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: onPickVideo,
          icon: const Icon(Icons.video_library_rounded),
          label: Text(
            selectedVideo?.name ?? 'اختيار فيديو التوضيحي (MP4)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
