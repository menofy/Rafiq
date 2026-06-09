import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_assigned_exercise.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_progress_data.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_reports_data.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

abstract class GuardianRepository {
  Future<List<Child>> getChildren();
  Future<List<Appointment>> getAppointments(List<Child> children);
  Future<List<GuardianAssignedExercise>> getAssignedExercises(
      List<Child> children);
  Future<GuardianSpecialistDirectory> getSpecialistDirectory(
      List<Child> children);
  Future<GuardianChatData> getChatData(List<Child> children);
  Future<GuardianProgressData> getProgressData();
  Future<GuardianReportsData> getReportsData();
}
