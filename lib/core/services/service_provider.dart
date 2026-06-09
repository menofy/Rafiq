import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/dashboards_service.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';
import 'package:rafiq_app/core/services/sessions_service.dart';
import 'package:rafiq_app/core/services/treatment_plans_service.dart';

class ServiceProvider {
  static final ServiceProvider _instance = ServiceProvider._internal();

  late ApiClient _apiClient;
  late AuthStorage _authStorage;

  late AuthService _authService;
  late ChildrenService _childrenService;
  late AppointmentsService _appointmentsService;
  late SessionsService _sessionsService;
  late MediaService _mediaService;
  late TreatmentPlansService _treatmentPlansService;
  late MedicalReportsService _medicalReportsService;
  late ExercisesService _exercisesService;
  late AdminService _adminService;
  late DashboardsService _dashboardsService;
  late ProfileImagesService _profileImagesService;
  late MessagesService _messagesService;
  late ProgressReportsService _progressReportsService;

  bool _isInitialized = false;

  factory ServiceProvider() => _instance;

  ServiceProvider._internal();

  Future<void> initialize() async {
    if (_isInitialized) return;

    _apiClient = ApiClient();
    _authStorage = AuthStorage();
    await _authStorage.ensureReady();

    _initializeServices();

    _isInitialized = true;
  }

  void _initializeServices() {
    _authService = AuthService(
      apiClient: _apiClient,
      authStorage: _authStorage,
    );

    _childrenService = ChildrenService(apiClient: _apiClient);
    _appointmentsService = AppointmentsService(apiClient: _apiClient);
    _sessionsService = SessionsService(apiClient: _apiClient);
    _mediaService = MediaService(apiClient: _apiClient);
    _treatmentPlansService = TreatmentPlansService(apiClient: _apiClient);
    _medicalReportsService = MedicalReportsService(apiClient: _apiClient);
    _exercisesService = ExercisesService(apiClient: _apiClient);
    _adminService = AdminService(apiClient: _apiClient);
    _dashboardsService = DashboardsService(apiClient: _apiClient);
    _profileImagesService = ProfileImagesService(apiClient: _apiClient);
    _messagesService = MessagesService(apiClient: _apiClient);
    _progressReportsService = ProgressReportsService(apiClient: _apiClient);
  }

  Future<void> reset() async {
    _isInitialized = false;
    await initialize();
  }

  AuthService get auth => _authService;
  ChildrenService get children => _childrenService;
  AppointmentsService get appointments => _appointmentsService;
  SessionsService get sessions => _sessionsService;
  MediaService get media => _mediaService;
  TreatmentPlansService get treatmentPlans => _treatmentPlansService;
  MedicalReportsService get medicalReports => _medicalReportsService;
  ExercisesService get exercises => _exercisesService;
  AdminService get admin => _adminService;
  DashboardsService get dashboards => _dashboardsService;
  ProfileImagesService get profileImages => _profileImagesService;
  MessagesService get messages => _messagesService;
  ProgressReportsService get progressReports => _progressReportsService;
  AuthStorage get authStorage => _authStorage;
  ApiClient get apiClient => _apiClient;

  void updateBaseUrl(String newBaseUrl) {
    _apiClient.updateBaseUrl(newBaseUrl);
  }

  bool hasActiveSession() => _authStorage.hasSession();
  String? getCurrentUserId() => _authStorage.getUserId();
  String? getCurrentUserEmail() => _authStorage.getEmail();
  List<String> getCurrentUserRoles() => _authStorage.getRoles();
  bool hasRole(String role) => _authStorage.hasRole(role);
  bool hasAnyRole(List<String> roles) => _authStorage.hasAnyRole(roles);
}
