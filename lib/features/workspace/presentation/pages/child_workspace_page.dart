import 'package:flutter/material.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rafiq_app/core/utils/helpers/media_picker_helper.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart'
    show AppPreferences;
import 'package:rafiq_app/features/workspace/helpers/workspace_dialogs.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_upload_workflows.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_tabs_widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/exercises/exercise.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan_exercise.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan_exercise_create_item.dart';
import 'package:rafiq_app/core/models/paged_result.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';
import 'package:rafiq_app/core/services/sessions_service.dart';
import 'package:rafiq_app/core/services/treatment_plans_service.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/features/workspace/presentation/models/workspace_data.dart';
import 'package:rafiq_app/features/workspace/presentation/sheets/treatment_plan_details_sheet.dart';
import 'package:rafiq_app/features/workspace/presentation/sheets/progress_report_details_sheet.dart';
import 'package:rafiq_app/features/workspace/presentation/sheets/child_profile_image_sheet.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/child_workspace_app_bar.dart';

class ChildWorkspacePage extends StatefulWidget {
  const ChildWorkspacePage({
    super.key,
    this.childName = 'الطفل',
    this.childId,
    this.initialTab = 0,
  });

  final String childName;
  final String? childId;
  final int initialTab;

  @override
  State<ChildWorkspacePage> createState() => _ChildWorkspacePageState();
}

class _ChildWorkspacePageState extends State<ChildWorkspacePage> {
  late Future<WorkspaceData> _future;
  bool _isMutating = false;
  WorkspaceData? _lastLoadedData;

  bool get _hasChildId =>
      widget.childId != null && widget.childId!.trim().isNotEmpty;
  bool get _isServiceUnavailable =>
      AppConstants.useMockAuth || !AppConfig.isApiConfigured || !_hasChildId;

  String get _childId {
    final id = widget.childId;
    return id?.trim() ?? '';
  }

