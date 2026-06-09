import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan_exercise_create_item.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';
import 'package:rafiq_app/features/workspace/presentation/dialogs/shared/workspace_dialog_shared.dart';

class WorkspaceTreatmentPlanDraft {
  const WorkspaceTreatmentPlanDraft({
    required this.title,
    required this.startDate,
    required this.endDate,
    this.notes,
    required this.exercises,
  });

  final String title;
  final String startDate;
  final String endDate;
  final String? notes;
  final List<TreatmentPlanExerciseCreateItem> exercises;
}

Future<WorkspaceTreatmentPlanDraft?> showWorkspaceTreatmentPlanDraft(
  BuildContext context, {
  required List<Exercise> availableExercises,
}) async {
  final now = DateTime.now();

  final titleController = TextEditingController();
  final startController =
      TextEditingController(text: formatWorkspaceDateOnly(now));
  final endController = TextEditingController(
    text: formatWorkspaceDateOnly(now.add(const Duration(days: 30))),
  );
  final notesController = TextEditingController();

  String selectedExerciseId =
      availableExercises.isNotEmpty ? availableExercises.first.id : '';

  String selectedExerciseName =
      availableExercises.isNotEmpty ? availableExercises.first.name : '';

  final repsController = TextEditingController(text: '10');
  final setsController = TextEditingController(text: '2');
  final frequencyController = TextEditingController(text: '2');
  final exercisesById = {
    for (final exercise in availableExercises) exercise.id: exercise,
  };

  final List<TreatmentPlanExerciseCreateItem> selectedExercises = [];

  final result = await showModalBottomSheet<WorkspaceTreatmentPlanDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final surfaceColor = isDark ? const Color(0xFF151E20) : Colors.white;
          final sectionColor =
              isDark ? const Color(0xFF1B2729) : const Color(0xFFF7FBFB);
          final borderColor = isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFDCE8EA);
          final titlePreview = titleController.text.trim().isEmpty
              ? 'خطة علاج مخصصة'
              : titleController.text.trim();
          final selectedExercise = selectedExerciseId.isEmpty
              ? null
              : exercisesById[selectedExerciseId];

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
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.34 : 0.12),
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
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 52,
                          height: 5,
                          decoration: BoxDecoration(
                            color: borderColor,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [
                              Color(0xFF169B9D),
                              Color(0xFF0F7F81),
                              Color(0xFF215A7A),
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: -28,
                              left: -8,
                              child: Container(
                                width: 98,
                                height: 98,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -42,
                              right: -24,
                              child: Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.12),
                                        foregroundColor: Colors.white,
                                      ),
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.18),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.auto_graph_rounded,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'صمّم خطة علاجية فخمة',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 27,
                                    fontWeight: FontWeight.w900,
                                    height: 1.05,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'رتّب الهدف، الفترة، والتمارين في تجربة واحدة واضحة وسريعة قبل الحفظ.',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.86),
                                    fontSize: 13,
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TreatmentPlanDraftMetric(
                                        label: 'مدة الخطة',
                                        value: resolveDraftDurationLabel(
                                          startController.text.trim(),
                                          endController.text.trim(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TreatmentPlanDraftMetric(
                                        label: 'تمارين مضافة',
                                        value:
                                            selectedExercises.length.toString(),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TreatmentPlanDraftMetric(
                                        label: 'المكتبة',
                                        value: availableExercises.length
                                            .toString(),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    titlePreview,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TreatmentPlanDraftSection(
                        title: 'هوية الخطة',
                        subtitle:
                            'اكتب عنوانًا قويًا وحدد المدة بصيغة `YYYY-MM-DD`.',
                        child: Column(
                          children: [
                            buildStyledTextField(
                              controller: titleController,
                              label: 'عنوان الخطة',
                              icon: Icons.title_rounded,
                              hint: 'مثال: برنامج تقوية التوازن والتركيز',
                              onChanged: (_) => setModalState(() {}),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: buildStyledTextField(
                                    controller: endController,
                                    label: 'تاريخ النهاية',
                                    icon: Icons.event_rounded,
                                    hint: 'YYYY-MM-DD',
                                    onChanged: (_) => setModalState(() {}),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: buildStyledTextField(
                                    controller: startController,
                                    label: 'تاريخ البداية',
                                    icon: Icons.calendar_today_rounded,
                                    hint: 'YYYY-MM-DD',
                                    onChanged: (_) => setModalState(() {}),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.end,
                                children: [
                                  PlanPresetChip(
                                    label: '14 يوم',
                                    onTap: () {
                                      endController.text =
                                          resolveDraftEndDateFromPreset(
                                        startController.text.trim(),
                                        14,
                                      );
                                      setModalState(() {});
                                    },
                                  ),
                                  PlanPresetChip(
                                    label: '30 يوم',
                                    onTap: () {
                                      endController.text =
                                          resolveDraftEndDateFromPreset(
                                        startController.text.trim(),
                                        30,
                                      );
                                      setModalState(() {});
                                    },
                                  ),
                                  PlanPresetChip(
                                    label: '60 يوم',
                                    onTap: () {
                                      endController.text =
                                          resolveDraftEndDateFromPreset(
                                        startController.text.trim(),
                                        60,
                                      );
                                      setModalState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TreatmentPlanDraftSection(
                        title: 'أضف تمرينًا للخطة',
                        subtitle:
                            'اختر التمرين وحدد الجرعة اليومية المناسبة قبل إضافته.',
                        backgroundColor: sectionColor,
                        child: Column(
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: selectedExerciseId.isEmpty
                                  ? null
                                  : selectedExerciseId,
                              decoration: InputDecoration(
                                labelText: 'اختر التمرين',
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: Icon(
                                    Icons.sports_gymnastics_rounded,
                                    color: AppColor.primaryColor,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: borderColor,
                                    width: 1.2,
                                  ),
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
                              ),
                              items: availableExercises.map((exercise) {
                                return DropdownMenuItem<String>(
                                  value: exercise.id,
                                  child: Text(exercise.name),
                                );
                              }).toList(),
                              onChanged: (value) {
                                final selected = availableExercises.firstWhere(
                                  (exercise) => exercise.id == value,
                                );
                                setModalState(() {
                                  selectedExerciseId = selected.id;
                                  selectedExerciseName = selected.name;
                                });
                              },
                            ),
                            if (selectedExercise != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColor.primaryColor.withValues(
                                    alpha: 0.08,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColor.primaryColor.withValues(
                                      alpha: 0.14,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      selectedExercise.name,
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: theme.colorScheme.onSurface,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      selectedExercise.exerciseType,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: AppColor.primaryColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (selectedExercise.description != null &&
                                        selectedExercise.description!
                                            .trim()
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        truncatePlanDraftText(
                                          selectedExercise.description!.trim(),
                                        ),
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.72),
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: buildStyledTextField(
                                    controller: setsController,
                                    label: 'المجموعات',
                                    icon: Icons.layers_rounded,
                                    hint: '2',
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: buildStyledTextField(
                                    controller: repsController,
                                    label: 'العدات',
                                    icon: Icons.repeat_rounded,
                                    hint: '10',
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            buildStyledTextField(
                              controller: frequencyController,
                              label: 'التكرار اليومي',
                              icon: Icons.calendar_month_rounded,
                              hint: '2',
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColor.primaryColor.withValues(
                                        alpha: 0.14,
                                      ),
                                      AppColor.primaryColor.withValues(
                                        alpha: 0.06,
                                      ),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColor.primaryColor.withValues(
                                      alpha: 0.18,
                                    ),
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    if (selectedExerciseId.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('اختر تمرينًا أولًا'),
                                        ),
                                      );
                                      return;
                                    }

                                    final reps = int.tryParse(
                                        repsController.text.trim());
                                    final sets = int.tryParse(
                                        setsController.text.trim());
                                    final frequency = int.tryParse(
                                      frequencyController.text.trim(),
                                    );

                                    if (reps == null ||
                                        sets == null ||
                                        frequency == null ||
                                        reps <= 0 ||
                                        sets <= 0 ||
                                        frequency <= 0) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'أدخل أرقامًا صحيحة أكبر من صفر',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    setModalState(() {
                                      selectedExercises.add(
                                        TreatmentPlanExerciseCreateItem(
                                          exerciseId: selectedExerciseId,
                                          expectedReps: reps,
                                          sets: sets,
                                          dailyFrequency: frequency,
                                        ),
                                      );
                                    });

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'تمت إضافة $selectedExerciseName'),
                                        backgroundColor: AppColor.primaryColor,
                                      ),
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 15),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_circle_rounded,
                                          color: AppColor.primaryColor,
                                          size: 22,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'إضافة التمرين إلى الخطة',
                                          style: TextStyle(
                                            color: AppColor.primaryColor,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TreatmentPlanDraftSection(
                        title: 'التمارين المضافة',
                        subtitle: selectedExercises.isEmpty
                            ? 'أضف تمرينًا واحدًا على الأقل لتكتمل الخطة.'
                            : 'راجع الترتيب والجرعات، ويمكنك حذف أي تمرين قبل الحفظ.',
                        backgroundColor: sectionColor,
                        child: selectedExercises.isEmpty
                            ? Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: surfaceColor,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Text(
                                  'لا توجد تمارين مضافة حتى الآن.',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.66),
                                  ),
                                ),
                              )
                            : Column(
                                children: selectedExercises
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final index = entry.key;
                                  final item = entry.value;
                                  final linkedExercise =
                                      exercisesById[item.exerciseId];
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom:
                                          index == selectedExercises.length - 1
                                              ? 0
                                              : 12,
                                    ),
                                    child: SelectedPlanExerciseCard(
                                      title: linkedExercise?.name ??
                                          selectedExerciseName,
                                      subtitle: linkedExercise?.exerciseType ??
                                          'تمرين علاجي',
                                      reps: item.expectedReps,
                                      sets: item.sets,
                                      dailyFrequency: item.dailyFrequency,
                                      index: index,
                                      onRemove: () {
                                        setModalState(() {
                                          selectedExercises.removeAt(index);
                                        });
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TreatmentPlanDraftSection(
                        title: 'ملاحظات إضافية',
                        subtitle:
                            'أي تنبيه مهم للأخصائي أو للأسرة أثناء التنفيذ.',
                        backgroundColor: sectionColor,
                        child: TextFormField(
                          controller: notesController,
                          minLines: 3,
                          maxLines: 4,
                          textAlignVertical: TextAlignVertical.top,
                          decoration: InputDecoration(
                            hintText: 'أضف ملاحظات إضافية عن الخطة العلاجية...',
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
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColor.primaryColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'ملخص قبل الحفظ',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${selectedExercises.length} تمارين • ${resolveDraftDurationLabel(startController.text.trim(), endController.text.trim())}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.72),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                                color: AppColor.primaryColor.withValues(
                                  alpha: 0.36,
                                ),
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
                                if (titleController.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('عنوان الخطة مطلوب'),
                                    ),
                                  );
                                  return;
                                }

                                if (selectedExercises.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content:
                                          Text('أضف تمرينًا واحدًا على الأقل'),
                                    ),
                                  );
                                  return;
                                }

                                final startDate = DateTime.tryParse(
                                  startController.text.trim(),
                                );
                                final endDate = DateTime.tryParse(
                                  endController.text.trim(),
                                );

                                if (startDate == null || endDate == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'راجع صيغة التاريخ: YYYY-MM-DD',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                if (endDate.isBefore(startDate)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'تاريخ النهاية يجب أن يكون بعد البداية'),
                                    ),
                                  );
                                  return;
                                }

                                Navigator.pop(
                                  context,
                                  WorkspaceTreatmentPlanDraft(
                                    title: titleController.text.trim(),
                                    startDate: startController.text.trim(),
                                    endDate: endController.text.trim(),
                                    notes: notesController.text.trim().isEmpty
                                        ? null
                                        : notesController.text.trim(),
                                    exercises: selectedExercises,
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 17),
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
                                      'حفظ الخطة العلاجية',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.3,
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
    },
  );

  return result;
}

class TreatmentPlanDraftMetric extends StatelessWidget {
  const TreatmentPlanDraftMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class TreatmentPlanDraftSection extends StatelessWidget {
  const TreatmentPlanDraftSection({
    required this.title,
    required this.subtitle,
    required this.child,
    this.backgroundColor,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: backgroundColor ??
            (isDark ? const Color(0xFF1B2729) : const Color(0xFFF7FBFB)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : const Color(0xFFDDE8EA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class PlanPresetChip extends StatelessWidget {
  const PlanPresetChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      backgroundColor: AppColor.primaryColor.withValues(alpha: 0.10),
      side: BorderSide(
        color: AppColor.primaryColor.withValues(alpha: 0.16),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      label: Text(
        label,
        style: const TextStyle(
          color: AppColor.primaryColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class SelectedPlanExerciseCard extends StatelessWidget {
  const SelectedPlanExerciseCard({
    required this.title,
    required this.subtitle,
    required this.reps,
    required this.sets,
    required this.dailyFrequency,
    required this.index,
    required this.onRemove,
  });

  final String title;
  final String subtitle;
  final int reps;
  final int sets;
  final int dailyFrequency;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF152224) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : const Color(0xFFDCE8EA),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onRemove,
            style: IconButton.styleFrom(
              backgroundColor: AppColor.error.withValues(alpha: 0.10),
              foregroundColor: AppColor.error,
            ),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SelectedExerciseSpec(
                      icon: Icons.repeat_rounded,
                      label: '$reps عدة',
                    ),
                    SelectedExerciseSpec(
                      icon: Icons.layers_rounded,
                      label: '$sets مجموعات',
                    ),
                    SelectedExerciseSpec(
                      icon: Icons.calendar_month_rounded,
                      label: '$dailyFrequency يوميًا',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SelectedExerciseSpec extends StatelessWidget {
  const SelectedExerciseSpec({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColor.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColor.primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

String resolveDraftDurationLabel(String startDate, String endDate) {
  final start = DateTime.tryParse(startDate);
  final end = DateTime.tryParse(endDate);
  if (start == null || end == null) {
    return 'غير محسوبة';
  }

  final days = end.difference(start).inDays + 1;
  if (days <= 0) {
    return 'راجع التواريخ';
  }
  if (days == 1) {
    return 'يوم واحد';
  }
  return '$days يومًا';
}

String resolveDraftEndDateFromPreset(String startDate, int durationDays) {
  final start = DateTime.tryParse(startDate) ?? DateTime.now();
  return formatWorkspaceDateOnly(
    start.add(Duration(days: durationDays - 1)),
  );
}

String truncatePlanDraftText(String text, {int maxLength = 110}) {
  final clean = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (clean.length <= maxLength) {
    return clean;
  }
  return '${clean.substring(0, maxLength - 1)}…';
}
