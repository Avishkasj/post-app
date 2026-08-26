import '../../../../core/utils/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Encapsulates the "log in with username/password" business operation.
///
/// Usecases exist so the Bloc depends on intent-named operations
/// (`LoginUseCase.call(...)`) rather than reaching into a general-purpose
/// repository directly - this keeps each unit of business logic small,
/// independently testable, and easy to reuse (e.g. from a future
/// "re-authenticate" flow) without duplicating logic.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String username,
    required String password,
    required bool rememberMe,
  }) {
    return _repository.login(username: username, password: password, rememberMe: rememberMe);
  }
}
