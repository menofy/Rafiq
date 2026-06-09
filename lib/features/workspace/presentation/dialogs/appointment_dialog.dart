import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';
import 'package:rafiq_app/features/workspace/presentation/dialogs/shared/workspace_dialog_shared.dart';

enum SessionType { clinic, online }

class WorkspaceAppointmentDraft {
  const WorkspaceAppointmentDraft({
    required this.scheduledAt,
    required this.durationMinutes,
    required this.notes,
    required this.sessionType,
    this.childId,
    this.recipientId,
  });

  final DateTime scheduledAt;
  final int durationMinutes;
  final String? notes;
  final String sessionType;
  final String? childId;

  /// معرّف الطفل المُستقبِل للجلسة
  final String? recipientId;

  /// معرّف المستخدم المُستقبِل
}

Future<WorkspaceAppointmentDraft?> showWorkspaceAppointmentDraft(
  BuildContext context, {
  String? childId,
  String? recipientId,
}) async {
  final now = DateTime.now();
  final dateController = TextEditingController(
    text: formatWorkspaceDateOnly(now.add(const Duration(days: 1))),
  );
  final timeController = TextEditingController(text: '10:00');
  final durationController = TextEditingController(text: '45');
  final notesController = TextEditingController();
  SessionType selectedType = SessionType.clinic;

  final result = await showModalBottomSheet<WorkspaceAppointmentDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              right: AppSpacing.md,
              left: AppSpacing.md,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ✨ رأس الحوار مع تأثير بصري
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                        horizontal: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColor.primaryColor.withValues(alpha: 0.1),
                            AppColor.primaryColor.withValues(alpha: 0.15),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.calendar_month,
                              color: AppColor.primaryColor, size: 28),
                          SizedBox(width: 12),
                          Text(
                            'موعد جديد',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColor.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    /// 🔥 نوع الجلسة - بطاقات بتأثيرات
                    const Text(
                      'اختر نوع الجلسة',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setModalState(
                                    () => selectedType = SessionType.clinic);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  gradient: selectedType == SessionType.clinic
                                      ? LinearGradient(
                                          colors: [
                                            AppColor.primaryColor,
                                            AppColor.primaryDark,
                                          ],
                                        )
                                      : LinearGradient(
                                          colors: [
                                            Colors.grey.shade50,
                                            Colors.grey.shade100,
                                          ],
                                        ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selectedType == SessionType.clinic
                                        ? AppColor.primaryColor
                                        : Colors.grey.shade300,
                                    width: selectedType == SessionType.clinic
                                        ? 2.5
                                        : 1.5,
                                  ),
                                  boxShadow: selectedType == SessionType.clinic
                                      ? [
                                          BoxShadow(
                                            color: AppColor.primaryColor
                                                .withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: selectedType == SessionType.clinic
                                          ? 1.1
                                          : 1.0,
                                      duration:
                                          const Duration(milliseconds: 300),
                                      child: Icon(
                                        Icons.local_hospital_rounded,
                                        color:
                                            selectedType == SessionType.clinic
                                                ? Colors.white
                                                : AppColor.primaryColor,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'في العيادة',
                                      style: TextStyle(
                                        color:
                                            selectedType == SessionType.clinic
                                                ? Colors.white
                                                : Colors.black87,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setModalState(
                                    () => selectedType = SessionType.online);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  gradient: selectedType == SessionType.online
                                      ? LinearGradient(
                                          colors: [
                                            AppColor.primaryColor
                                                .withValues(alpha: 0.8),
                                            AppColor.primaryDark
                                                .withValues(alpha: 0.9),
                                          ],
                                        )
                                      : LinearGradient(
                                          colors: [
                                            Colors.grey.shade50,
                                            Colors.grey.shade100,
                                          ],
                                        ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selectedType == SessionType.online
                                        ? AppColor.primaryColor
                                        : Colors.grey.shade300,
                                    width: selectedType == SessionType.online
                                        ? 2.5
                                        : 1.5,
                                  ),
                                  boxShadow: selectedType == SessionType.online
                                      ? [
                                          BoxShadow(
                                            color: AppColor.primaryColor
                                                .withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: selectedType == SessionType.online
                                          ? 1.1
                                          : 1.0,
                                      duration:
                                          const Duration(milliseconds: 300),
                                      child: Icon(
                                        Icons.videocam_rounded,
                                        color:
                                            selectedType == SessionType.online
                                                ? Colors.white
                                                : AppColor.primaryColor,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'أونلاين',
                                      style: TextStyle(
                                        color:
                                            selectedType == SessionType.online
                                                ? Colors.white
                                                : Colors.black87,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    /// 📋 حقول الإدخال مع تأثيرات محسّنة
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// 📅 التاريخ
                          buildStyledTextField(
                            controller: dateController,
                            label: 'التاريخ',
                            icon: Icons.calendar_today_rounded,
                            hint: 'اختر التاريخ',
                          ),

                          const SizedBox(height: 16),

                          /// ⏰ الوقت
                          buildStyledTextField(
                            controller: timeController,
                            label: 'الوقت',
                            icon: Icons.access_time_rounded,
                            hint: '10:00 ص',
                          ),

                          const SizedBox(height: 16),

                          /// ⏳ المدة
                          buildStyledTextField(
                            controller: durationController,
                            label: 'مدة الجلسة (دقيقة)',
                            icon: Icons.timer_rounded,
                            hint: '45',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// 📝 ملاحظات
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: TextFormField(
                        controller: notesController,
                        minLines: 3,
                        maxLines: 5,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          labelText: 'ملاحظات إضافية (اختياري)',
                          hintText: 'أضف أي ملاحظات مهمة عن الموعد...',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(16),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(
                              top: 16,
                              right: 12,
                              left: 0,
                            ),
                            child: Icon(
                              Icons.note_rounded,
                              color: AppColor.primaryColor,
                            ),
                          ),
                          labelStyle: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    /// 🚀 زر الحفظ مع تأثيرات رائعة
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColor.primaryColor,
                              AppColor.primaryDark,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColor.primaryColor.withValues(alpha: 0.4),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              final scheduledAt = parseWorkspaceDateAndTime(
                                dateController.text.trim(),
                                timeController.text.trim(),
                              );

                              final minutes = int.tryParse(
                                      durationController.text.trim()) ??
                                  45;

                              if (scheduledAt == null) return;

                              Navigator.of(context).pop(
                                WorkspaceAppointmentDraft(
                                  scheduledAt: scheduledAt,
                                  durationMinutes: minutes,
                                  notes: notesController.text.trim().isEmpty
                                      ? null
                                      : notesController.text.trim(),
                                  sessionType:
                                      selectedType == SessionType.clinic
                                          ? 'clinic'
                                          : 'online',
                                  childId: childId,
                                  recipientId: recipientId,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'حفظ الموعد',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  return result;
}

