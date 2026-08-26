import '../error/failures.dart';

/// A minimal `Result`/`Either`-style wrapper for operations that can fail
/// with a typed [Failure].
///
/// Rather than pulling in a functional-programming package for a single
/// two-case union, this uses a Dart 3 sealed class so callers get
/// exhaustiveness-checked `switch` handling for free:
///
/// ```dart
/// switch (result) {
///   case Ok(:final value): ...
///   case Err(:final failure): ...
/// }
/// ```
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
