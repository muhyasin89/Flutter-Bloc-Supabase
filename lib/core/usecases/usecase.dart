import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/failure.dart';

abstract class Usecase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams{}