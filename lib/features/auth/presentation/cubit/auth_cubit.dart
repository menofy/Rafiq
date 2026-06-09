import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:rafiq_app/core/config/app_config.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/api/exceptions.dart';
import 'package:rafiq_app/core/services/auth_service.dart';
import 'package:rafiq_app/core/services/google_sign_in_service.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/domain/usecases/auth_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this.loginUseCase,
    required this.getSavedSessionUseCase,
    required this.logoutUseCase,
    AuthService? authService,
    GoogleSignInService? googleSignInService,
  })  : _authService = authService ?? AuthService(),
        _googleSignInService = googleSignInService ?? GoogleSignInService(),
        super(const AuthState());

  final LoginUseCase loginUseCase;
  final GetSavedSessionUseCase getSavedSessionUseCase;
  final LogoutUseCase logoutUseCase;
  final AuthService _authService;
  final GoogleSignInService _googleSignInService;

  Future<void> restoreSession() async {
    if (isClosed) return;
    emit(state.copyWith(status: AuthStatus.checkingSession, clearError: true));
    final result = await getSavedSessionUseCase();
    String? failureMessage;
    AuthEntity? restoredSession;

    result.fold(
      (failure) => failureMessage = failure.message,
      (session) => restoredSession = session,
    );

    if (failureMessage != null) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: failureMessage,
        clearSession: true,
      ));
      return;
    }

    if (restoredSession == null) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        clearSession: true,
        clearError: true,
      ));
      return;
    }

    final activeSession = await _refreshSessionIfNeeded(restoredSession!);

    if (activeSession == null) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        clearSession: true,
        clearError: true,
      ));
      return;
    }

    if (isClosed) return;
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      session: activeSession,
      clearError: true,
    ));

    await _initializeSignalR(activeSession);
  }

  Future<void> login({
    required String email,
    required String password,
    required AuthRole role,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    final result = await loginUseCase(
      LoginParams(email: email.trim(), password: password.trim(), role: role),
    );

    if (result.isLeft()) {
      final failure = result.swap().getOrElse(() => throw Exception());
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: failure.message,
        clearSession: true,
      ));
      return;
    }

    final session = result.getOrElse(() => throw Exception());

    if (!session.isProfileComplete) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: 'يجب تغيير كلمة المرور أولًا.',
        clearSession: true,
      ));
      return;
    }

    if (isClosed) return;
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      session: session,
      clearError: true,
    ));

    await _initializeSignalR(session);
  }

  Future<void> _initializeSignalR(AuthEntity session) async {
    try {
      if (!AppConfig.isApiConfigured) return;
      final signalRService = SignalRService();
      await signalRService.connect();
    } catch (e) {
      debugPrint('[AuthCubit] SignalR initialization failed: $e');
    }
  }

  Future<void> _disconnectSignalR() async {
    try {
      final signalRService = SignalRService();
      await signalRService.disconnect();
    } catch (e) {
      debugPrint('[AuthCubit] SignalR disconnection failed: $e');
    }
  }

  Future<void> logout() async {
    if (isClosed) return;
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    await _googleSignInService.signOut();
    _disconnectSignalR();

    final result = await logoutUseCase();

    result.fold(
      (failure) {
        if (isClosed) return;
        emit(state.copyWith(
          status: AuthStatus.failure,
          errorMessage: failure.message,
          clearSession: true,
        ));
      },
      (_) {
        if (isClosed) return;
        emit(state.copyWith(
          status: AuthStatus.unauthenticated,
          clearSession: true,
          clearError: true,
        ));
      },
    );
  }

  Future<AuthEntity?> _refreshSessionIfNeeded(AuthEntity session) async {
    if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
      return session;
    }

    final needsRefresh =
        !_authService.hasActiveSession() || _authService.shouldRefreshToken();

    if (!needsRefresh) {
      return session;
    }

    try {
      final response = await _authService.refreshToken();

      if (response.requiresPasswordChange || !response.hasUsableTokens) {
        return null;
      }

      return AuthEntity(
        userId: response.userId,
        fullName: response.fullName,
        email: response.email,
        role: _resolveRole(response.roles, session.role),
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        isProfileComplete: !response.requiresPasswordChange,
      );
    } catch (_) {
      return _authService.hasActiveSession() ? session : null;
    }
  }

  AuthRole _resolveRole(List<String> roles, AuthRole fallbackRole) {
    final normalizedRoles =
        roles.map((role) => role.trim().toLowerCase()).toList();

    if (normalizedRoles.contains('admin')) return AuthRole.admin;
    if (normalizedRoles.contains('specialist')) return AuthRole.specialist;
    if (normalizedRoles.contains('parent') ||
        normalizedRoles.contains('guardian')) {
      return AuthRole.guardian;
    }

    return fallbackRole;
  }

  Future<void> registerParent({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    String? address,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      final response = await _authService.registerParent(
        email: email.trim(),
        password: password.trim(),
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        address: address?.trim(),
      );

      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        session: AuthEntity(
          userId: response.userId,
          fullName: response.fullName,
          email: response.email,
          role: AuthRole.guardian,
          accessToken: response.accessToken,
          refreshToken: response.refreshToken,
          isProfileComplete: !response.requiresPasswordChange,
        ),
        clearError: true,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: _extractErrorMessage(e),
        clearSession: true,
      ));
    }
  }

  Future<void> registerSpecialist({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String specialization,
    String? bio,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      final response = await _authService.registerSpecialist(
        email: email.trim(),
        password: password.trim(),
        fullName: fullName.trim(),
        phoneNumber: phoneNumber.trim(),
        specialization: specialization.trim(),
        bio: bio?.trim(),
      );

      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        session: AuthEntity(
          userId: response.userId,
          fullName: response.fullName,
          email: response.email,
          role: AuthRole.specialist,
          accessToken: response.accessToken,
          refreshToken: response.refreshToken,
          isProfileComplete: !response.requiresPasswordChange,
        ),
        clearError: true,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: _extractErrorMessage(e),
        clearSession: true,
      ));
    }
  }

  Future<void> loginWithGoogle({
    required AuthRole fallbackRole,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));

    try {
      final idToken = await _googleSignInService.authenticateAndGetIdToken();
      final response = await _authService.googleLogin(idToken: idToken);

      final session = AuthEntity(
        userId: response.userId,
        fullName: response.fullName.trim().isEmpty
            ? response.email.split('@').first
            : response.fullName,
        email: response.email,
        role: _resolveRole(response.roles, fallbackRole),
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        isProfileComplete: !response.requiresPasswordChange,
      );

      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        session: session,
        clearError: true,
      ));

      await _initializeSignalR(session);
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: _extractErrorMessage(e),
        clearSession: true,
      ));
    }
  }

  String _extractErrorMessage(dynamic exception) {
    if (exception is AppException) {
      return exception.message;
    }

    if (exception.runtimeType.toString().contains('ApiError')) {
      try {
        return exception.getDisplayMessage();
      } catch (_) {
        return exception.toString();
      }
    }

    if (exception is Exception) {
      return exception.toString();
    }

    return 'حدث خطأ غير متوقع';
  }

  void clearTransientError() {
    if (state.status == AuthStatus.failure) {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        clearError: true,
        clearSession: true,
      ));
    }
  }
}
