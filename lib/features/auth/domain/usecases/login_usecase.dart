import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/auth/domain/entity/user_entity.dart';
import 'package:pacak/features/auth/domain/repository/auth_repository.dart';

class LoginUsecase implements Usecase<UserEntity, LoginParams> {
  final AuthRepository repository;

  LoginUsecase({required this.repository});

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    return await repository.login(
      email: params.email,
      password: params.password,
    );
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}
