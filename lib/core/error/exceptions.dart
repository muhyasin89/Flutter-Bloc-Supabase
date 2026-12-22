class ServerException implements Exception {
  final String message;

  const ServerException([this.message = 'Server failure']);
}

class CacheException implements Exception {
  final String message;

  const CacheException([this.message = 'Cache failure']);
}

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();
}

class AuthCancelledException implements Exception {
  const AuthCancelledException();
}
