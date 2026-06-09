import 'package:dartz/dartz.dart';
import 'package:rafiq_app/core/api/failures.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthEntity>> login({
    required String email,
    required String password,
    required AuthRole role,
  });

  Future<Either<Failure, AuthEntity?>> getSavedSession();

  Future<Either<Failure, Unit>> logout();
}
