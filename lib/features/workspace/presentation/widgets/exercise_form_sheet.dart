import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

class ExerciseFormResult {
  const ExerciseFormResult({
    required this.name,
    required this.exerciseType,
    required this.description,
    required this.mediaId,
    required this.isActive,
  });

  final String name;
  final String exerciseType;
  final String description;
  final String mediaId;
  final bool isActive;
}

Future<ExerciseFormResult?> showExerciseFormSheet({
  required BuildContext context,
  Exercise? existing,
  required Future<String?> Function() onUploadDemoVideo,
  required bool Function() isMounted,
}) {
  final nameController = TextEditingController(text: existing?.name ?? '');
  final typeController =
      TextEditingController(text: existing?.exerciseType ?? '');
  final descriptionController =
      TextEditingController(text: existing?.description ?? '');
  final mediaIdController =
      TextEditingController(text: existing?.mediaId ?? '');
  var isActive = existing?.isActive ?? true;

  return showModalBottomSheet<ExerciseFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final formKey = GlobalKey<FormState>();

      return Padding(
        padding: EdgeInsets.only(
          right: AppSpacing.md,
          left: AppSpacing.md,
          top: AppSpacing.md,
          bottom:
              MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.md,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setLocalState) {
              return Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      existing == null ? 'إنشاء تمرين' : 'تعديل تمرين',
                      style: TextStyle(
                        color: context.adaptiveTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: nameController,
                      decoration:
                          const InputDecoration(labelText: 'اسم التمرين'),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'اسم التمرين مطلوب';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: typeController,
                      decoration:
                          const InputDecoration(labelText: 'نوع التمرين'),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'نوع التمرين مطلوب';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: descriptionController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'الوصف'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      controller: mediaIdController,
                      decoration:
                          const InputDecoration(labelText: 'Media ID'),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'Media ID مطلوب';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () async {
                            final mediaId = await onUploadDemoVideo();
                            if (mediaId == null || !isMounted()) {
                              return;
                            }
                            setLocalState(() {
                              mediaIdController.text = mediaId;
                            });
                          },
                          icon: const Icon(Icons.upload_rounded),
                          label: const Text('رفع فيديو تجريبي'),
                        ),
                        const Spacer(),
                        if (existing != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('نشط'),
                              Switch(
                                value: isActive,
                                onChanged: (value) {
                                  setLocalState(() {
                                    isActive = value;
                                  });
                                },
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState?.validate() != true) {
                            return;
                          }
                          Navigator.of(context).pop(
                            ExerciseFormResult(
                              name: nameController.text.trim(),
                              exerciseType: typeController.text.trim(),
                              description: descriptionController.text.trim(),
                              mediaId: mediaIdController.text.trim(),
                              isActive: isActive,
                            ),
                          );
                        },
                        child: Text(existing == null
                            ? 'إنشاء التمرين'
                            : 'حفظ التعديل'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );
}
