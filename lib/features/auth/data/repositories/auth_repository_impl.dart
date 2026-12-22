import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/features/auth/data/datasources/auth_local_datasources.dart';
import 'package:pacak/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:pacak/features/auth/data/models/user_model.dart';
import 'package:pacak/features/auth/domain/entity/user_entity.dart';
import 'package:pacak/features/auth/domain/repository/auth_repository.dart';

import '../../../../core/error/exceptions.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource authRemoteDataSource;
  final AuthLocalDatasources authLocalDataSource;

  AuthRepositoryImpl({
    required this.authRemoteDataSource,
    required this.authLocalDataSource,
  });

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final remoteUser = authRemoteDataSource.getCurrentUser();
      if (remoteUser != null) {
        return Right(remoteUser);
      }

      final cachedUser = await authLocalDataSource.getCacheUser();
      return Right(cachedUser);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      return Right(authRemoteDataSource.hasActiveSession());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    return _authenticate(() => authRemoteDataSource.login(email, password));
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithGoogle() async {
    return _authenticate(() => authRemoteDataSource.loginWithGoogle());
  }

  Future<Either<Failure, UserEntity>> _authenticate(
    Future<UserModel> Function() signIn,
  ) async {
    try {
      final user = await signIn();
      final accessToken = authRemoteDataSource.getAccessToken();
      if (accessToken != null) {
        await authLocalDataSource.cacheToken(accessToken);
      }
      await authLocalDataSource.cachedUser(user);

      return Right(user);
    } on AuthCancelledException {
      return const Left(AuthCancelledFailure());
    } on InvalidCredentialsException {
      return const Left(InvalidCredentialFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await authRemoteDataSource.logout();
      await authLocalDataSource.clearToken();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
