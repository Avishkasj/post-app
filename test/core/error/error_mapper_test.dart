import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/error_mapper.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/error/failures.dart';

void main() {
  group('mapExceptionToFailure', () {
    final cases = <AppException, Type>{
      const NetworkException(): NetworkFailure,
      const UnauthorizedException(): UnauthorizedFailure,
      const ForbiddenException(): ForbiddenFailure,
      const NotFoundException(): NotFoundFailure,
      const ValidationException(): ValidationFailure,
      const ServerException(): ServerFailure,
      const ParsingException(): ParsingFailure,
      const CacheException(): UnknownFailure,
      const UnknownException(): UnknownFailure,
    };

    for (final entry in cases.entries) {
      test('mapExceptionToFailure_with${entry.key.runtimeType}_returns${entry.value}', () {
        final failure = mapExceptionToFailure(entry.key);
        expect(failure.runtimeType, entry.value);
        expect(failure.message, entry.key.message);
      });
    }
  });
}
