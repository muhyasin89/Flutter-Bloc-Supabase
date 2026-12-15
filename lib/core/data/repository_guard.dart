import 'package:dartz/dartz.dart';
import 'package:pacak/core/error/exceptions.dart';
import 'package:pacak/core/error/failure.dart';

Future<Either<Failure, T>> guardServerCall<T>(
  Future<T> Function() action,
) async {
  try {
    return Right(await action());
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}
