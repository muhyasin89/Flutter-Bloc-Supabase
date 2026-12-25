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

class SyncConflictException implements Exception {
  final Map<String, dynamic> serverPayload;
  final String message;

  const SyncConflictException({
    required this.serverPayload,
    this.message = 'Version conflict detected (409)',
  });
}

class PermanentSyncException implements Exception {
  final int statusCode;
  final String message;

  const PermanentSyncException({
    required this.statusCode,
    required this.message,
  });
}
