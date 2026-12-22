import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure([this.message = 'Unexpected error']);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server failure']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache failure']);
}

class InvalidCredentialFailure extends Failure {
  const InvalidCredentialFailure([super.message = 'Invalid credentials']);
}

class AuthCancelledFailure extends Failure {
  const AuthCancelledFailure([super.message = 'Sign-in cancelled']);
}
