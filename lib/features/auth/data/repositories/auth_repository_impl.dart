import 'package:dartz/dartz.dart';
import 'package:rafiq_app/core/api/exceptions.dart';
import 'package:rafiq_app/core/api/failures.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:rafiq_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:rafiq_app/features/auth/data/models/auth_model.dart';
import 'package:rafiq_app/features/auth/domain/entities/auth_entity.dart';
import 'package:rafiq_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  @override
  Future<Either<Failure, AuthEntity?>> getSavedSession() async {
    try {
      return Right(localDataSource.getCachedSession());
    } on CacheException catch (error) {
      return Left(CacheFailure(error.message, error.statusCode));
    } catch (_) {
      return Left(CacheFailure('تعذر استرجاع الجلسة المحفوظة.'));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> login({
    required String email,
    required String password,
    required AuthRole role,
  }) async {
    try {
      final session = await remoteDataSource.login(
        email: email,
        password: password,
        role: role,
      );
      await localDataSource.cacheSession(AuthModel.fromEntity(session));
      return Right(session);
    } on AppException catch (error) {
      return Left(ServerFailure(error.message, error.statusCode));
    } on Exception catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '').trim();
      return Left(
        ServerFailure(
          message.isEmpty ? 'تعذر تسجيل الدخول حاليًا.' : message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      final cachedSession = localDataSource.getCachedSession();

      await localDataSource.clearSession();

      SignalRService().disconnect();

      if (cachedSession != null) {
        remoteDataSource.logout(cachedSession.accessToken);
      }

      return const Right(unit);
    } catch (_) {
      return Left(ServerFailure('تعذر تسجيل الخروج حاليًا.'));
    }
  }
}
