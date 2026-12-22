import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/auth/domain/entity/user_entity.dart';
import 'package:pacak/features/auth/domain/repository/auth_repository.dart';

class GoogleLoginUsecase implements Usecase<UserEntity, NoParams> {
  final AuthRepository repository;

  GoogleLoginUsecase({required this.repository});

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return await repository.loginWithGoogle();
  }
}