  AuthRole get _role =>
      context.read<AuthCubit>().state.session?.role ?? AuthRole.guardian;
  String get _currentUserId =>
      (AppPreferences().getData(AppConstants.parentProfileIdKey) as String?) ??
      '';
  bool get _canCreateAppointment =>
      _role == AuthRole.specialist || _role == AuthRole.admin;
  bool get _canManageChildProfileImage =>
      _role == AuthRole.guardian || _role == AuthRole.admin;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<WorkspaceData> _load() async {
    if (_isServiceUnavailable) {
      return _emptyWorkspaceData();
    }

    try {
      final childFuture = sl<ChildrenService>().getChildById(childId: _childId);
      final appointmentsFuture =
          sl<AppointmentsService>().getAppointmentsByChild(
        childId: _childId,
        pageNumber: 1,
        pageSize: 20,
      );
      final reportsFuture =
          sl<MedicalReportsService>().getMedicalReportsByChild(
        childId: _childId,
        pageNumber: 1,
        pageSize: 20,
      );
      final plansFuture = sl<TreatmentPlansService>().getTreatmentPlansByChild(
        childId: _childId,
        pageNumber: 1,
        pageSize: 20,
      );
      final sessionsFuture = sl<SessionsService>().getSessionsByChild(
        childId: _childId,
        pageNumber: 1,
        pageSize: 20,
      );
      final messagesFuture = sl<MessagesService>().getMessagesByChild(
        childId: _childId,
        pageNumber: 1,
        pageSize: 30,
      );
      final progressFuture =
          sl<ProgressReportsService>().getProgressReportsByChild(
        childId: _childId,
        pageNumber: 1,
        pageSize: 20,
      );

      await Future.wait<void>([
        childFuture.then((_) {}),
        appointmentsFuture.then((_) {}),
        reportsFuture.then((_) {}),
        plansFuture.then((_) {}),
        sessionsFuture.then((_) {}),
        messagesFuture.then((_) {}),
        progressFuture.then((_) {}),
      ]);

      final child = await childFuture;
      final appointments = await appointmentsFuture;
      final reports = await reportsFuture;
      final plans = await plansFuture;
      final sessions = await sessionsFuture;
      final messages = await messagesFuture;
      final progress = await progressFuture;

      return WorkspaceData(
        child: child,
        appointments: appointments.items
            .where((e) => e.status != AppointmentStatus.cancelled)
            .toList(),
        reports: reports.items,
        plans: plans.items,
        sessions: sessions.items,
        messages: messages.items,
        progress: progress.items,
      );
    } on ApiError catch (error) {
      _showDeferredMessage(error.getDisplayMessage());
      return _emptyWorkspaceData();
    } catch (_) {
      _showDeferredMessage('تعذر تحميل مساحة الطفل حاليًا.');
      return _emptyWorkspaceData();
    }
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  WorkspaceData _emptyWorkspaceData() {
    return WorkspaceData.empty(
      childName: widget.childName,
      childId: _childId,
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showDeferredMessage(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showMessage(message);
    });
  }

  bool _guardServiceAvailability() {
    if (_isServiceUnavailable) {
      _showMessage('الخدمة غير متاحة حاليًا.');
      return false;
    }
    return true;
  }

  String _readErrorMessage(Object error) {
    if (error is ApiError) {
      return error.getDisplayMessage();
    }
    return 'تعذر تنفيذ العملية حاليًا.';
  }

  Future<void> _runServerMutation({
    required Future<void> Function() action,
    required String successMessage,
    bool refreshAfter = true,
  }) async {
    if (!mounted) return;
    setState(() {
      _isMutating = true;
    });
    try {
      await action();
      _showMessage(successMessage);
      if (refreshAfter) {
        _refresh();
      }
    } catch (error) {
      _showMessage(_readErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isMutating = false;
        });
      }
    }
  }

  Future<void> _createAppointment() async {
    if (!_guardServiceAvailability()) {
      return;
    }

    final draft = await showWorkspaceAppointmentDraft(context);
    if (draft == null) return;

    await _runServerMutation(
      action: () async {
        await sl<AppointmentsService>().createAppointment(
          childId: _childId,
          scheduledAtUtc: draft.scheduledAt.toUtc(),
          durationMinutes: draft.durationMinutes,
          notes: draft.notes,
        );
      },
      successMessage: 'تم إنشاء الموعد بنجاح.',
    );
  }

  Future<void> _cancelAppointment(Appointment item) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    if (!await _confirmDeleteAppointment()) {
      return;
    }

    await _runServerMutation(
      action: () => sl<AppointmentsService>().cancelAppointment(
        appointmentId: item.id,
        scheduledAtUtc: item.scheduledAtUtc,
        durationMinutes: item.durationMinutes,
        notes: item.notes,
      ),
      successMessage: 'تمت إزالة الموعد من القائمة.',
    );
  }

  Future<void> _completeAppointment(Appointment item) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    await _runServerMutation(
      action: () => sl<AppointmentsService>().completeAppointment(
        appointmentId: item.id,
        scheduledAtUtc: item.scheduledAtUtc,
        durationMinutes: item.durationMinutes,
        notes: item.notes,
      ),
      successMessage: 'تم إكمال الموعد.',
    );
  }

  Future<void> _createReport() async {
    if (!_guardServiceAvailability()) {
      return;
    }

    /// 🎯 اختيار نوع التقرير أولاً
    final reportType = await showWorkspaceReportTypeMenu(context);
    if (reportType == null) return;

    if (reportType == 'progress') {
      /// 📈 توليد تقرير التقدم
      await _createProgressReport();
    } else if (reportType == 'medical') {
      /// 📄 رفع تقرير طبي
      await _createMedicalReport();
    }
  }

  Future<void> _createProgressReport() async {
    if (!_guardServiceAvailability()) {
      return;
    }

    /// 📅 اختيار فترة زمنية
    if (!mounted) return;
    final range = await showWorkspaceDateRangeDraft(context);
    if (range == null) return;

    /// 🔄 تحليل التواريخ
    final from = DateTime.tryParse(range.fromDate);
    final to = DateTime.tryParse(range.toDate);
    if (from == null || to == null) {
      _showMessage('صيغة التاريخ غير صحيحة.');
      return;
    }

    /// 🚀 توليد التقرير
    await _runServerMutation(
      action: () async {
        await sl<ProgressReportsService>().generateProgressReport(
          childId: _childId,
          fromDate: from,
          toDate: to,
        );
      },
      successMessage: 'تم توليد تقرير التقدم بنجاح.',
    );
  }

  Future<void> _createMedicalReport() async {
    final draft = await showWorkspaceReportDraft(context);
    if (draft == null) return;

    final File? file = await MediaPickerHelper.pickPdfFile();
    if (file == null) {
      _showMessage('لم يتم اختيار ملف PDF.');
      return;
    }

    await _runServerMutation(
      action: () async {
        await WorkspaceUploadWorkflows.uploadMedicalReport(
          childId: _childId,
          file: file,
          notes: draft.notes ?? '',
        );
      },
      successMessage: 'تم إنشاء التقرير الطبي.',
    );
  }

  Future<void> _deleteReport(String reportId) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    await _runServerMutation(
      action: () =>
          sl<MedicalReportsService>().deleteMedicalReport(reportId: reportId),
      successMessage: 'تم حذف التقرير.',
    );
  }

  Future<void> _downloadReport(String reportId) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    if (!mounted) return;
    setState(() {
      _isMutating = true;
    });
    try {
      // Get download URL from server
      final url = await sl<MedicalReportsService>()
          .getMedicalReportDownloadUrl(reportId: reportId);

      if (url.trim().isEmpty) {
        _showMessage('لا يوجد رابط تنزيل.');
        return;
      }

      // Get save directory - try downloads first, fallback to app documents
      Directory? saveDir = await getDownloadsDirectory();
      saveDir ??= await getApplicationDocumentsDirectory();

      // Extract filename from URL or use timestamp
      final fileName =
          'Medical_Report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final filePath = '${saveDir.path}/$fileName';

      // Download file using Dio
      final dio = Dio();
      await dio.download(url, filePath);

      if (!mounted) return;
      _showMessage('✓ تم تحميل الملف: $fileName');
    } catch (error) {
      if (!mounted) return;
      _showMessage(_readErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isMutating = false;
        });
      }
    }
  }

  Future<void> _createTreatmentPlan() async {
    if (!_guardServiceAvailability()) {
      return;
    }

    late final PagedResult<Exercise> exercisesPage;
    try {
      exercisesPage = await sl<ExercisesService>().getExercises(
        pageNumber: 1,
        pageSize: 50,
        isActive: true,
      );
    } catch (error) {
      _showMessage(_readErrorMessage(error));
      return;
    }

    if (exercisesPage.items.isEmpty) {
      _showMessage('لا توجد تمارين متاحة لإنشاء خطة علاجية.');
      return;
    }

    // Secondary client-side filter: only active exercises with valid numeric IDs
    final activeExercises = exercisesPage.items
        .where((e) =>
            e.isActive && e.id.trim().isNotEmpty && int.tryParse(e.id) != null)
        .toList();

    if (activeExercises.isEmpty) {
      _showMessage('لا توجد تمارين نشطة صالحة لإنشاء خطة علاجية.');
      return;
    }

    if (!mounted) return;
    final draft = await showWorkspaceTreatmentPlanDraft(
      context,
      availableExercises: activeExercises,
    );
    if (draft == null) return;

    final startDate = DateTime.tryParse(draft.startDate);
    final endDate = DateTime.tryParse(draft.endDate);
    if (startDate == null || endDate == null) {
      _showMessage('صيغة التاريخ غير صحيحة.');
      return;
    }

    await _runServerMutation(
      action: () async {
        await sl<TreatmentPlansService>().createTreatmentPlan(
          childId: _childId,
          title: draft.title,
          notes: draft.notes,
          startDate: startDate,
          endDate: endDate,
          exercises: draft.exercises,
        );
      },
      successMessage: 'تم إنشاء خطة العلاج.',
    );
  }

  Future<void> _togglePlan(TreatmentPlan plan) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    await _runServerMutation(
      action: () async {
        await sl<TreatmentPlansService>().updateTreatmentPlan(
          treatmentPlanId: plan.id,
          title: plan.title,
          notes: plan.notes,
          isActive: !plan.isActive,
          exercises: plan.exercises
              .map(
                (e) => TreatmentPlanExerciseCreateItem(
                  exerciseId: e.exerciseId,
                  expectedReps: e.expectedReps,
                  sets: e.sets,
                  dailyFrequency: e.dailyFrequency,
                ),
              )
              .toList(),
        );
      },
      successMessage: 'تم تحديث حالة خطة العلاج.',
    );
  }

  Future<void> _deletePlan(String planId) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    if (!await _confirmDeleteTreatmentPlan()) return;

    await _runServerMutation(
      action: () => sl<TreatmentPlansService>().deleteTreatmentPlan(
        treatmentPlanId: planId,
      ),
      successMessage: 'تم حذف الخطة العلاجية.',
    );
  }

  Future<bool> _confirmDeleteAppointment() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الموعد'),
        content: const Text('هل تريد إزالة هذا الموعد من القائمة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('تراجع'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    return confirm == true;
  }

  Future<bool> _confirmDeleteTreatmentPlan() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('حذف الخطة العلاجية'),
            content: const Text('هل أنت متأكد من حذف الخطة نهائيًا؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        );
      },
    );

    return confirm == true;
  }

  Future<TreatmentPlanExercise?> _selectExerciseDialog(
    List<TreatmentPlanExercise> activePlanExercises,
  ) {
    return showDialog<TreatmentPlanExercise>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('اختر التمرين المراد تنفيذه'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: activePlanExercises.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, thickness: 0.5),
                itemBuilder: (context, index) {
                  final exercise = activePlanExercises[index];
                  final exerciseTitle = exercise.exerciseName.trim().isEmpty
                      ? exercise.exerciseId
                      : exercise.exerciseName;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      exerciseTitle,
                      textAlign: TextAlign.right,
                    ),
                    subtitle: Text(
                      'العدات: ${exercise.expectedReps} • المجموعات: ${exercise.sets} • يوميًا: ${exercise.dailyFrequency}',
                      textAlign: TextAlign.right,
                    ),
                    onTap: () => Navigator.of(dialogContext).pop(exercise),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
            ],
          ),
        );
      },
    );
  }

  // ignore: unused_element
  Future<void> _startSession(WorkspaceData data) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    final activePlanExercises = data.plans
        .where((plan) => plan.isActive)
        .expand((plan) => plan.exercises)
        .toList();

    if (activePlanExercises.isEmpty) {
      _showMessage('لا توجد تمارين نشطة متاحة لبدء جلسة منزلية.');
      return;
    }

    final selectedExercise = await _selectExerciseDialog(activePlanExercises);

    if (selectedExercise == null) return;

    await _runServerMutation(
      action: () async {
        await sl<SessionsService>().startSession(
          childId: _childId,
          exerciseId: selectedExercise.exerciseId,
          treatmentPlanExerciseId: selectedExercise.id,
        );
      },
      successMessage: 'تم بدء الجلسة المنزلية.',
    );
  }

  Future<void> _submitSessionVideo(String sessionId) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    final File? file = await MediaPickerHelper.pickVideoFile();
    if (file == null) {
      _showMessage('لم يتم اختيار فيديو.');
      return;
    }

    await _runServerMutation(
      action: () async {
        await WorkspaceUploadWorkflows.uploadSessionVideo(
          childId: _childId,
          sessionId: sessionId,
          file: file,
        );
      },
      successMessage: 'تم إرسال فيديو الجلسة.',
    );
  }

  String _guessReceiverUserId() {
    final snapshot = _lastLoadedData;
    if (snapshot == null) return '';

    for (final item in snapshot.messages) {
      if (item.senderUserId != _currentUserId) {
        return item.senderUserId;
      }
      if (item.receiverUserId != _currentUserId) {
        return item.receiverUserId;
      }
    }

    return '';
  }

  // ignore: unused_element
  Future<void> _composeMessage() async {
    if (!_guardServiceAvailability()) {
      return;
    }

    final draft = await showWorkspaceMessageDraft(
      context,
      defaultReceiverUserId: _guessReceiverUserId(),
    );
    if (draft == null) return;

    await _runServerMutation(
      action: () async {
        await sl<MessagesService>().sendMessage(
          childId: _childId,
          receiverUserId: draft.receiverUserId,
          content: draft.content,
        );
      },
      successMessage: 'تم إرسال الرسالة.',
    );
  }

  // ignore: unused_element
  Future<void> _markMessageAsRead(String messageId) async {
    if (!_guardServiceAvailability()) {
      return;
    }

    await _runServerMutation(
      action: () =>
          sl<MessagesService>().markMessageAsRead(messageId: messageId),
      successMessage: 'تم تحديث حالة الرسالة.',
    );
  }

  Future<void> _generateProgress() async {
    if (!_guardServiceAvailability()) {
      return;
    }

    final range = await showWorkspaceDateRangeDraft(context);
    if (range == null) return;

    final from = DateTime.tryParse(range.fromDate);
    final to = DateTime.tryParse(range.toDate);
    if (from == null || to == null) {
      _showMessage('صيغة التاريخ غير صحيحة.');
      return;
    }

    await _runServerMutation(
      action: () async {
        await sl<ProgressReportsService>().generateProgressReport(
          childId: _childId,
          fromDate: from,
          toDate: to,
        );
      },
      successMessage: 'تم توليد تقرير التقدم.',
    );
  }

  Future<void> _showChildProfileImageActions() async {
    if (!_guardServiceAvailability() || !_canManageChildProfileImage) {
      return;
    }

    final action = await showChildProfileImageSheet(context);

    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case ChildProfileImageAction.pickNew:
        await _changeChildProfileImage();
        break;
      case ChildProfileImageAction.removeCurrent:
        await _removeChildProfileImage();
        break;
    }
  }

  Future<void> _changeChildProfileImage() async {
    if (!_guardServiceAvailability() || !_canManageChildProfileImage) {
      return;
    }

    final file = await MediaPickerHelper.pickImageFile();
    if (file == null || !mounted) {
      return;
    }

    setState(() {
      _isMutating = true;
    });

    try {
      final media = await sl<MediaService>().uploadImage(
        file: file,
        category: MediaCategory.profileImage,
        description: 'Child Profile Image',
      );

      await sl<ProfileImagesService>().setChildProfileImage(
        childId: _childId,
        mediaId: media.id,
      );

      ChildProfileAvatar.evictCacheFor(_childId);
      _refresh();
      _showMessage('تم تحديث صورة الطفل بنجاح.');
    } catch (error) {
      _showMessage(_readErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isMutating = false;
        });
      }
    }
  }

  Future<void> _removeChildProfileImage() async {
    if (!_guardServiceAvailability() || !_canManageChildProfileImage) {
      return;
    }

    setState(() {
      _isMutating = true;
    });

    try {
      await sl<ProfileImagesService>()
          .deleteChildProfileImage(childId: _childId);
      ChildProfileAvatar.evictCacheFor(_childId);
      _refresh();
      _showMessage('تم حذف صورة الطفل.');
    } on ApiError catch (error) {
      if (error.status == 404) {
        _showMessage('لا توجد صورة محفوظة لهذا الطفل.');
      } else {
        _showMessage(error.getDisplayMessage());
      }
    } catch (error) {
      _showMessage(_readErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isMutating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayData = _lastLoadedData ?? _emptyWorkspaceData();
    final displayChildName = displayData.child.fullName.trim().isNotEmpty
        ? displayData.child.fullName
        : widget.childName;
    final displayChildId = displayData.child.id.trim().isNotEmpty
        ? displayData.child.id
        : _childId;

    return DefaultTabController(
      initialIndex: widget.initialTab.clamp(0, 4),
      length: 5,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: ChildWorkspaceAppBar(
            childId: displayChildId,
            childName: displayChildName,
            canManageChildProfileImage: _canManageChildProfileImage,
            onRefresh: _refresh,
            onProfileImagePressed: _showChildProfileImageActions,
          ),
          body: _buildWorkspaceBody(),
        ),
      ),
    );
  }

  Widget _buildWorkspaceBody() {
    return Stack(
      children: [
        FutureBuilder<WorkspaceData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: AppSkeletonList(count: 3),
              );
            }

            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: AppErrorState(
                  title: 'تعذر تحميل مساحة الطفل',
                  subtitle: 'تحقق من الاتصال ثم أعد المحاولة.',
                  onAction: _refresh,
                ),
              );
            }

            final data = snapshot.data ?? _emptyWorkspaceData();
            _lastLoadedData = data;

            return _buildWorkspaceTabs(data);
          },
        ),
        if (_isMutating) _buildLoadingOverlay(),
      ],
    );
  }

  Widget _buildWorkspaceTabs(WorkspaceData data) {
    return TabBarView(
      children: [
        WorkspaceOverviewTab(
          child: data.child,
          viewerRoleLabel: _role.arabicLabel,
          appointments: data.appointments,
          reports: data.reports,
          plans: data.plans,
          sessions: data.sessions,
          messages: data.messages,
          progressReports: data.progress,
        ),
        WorkspaceAppointmentsTab(
          items: data.appointments,
          onCreate: _canCreateAppointment ? _createAppointment : null,
          onCancel: _cancelAppointment,
          onComplete: _completeAppointment,
        ),
        WorkspaceReportsTab(
          medicalReports: data.reports,
          progressReports: data.progress,
          onCreateMedical: _role == AuthRole.guardian ? null : _createReport,
          onDeleteMedical: _role == AuthRole.guardian ? null : _deleteReport,
          onDownloadMedical: _downloadReport,
          onGenerateProgress:
              _role == AuthRole.guardian ? null : _generateProgress,
          onViewProgressReport: _role == AuthRole.guardian
              ? null
              : (report) => showProgressReportDetailsSheet(context, report),
        ),
        WorkspacePlansTab(
          items: data.plans,
          onCreate: _role == AuthRole.guardian ? null : _createTreatmentPlan,
          onToggle: _role == AuthRole.guardian ? null : _togglePlan,
          onDelete: _role == AuthRole.guardian ? null : _deletePlan,
          onView: (plan) => showTreatmentPlanDetailsSheet(context, plan),
        ),
        WorkspaceSessionsTab(
          items: data.sessions,
          onStart: null,
          onSubmit: _role == AuthRole.guardian ? null : _submitSessionVideo,
        ),
      ],
    );
  }

  Widget _buildLoadingOverlay() {
    return const Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: Color(0x14000000),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
