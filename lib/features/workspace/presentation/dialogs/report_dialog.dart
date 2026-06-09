import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/workspace/presentation/dialogs/shared/workspace_dialog_shared.dart';

class WorkspaceReportDraft {
  const WorkspaceReportDraft({
    required this.notes,
  });

  final String? notes;
}

Future<String?> showWorkspaceReportTypeMenu(BuildContext context) async {
  final selected = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;

      return Padding(
        padding: EdgeInsets.only(
          right: AppSpacing.md,
          left: AppSpacing.md,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151E20) : Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFFDCE8EA),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.12),
                  blurRadius: 34,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const WorkspaceBottomSheetHandle(),
                  const SizedBox(height: AppSpacing.md),
                  const WorkspaceDialogHeroBanner(
                    title: 'إضافة تقرير جديد',
                    subtitle:
                        'اختر المسار الأنسب: تقرير طبي مرفوع أو تقرير تقدم مولّد من البيانات.',
                    icon: Icons.note_alt_rounded,
                    accent: AppColor.primaryColor,
                    gradientColors: [
                      Color(0xFF0E7490),
                      Color(0xFF169B9D),
                      Color(0xFF215A7A),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const WorkspaceDialogSectionHeader(
                    title: 'اختر نوع التقرير',
                    subtitle:
                        'كل مسار يقدم مخرجات مختلفة لكنه يبني نفس السجل العلاجي.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  WorkspaceReportCard(
                    title: 'تقرير تقدم علاجي',
                    subtitle:
                        'توليد ذكي لقراءة التحسن والفترة وعدد الجلسات المسجلة.',
                    icon: Icons.trending_up_rounded,
                    primaryColor: AppColor.primaryColor,
                    onTap: () => Navigator.of(context).pop('progress'),
                  ),
                  const SizedBox(height: 14),
                  WorkspaceReportCard(
                    title: 'رفع تقرير طبي',
                    subtitle:
                        'إرفاق ملف PDF مع ملاحظات سريعة وربطه مباشرة بملف الطفل.',
                    icon: Icons.file_upload_outlined,
                    primaryColor: const Color(0xFFE8B547),
                    onTap: () => Navigator.of(context).pop('medical'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const WorkspaceInfoStrip(
                    icon: Icons.info_outline_rounded,
                    text:
                        'يمكنك البدء بأي نوع، والأفضل أن يجتمع التقرير الطبي مع تقرير التقدم داخل نفس السجل.',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  return selected;
}

Future<WorkspaceReportDraft?> showWorkspaceReportDraft(
  BuildContext context,
) async {
  final notesController = TextEditingController();

  final result = await showModalBottomSheet<WorkspaceReportDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;
      final surfaceColor = isDark ? const Color(0xFF151E20) : Colors.white;
      final sectionColor =
          isDark ? const Color(0xFF1B2729) : const Color(0xFFF7FBFB);
      final borderColor = isDark
          ? Colors.white.withValues(alpha: 0.08)
          : const Color(0xFFDCE8EA);

      return Padding(
        padding: EdgeInsets.only(
          right: AppSpacing.md,
          left: AppSpacing.md,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.12),
                  blurRadius: 34,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const WorkspaceBottomSheetHandle(),
                  const SizedBox(height: AppSpacing.md),
                  const WorkspaceDialogHeroBanner(
                    title: 'تقرير طبي جديد',
                    subtitle:
                        'أضف ملاحظتك أولًا، وبعدها ننتقل مباشرة لاختيار ملف PDF وربطه بملف الطفل.',
                    icon: Icons.description_rounded,
                    accent: Color(0xFFE8B547),
                    gradientColors: [
                      Color(0xFFE8B547),
                      Color(0xFFD99818),
                      Color(0xFF8C6A18),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: sectionColor,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const WorkspaceDialogSectionHeader(
                          title: 'وصف التقرير',
                          subtitle:
                              'هذه الملاحظة ستظهر داخل الكارت وتساعد في فهم محتوى الملف بسرعة.',
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: notesController,
                          minLines: 4,
                          maxLines: 6,
                          textAlignVertical: TextAlignVertical.top,
                          decoration: InputDecoration(
                            labelText: 'ملاحظات أو وصف التقرير (اختياري)',
                            hintText:
                                'مثال: تقرير أشعة حديث مع توصيات الطبيب...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: borderColor),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(16)),
                              borderSide: BorderSide(
                                color: AppColor.primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: surfaceColor,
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
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const WorkspaceInfoStrip(
                    icon: Icons.picture_as_pdf_rounded,
                    text:
                        'بعد الضغط على المتابعة، سيتم فتح اختيار ملف PDF مباشرة ثم رفعه وربطه بالتقرير.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColor.primaryColor,
                            AppColor.primaryDark,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.36),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.of(context).pop(
                              WorkspaceReportDraft(
                                notes: notesController.text.trim().isEmpty
                                    ? null
                                    : notesController.text.trim(),
                              ),
                            );
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 17),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.file_upload_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'التالي: اختيار ملف PDF',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  return result;
}

class WorkspaceReportCard extends StatefulWidget {
  const WorkspaceReportCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color primaryColor;
  final VoidCallback onTap;

  @override
  State<WorkspaceReportCard> createState() => WorkspaceReportCardState();
}

class WorkspaceReportCardState extends State<WorkspaceReportCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _shadowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _shadowAnimation = Tween<double>(begin: 8, end: 16).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedBuilder(
              animation: _shadowAnimation,
              builder: (context, child) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white,
                        Colors.white.withValues(alpha: 0.98),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: widget.primaryColor.withValues(alpha: 0.15),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.primaryColor.withValues(alpha: 0.15),
                        blurRadius: _shadowAnimation.value,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        /// 🎨 أيقونة ملونة مع خلفية مدرجة
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                widget.primaryColor.withValues(alpha: 0.2),
                                widget.primaryColor.withValues(alpha: 0.08),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  widget.primaryColor.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            widget.icon,
                            color: widget.primaryColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),

                        /// 📝 النص والتفاصيل
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                widget.title,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  height: 1.3,
                                ),
                                textAlign: TextAlign.right,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                widget.subtitle,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ],
                          ),
                        ),

                        /// ➡️ أيقونة السهم
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: widget.primaryColor,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
