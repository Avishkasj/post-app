import '../../../../core/utils/result.dart';
import '../entities/user.dart';

/// Domain-facing contract for authentication and session management.
///
/// Returns `Result<AuthSession>` so callers (usecases/Bloc) are forced to
/// explicitly handle failure - there is no exception to forget to catch,
/// and the presentation layer never sees a raw infrastructure error.
abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String username,
    required String password,
    required bool rememberMe,
  });

  /// Restores a session from local storage, optionally re-validating it
  /// against the server via `GET /auth/me`. Returns an [Err] (e.g.
  /// `UnauthorizedFailure`) if no valid session exists.
  Future<Result<AuthSession>> restoreSession();

  Future<void> logout();
}
