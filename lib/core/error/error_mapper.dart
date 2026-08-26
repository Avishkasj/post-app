import 'exceptions.dart';
import 'failures.dart';

/// Single, shared mapping from infrastructure [AppException]s to
/// domain-facing [Failure]s. Every repository funnels through this instead
/// of re-implementing the same `switch` (which is exactly the kind of
/// "duplicated networking logic" the architecture aims to avoid).
Failure mapExceptionToFailure(AppException e) => switch (e) {
      NetworkException(:final message) => NetworkFailure(message),
      UnauthorizedException(:final message) => UnauthorizedFailure(message),
      ForbiddenException(:final message) => ForbiddenFailure(message),
      NotFoundException(:final message) => NotFoundFailure(message),
      ValidationException(:final message) => ValidationFailure(message),
      ServerException(:final message) => ServerFailure(message),
      ParsingException(:final message) => ParsingFailure(message),
      CacheException(:final message) => UnknownFailure(message),
      UnknownException(:final message) => UnknownFailure(message),
    };
