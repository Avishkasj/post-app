import 'package:equatable/equatable.dart';

/// Typed failures returned by repositories to the domain/presentation
/// layers. The presentation layer only ever sees one of these - never a
/// raw [Exception] or `DioException` - so every Bloc can pattern-match on
/// a closed, well-known set of failure types.
sealed class Failure extends Equatable {
  const Failure(this.message);

  /// User-facing, human-readable message.
  final String message;

  @override
  List<Object?> get props => [message];
}

/// No connectivity, DNS failure, socket error, or request timeout.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Unable to reach the server. Please check your connection.']);
}

/// HTTP 401 - missing/expired/invalid credentials or token.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Your session has expired. Please log in again.']);
}

/// HTTP 403 - authenticated but not permitted.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'You do not have permission to do that.']);
}

/// HTTP 404 - resource not found.
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The requested item could not be found.']);
}

/// HTTP 400 or other client-side validation rejected by the server.
class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'The request was invalid.']);
}

/// HTTP 500+ - something went wrong on the server.
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on the server. Please try again later.']);
}

/// Response body was not valid JSON, or did not match the expected shape.
class ParsingFailure extends Failure {
  const ParsingFailure([super.message = 'Received an unexpected response from the server.']);
}

/// Anything that doesn't fit the categories above.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
