import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Result<AuthSession>> login({
    required String username,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final response = await _remote.login(username: username, password: password);
      // Session persistence/restoration is the app's mandatory default
      // behavior (spec section 6/7) - `rememberMe` defaults to checked in
      // the UI, so out-of-the-box behavior always persists. Unchecking it
      // is a deliberate, real opt-out: the login still succeeds and works
      // for the rest of this app run, it just won't survive a restart.
      if (rememberMe) {
        await _local.saveSession(accessToken: response.accessToken, user: response.user);
      }
      return Ok(AuthSession(user: response.user, accessToken: response.accessToken));
    } on AppException catch (e) {
      return Err(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<AuthSession>> restoreSession() async {
    try {
      final token = await _local.getAccessToken();
      if (token == null || token.isEmpty) {
        return const Err(UnauthorizedFailure('No active session.'));
      }

      try {
        // Re-validate against the server so a revoked/expired token doesn't
        // silently restore a session that will fail on first use.
        final user = await _remote.getCurrentUser();
        await _local.saveSession(accessToken: token, user: user);
        return Ok(AuthSession(user: user, accessToken: token));
      } on UnauthorizedException {
        // The token really is invalid - clear it and force a fresh login.
        await _local.clearSession();
        return const Err(UnauthorizedFailure('Your session has expired. Please log in again.'));
      } on NetworkException {
        // We couldn't reach the server, but we still hold a token from a
        // previous successful login - don't punish the user for being
        // offline by logging them out. Fall back to the cached profile.
        final cachedUser = await _local.getCachedUser();
        if (cachedUser != null) {
          return Ok(AuthSession(user: cachedUser, accessToken: token));
        }
        return const Err(NetworkFailure('Unable to reach the server to restore your session.'));
      }
    } on AppException catch (e) {
      return Err(mapExceptionToFailure(e));
    }
  }

  @override
  Future<void> logout() => _local.clearSession();
}
