import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_state.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';

class SpecialistSessionFormPage extends StatefulWidget {
  const SpecialistSessionFormPage({super.key});

  @override
  State<SpecialistSessionFormPage> createState() =>
      _SpecialistSessionFormPageState();
}

class _SpecialistSessionFormPageState extends State<SpecialistSessionFormPage> {
  late Future<List<SessionChildOption>> _childrenFuture;

  String? patientId;
  String? mode = 'حضوري';
  String? sessionType = 'أخصائي علاجي';

  final notesController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
  void initState() {
    super.initState();
    _childrenFuture = _loadChildren();
  }

  Future<List<SessionChildOption>> _loadChildren() async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return [];
    }

    try {
      final children =
          await SpecialistScopeResolver.loadAssignedChildren(pageSize: 30);

      final list = children
          .map((e) => SessionChildOption(id: e.id, name: e.fullName))
          .toList();

      if (list.isNotEmpty && patientId == null) {
        setState(() {
          patientId = list.first.id;
        });
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (picked != null) {
      selectedDate = picked;
      dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      setState(() {});
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      selectedTime = picked;
      final now = DateTime.now();
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );
      timeController.text = DateFormat('hh:mm a').format(dt);
      setState(() {});
    }
  }

  void _save(BuildContext context) {
    if (patientId == null || selectedDate == null || selectedTime == null) {
      _showSnackBar('يرجى استكمال جميع البيانات أولًا');
      return;
    }

    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      _showSnackBar('الخادم غير متصل حاليًا');
      return;
    }

    final scheduled = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    context.read<SpecialistSessionsCubit>().createSession(
          childId: patientId!,
          scheduledAtUtc: scheduled.toUtc(),
          durationMinutes: 45,
          notes: '${sessionType ?? ''} - ${mode ?? ''}\n${notesController.text}',
        );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SessionChildOption>>(
      future: _childrenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final children = snapshot.data ?? [];

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text('إضافة جلسة'),
            centerTitle: true,
          ),
          body: children.isEmpty
              ? const Center(
                  child: AppEmptyState(
                    title: 'لا يوجد أطفال مرتبطون',
                    subtitle: 'يجب ربط أطفال بهذا الأخصائي قبل إضافة جلسة.',
                  ),
                )
              : BlocProvider<SpecialistSessionsCubit>(
                  create: (_) => sl<SpecialistSessionsCubit>(),
                  child: BlocConsumer<SpecialistSessionsCubit, SpecialistSessionsState>(
                    listener: (context, state) {
                      if (state.status == SpecialistSessionsStatus.sessionCreated) {
                        _showSnackBar('تمت إضافة الجلسة بنجاح');
                        Navigator.of(context).pop(true);
                      }
                      if (state.status == SpecialistSessionsStatus.failure &&
                          state.errorMessage != null) {
                        _showSnackBar(state.errorMessage!);
                      }
                    },
                    builder: (context, state) {
                      final saving = state.status == SpecialistSessionsStatus.creatingSession;

                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          SpecialistSurfaceCard(
                            child: Column(
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: patientId,
                                  items: children
                                      .map(
                                        (patient) => DropdownMenuItem(
                                          value: patient.id,
                                          child: Text(patient.name),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) => setState(() => patientId = value),
                                  decoration: const InputDecoration(labelText: 'المريض'),
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: dateController,
                                  readOnly: true,
                                  onTap: _pickDate,
                                  decoration: const InputDecoration(labelText: 'التاريخ'),
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: timeController,
                                  readOnly: true,
                                  onTap: _pickTime,
                                  decoration: const InputDecoration(labelText: 'الوقت'),
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  initialValue: mode,
                                  items: const [
                                    DropdownMenuItem(value: 'حضوري', child: Text('حضوري')),
                                    DropdownMenuItem(value: 'أونلاين', child: Text('أونلاين')),
                                  ],
                                  onChanged: (value) => setState(() => mode = value),
                                  decoration: const InputDecoration(labelText: 'نوع الجلسة'),
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  initialValue: sessionType,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'أخصائي علاجي',
                                      child: Text('أخصائي علاجي'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'أخصائي نطق',
                                      child: Text('أخصائي نطق'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'أخصائي علاج وظيفي',
                                      child: Text('أخصائي علاج وظيفي'),
                                    ),
                                  ],
                                  onChanged: (value) => setState(() => sessionType = value),
                                  decoration: const InputDecoration(labelText: 'التخصص'),
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: notesController,
                                  maxLines: 4,
                                  decoration: const InputDecoration(labelText: 'الملاحظات'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          SpecialistPrimaryButton(
                            label: saving ? 'جارٍ الحفظ...' : 'حفظ الجلسة',
                            onPressed: () {
                              if (saving) return;
                              _save(context);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
        );
      },
    );
  }
}

class SessionChildOption {
  const SessionChildOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

