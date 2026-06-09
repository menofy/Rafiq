import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:rafiq_app/core/api/api_client.dart';
import 'package:rafiq_app/core/api/api_consumer.dart';
import 'package:rafiq_app/core/api/dio_consumer.dart';
import 'package:rafiq_app/core/services/admin_service.dart';
import 'package:rafiq_app/core/services/appointments_service.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/core/services/dashboards_service.dart';
import 'package:rafiq_app/core/services/exercises_service.dart';
import 'package:rafiq_app/core/services/google_sign_in_service.dart';
import 'package:rafiq_app/core/services/media_service.dart';
import 'package:rafiq_app/core/services/medical_reports_service.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/profile_images_service.dart';
import 'package:rafiq_app/core/services/progress_reports_service.dart';
import 'package:rafiq_app/core/services/service_provider.dart';
import 'package:rafiq_app/core/services/sessions_service.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/core/services/treatment_plans_service.dart';
import 'package:rafiq_app/features/guardian/data/services/notification_service.dart';
import 'package:rafiq_app/features/guardian/data/services/exercise_completion_checker.dart';
import 'package:rafiq_app/features/guardian/data/services/exercise_reminder_manager.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';
import 'package:rafiq_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:rafiq_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:rafiq_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:rafiq_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:rafiq_app/features/auth/domain/usecases/auth_usecase.dart';
import 'package:rafiq_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rafiq_app/core/cubit/realtime/realtime_events_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/dashboard/specialist_dashboard_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/notifications/specialist_notifications_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/account/specialist_account_cubit.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/specialist_profile_service.dart';
import 'package:rafiq_app/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:rafiq_app/features/guardian/data/repositories/guardian_repository_impl.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/home/guardian_home_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/appointments/guardian_appointments_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/exercises/guardian_exercises_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/progress/guardian_progress_cubit.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'package:rafiq_app/features/specialist/data/repositories/specialist_repository_impl.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  if (!sl.isRegistered<AppPreferences>()) {
    sl.registerLazySingleton<AppPreferences>(() => AppPreferences());
  }

  if (!sl.isRegistered<ApiClient>()) {
    sl.registerLazySingleton<ApiClient>(() => ApiClient());
  }

  if (!sl.isRegistered<ServiceProvider>()) {
    sl.registerLazySingleton<ServiceProvider>(() => ServiceProvider());
  }

  if (!sl.isRegistered<AuthService>()) {
    sl.registerLazySingleton<AuthService>(() => AuthService());
  }

  if (!sl.isRegistered<GoogleSignInService>()) {
    sl.registerLazySingleton<GoogleSignInService>(() => GoogleSignInService());
  }

  if (!sl.isRegistered<ChildrenService>()) {
    sl.registerLazySingleton<ChildrenService>(
      () => ChildrenService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<AppointmentsService>()) {
    sl.registerLazySingleton<AppointmentsService>(
      () => AppointmentsService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<MedicalReportsService>()) {
    sl.registerLazySingleton<MedicalReportsService>(
      () => MedicalReportsService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<MediaService>()) {
    sl.registerLazySingleton<MediaService>(
      () => MediaService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<ExercisesService>()) {
    sl.registerLazySingleton<ExercisesService>(
      () => ExercisesService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<TreatmentPlansService>()) {
    sl.registerLazySingleton<TreatmentPlansService>(
      () => TreatmentPlansService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<SessionsService>()) {
    sl.registerLazySingleton<SessionsService>(
      () => SessionsService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<ProgressReportsService>()) {
    sl.registerLazySingleton<ProgressReportsService>(
      () => ProgressReportsService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<MessagesService>()) {
    sl.registerLazySingleton<MessagesService>(
      () => MessagesService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<ProfileImagesService>()) {
    sl.registerLazySingleton<ProfileImagesService>(
      () => ProfileImagesService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<AdminService>()) {
    sl.registerLazySingleton<AdminService>(
      () => AdminService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<DashboardsService>()) {
    sl.registerLazySingleton<DashboardsService>(
      () => DashboardsService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<Dio>()) {
    sl.registerLazySingleton<Dio>(Dio.new);
  }

  if (!sl.isRegistered<ApiConsumer>()) {
    sl.registerLazySingleton<ApiConsumer>(() => DioConsumer(client: sl()));
  }

  if (!sl.isRegistered<AuthLocalDataSource>()) {
    sl.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(preferences: sl()),
    );
  }

  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(authService: sl<AuthService>()),
    );
  }

  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
      ),
    );
  }

  if (!sl.isRegistered<LoginUseCase>()) {
    sl.registerLazySingleton<LoginUseCase>(() => LoginUseCase(sl()));
  }

  if (!sl.isRegistered<GetSavedSessionUseCase>()) {
    sl.registerLazySingleton<GetSavedSessionUseCase>(
      () => GetSavedSessionUseCase(sl()),
    );
  }

  if (!sl.isRegistered<LogoutUseCase>()) {
    sl.registerLazySingleton<LogoutUseCase>(() => LogoutUseCase(sl()));
  }

  if (!sl.isRegistered<AuthCubit>()) {
    sl.registerFactory<AuthCubit>(
      () => AuthCubit(
        loginUseCase: sl(),
        getSavedSessionUseCase: sl(),
        logoutUseCase: sl(),
        authService: sl<AuthService>(),
        googleSignInService: sl<GoogleSignInService>(),
      ),
    );
  }

  if (!sl.isRegistered<SpecialistSessionsCubit>()) {
    sl.registerFactory<SpecialistSessionsCubit>(
      () => SpecialistSessionsCubit(
        specialistRepository: sl<SpecialistRepository>(),
        authService: sl<AuthService>(),
      ),
    );
  }

  if (!sl.isRegistered<SpecialistDashboardCubit>()) {
    sl.registerFactory<SpecialistDashboardCubit>(
      () => SpecialistDashboardCubit(
        specialistRepository: sl<SpecialistRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<SpecialistNotificationsCubit>()) {
    sl.registerFactory<SpecialistNotificationsCubit>(
      () => SpecialistNotificationsCubit(
        specialistRepository: sl<SpecialistRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<SpecialistAccountCubit>()) {
    sl.registerFactory<SpecialistAccountCubit>(
      () => SpecialistAccountCubit(
        specialistRepository: sl<SpecialistRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<RealTimeEventsCubit>()) {
    sl.registerSingleton<RealTimeEventsCubit>(RealTimeEventsCubit());
  }

  // Initialize SignalR service with RealTimeEventsCubit
  if (!sl.isRegistered<SignalRService>()) {
    final signalRService = SignalRService();
    signalRService.setRealtimeCubit(sl<RealTimeEventsCubit>());
    sl.registerSingleton<SignalRService>(signalRService);
  }

  // Notification & Reminder services
  if (!sl.isRegistered<NotificationService>()) {
    final notificationService = NotificationService();
    await notificationService.init();
    await notificationService.requestPermissions();
    sl.registerSingleton<NotificationService>(notificationService);
  }

  if (!sl.isRegistered<ExerciseCompletionChecker>()) {
    sl.registerLazySingleton<ExerciseCompletionChecker>(
      () => ExerciseCompletionChecker(
        sessionsService: sl<SessionsService>(),
      ),
    );
  }

  if (!sl.isRegistered<ExerciseReminderManager>()) {
    sl.registerLazySingleton<ExerciseReminderManager>(
      () => ExerciseReminderManager(
        notificationService: sl<NotificationService>(),
        completionChecker: sl<ExerciseCompletionChecker>(),
      ),
    );
  }

  if (!sl.isRegistered<AuthStorage>()) {
    sl.registerLazySingleton<AuthStorage>(() => AuthStorage());
  }

  if (!sl.isRegistered<SpecialistProfileService>()) {
    sl.registerLazySingleton<SpecialistProfileService>(
      () => SpecialistProfileService(apiClient: sl<ApiClient>()),
    );
  }

  if (!sl.isRegistered<GuardianRepository>()) {
    sl.registerLazySingleton<GuardianRepository>(
      () => GuardianRepositoryImpl(
        childrenService: sl<ChildrenService>(),
        appointmentsService: sl<AppointmentsService>(),
        exercisesService: sl<ExercisesService>(),
        medicalReportsService: sl<MedicalReportsService>(),
        messagesService: sl<MessagesService>(),
        progressReportsService: sl<ProgressReportsService>(),
        treatmentPlansService: sl<TreatmentPlansService>(),
        adminService: sl<AdminService>(),
        specialistProfileService: sl<SpecialistProfileService>(),
        authStorage: sl<AuthStorage>(),
      ),
    );
  }

  if (!sl.isRegistered<GuardianHomeCubit>()) {
    sl.registerFactory<GuardianHomeCubit>(
      () => GuardianHomeCubit(
        repository: sl<GuardianRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GuardianAppointmentsCubit>()) {
    sl.registerFactory<GuardianAppointmentsCubit>(
      () => GuardianAppointmentsCubit(
        repository: sl<GuardianRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GuardianExercisesCubit>()) {
    sl.registerFactory<GuardianExercisesCubit>(
      () => GuardianExercisesCubit(
        repository: sl<GuardianRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GuardianChatsCubit>()) {
    sl.registerFactory<GuardianChatsCubit>(
      () => GuardianChatsCubit(
        repository: sl<GuardianRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GuardianProgressCubit>()) {
    sl.registerFactory<GuardianProgressCubit>(
      () => GuardianProgressCubit(
        repository: sl<GuardianRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<SpecialistRepository>()) {
    sl.registerLazySingleton<SpecialistRepository>(
      () => SpecialistRepositoryImpl(
        appointmentsService: sl<AppointmentsService>(),
        dashboardsService: sl<DashboardsService>(),
        progressReportsService: sl<ProgressReportsService>(),
        medicalReportsService: sl<MedicalReportsService>(),
      ),
    );
  }
}
