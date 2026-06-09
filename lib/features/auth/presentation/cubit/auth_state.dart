import 'package:equatable/equatable.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';

enum AuthStatus {
  initial,
  checkingSession,
  unauthenticated,
  loading,
  authenticated,
  failure,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.session,
    this.errorMessage,
  });

  final AuthStatus status;
  final AuthEntity? session;
  final String? errorMessage;

  bool get isLoading => status == AuthStatus.loading || status == AuthStatus.checkingSession;
  bool get isAuthenticated => status == AuthStatus.authenticated && session != null;
  bool get hasResolvedSession => status != AuthStatus.initial && status != AuthStatus.checkingSession;

  AuthState copyWith({
    AuthStatus? status,
    AuthEntity? session,
    String? errorMessage,
    bool clearSession = false,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, session, errorMessage];
}
