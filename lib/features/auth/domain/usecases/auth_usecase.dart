import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:rafiq_app/core/api/failures.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/domain/repositories/auth_repository.dart';

class LoginParams extends Equatable {
  const LoginParams({
    required this.email,
    required this.password,
    required this.role,
  });

  final String email;
  final String password;
  final AuthRole role;

  @override
  List<Object?> get props => [email, password, role];
}

class LoginUseCase {
  LoginUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, AuthEntity>> call(LoginParams params) {
    return repository.login(
      email: params.email,
      password: params.password,
      role: params.role,
    );
  }
}

class GetSavedSessionUseCase {
  GetSavedSessionUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, AuthEntity?>> call() {
    return repository.getSavedSession();
  }
}

class LogoutUseCase {
  LogoutUseCase(this.repository);

  final AuthRepository repository;

  Future<Either<Failure, Unit>> call() {
    return repository.logout();
  }
}
