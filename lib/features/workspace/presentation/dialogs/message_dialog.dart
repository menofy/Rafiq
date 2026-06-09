import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';

class WorkspaceMessageDraft {
  const WorkspaceMessageDraft({
    required this.receiverUserId,
    required this.content,
  });

  final String receiverUserId;
  final String content;
}

Future<WorkspaceMessageDraft?> showWorkspaceMessageDraft(
  BuildContext context, {
  required String defaultReceiverUserId,
}) async {
  final receiverController = TextEditingController(text: defaultReceiverUserId);
  final contentController = TextEditingController();

  final result = await showModalBottomSheet<WorkspaceMessageDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                  controller: receiverController,
                  decoration:
                      const InputDecoration(labelText: 'Receiver User ID')),
              TextFormField(
                  controller: contentController,
                  decoration:
                      const InputDecoration(labelText: 'محتوى الرسالة')),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    WorkspaceMessageDraft(
                      receiverUserId: receiverController.text.trim(),
                      content: contentController.text.trim(),
                    ),
                  );
                },
                child: const Text('إرسال'),
              )
            ],
          ),
        ),
      );
    },
  );

  return result;
}

