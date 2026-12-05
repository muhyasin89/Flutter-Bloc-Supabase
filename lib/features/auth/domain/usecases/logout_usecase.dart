

import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';
import 'package:pacak/core/usecases/usecase.dart';
import 'package:pacak/features/auth/domain/repository/auth_repository.dart';

class LogoutUsecase implements Usecase<void, NoParams>{
  final AuthRepository repository;

  LogoutUsecase({required this.repository});


  @override
  Future<Either<Failure, void>> call(NoParams params) async{
    return await repository.logout();
  }
}