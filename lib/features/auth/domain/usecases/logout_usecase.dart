import '../repositories/auth_repository.dart';

/// Encapsulates clearing the current session, both locally and (from the
/// Bloc's perspective) in application state.
class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
