/// Infrastructure-level exceptions thrown by data sources.
///
/// These are internal to the `data` layer. Repositories catch them and map
/// each one to a corresponding [Failure] (see `failures.dart`) before
/// anything crosses into `domain`/`presentation`.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network error']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Forbidden']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found']);
}

class ValidationException extends AppException {
  const ValidationException([super.message = 'Invalid request']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error']);
}

class ParsingException extends AppException {
  const ParsingException([super.message = 'Malformed response']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Local storage error']);
}

class UnknownException extends AppException {
  const UnknownException([super.message = 'Unknown error']);
}
