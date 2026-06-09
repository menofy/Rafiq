import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/session.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';

class WorkspaceData {
  const WorkspaceData({
    required this.child,
    required this.appointments,
    required this.reports,
    required this.plans,
    required this.sessions,
    required this.messages,
    required this.progress,
  });

  final Child child;
  final List<Appointment> appointments;
  final List<MedicalReport> reports;
  final List<TreatmentPlan> plans;
  final List<Session> sessions;
  final List<MessageItem> messages;
  final List<ProgressReport> progress;

  factory WorkspaceData.empty(
      {required String childName, required String childId}) {
    return WorkspaceData(
      child: Child(
        id: childId,
        parentProfileId: '',
        specialistProfileId: null,
        fullName: childName,
        dateOfBirth: null,
        gender: ChildGender.male,
        diagnosis: null,
      ),
      appointments: const [],
      reports: const [],
      plans: const [],
      sessions: const [],
      messages: const [],
      progress: const [],
    );
  }
}
