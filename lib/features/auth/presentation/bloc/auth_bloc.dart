// Named constructor params below are intentionally public-facing while the
// fields they populate are private - `this._field` initializing formals
// would force each parameter's external name to be private too, which
// callers in other files (DI, tests) could no longer pass by name.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/result.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/restore_session_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Owns session/authentication state for the whole app. Deliberately kept
/// separate from `PostsBloc` (see `features/posts`) so that "am I logged
/// in" and "what posts am I looking at" evolve independently - logging
/// out, for instance, does not need to know anything about pagination or
/// search state.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUseCase loginUseCase,
    required RestoreSessionUseCase restoreSessionUseCase,
    required LogoutUseCase logoutUseCase,
  })  : _loginUseCase = loginUseCase,
        _restoreSessionUseCase = restoreSessionUseCase,
        _logoutUseCase = logoutUseCase,
        super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final LoginUseCase _loginUseCase;
  final RestoreSessionUseCase _restoreSessionUseCase;
  final LogoutUseCase _logoutUseCase;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await _restoreSessionUseCase();
    switch (result) {
      case Ok(:final value):
        emit(AuthAuthenticated(value));
      case Err():
        // See AuthUnauthenticated's doc comment: startup failures are
        // intentionally silent.
        emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(AuthLoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await _loginUseCase(
      username: event.username,
      password: event.password,
      rememberMe: event.rememberMe,
    );
    switch (result) {
      case Ok(:final value):
        emit(AuthAuthenticated(value));
      case Err(:final failure):
        emit(AuthUnauthenticated(failure: failure));
    }
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _logoutUseCase();
    emit(const AuthUnauthenticated());
  }
}
