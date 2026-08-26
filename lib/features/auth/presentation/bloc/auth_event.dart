import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once, at app startup, to attempt session restoration.
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({
    required this.username,
    required this.password,
    this.rememberMe = true,
  });

  final String username;
  final String password;

  /// Whether to persist the session past this app run. Defaults to `true`
  /// so the spec's mandatory "restore session after restart" behavior
  /// holds without the caller having to opt in.
  final bool rememberMe;

  @override
  List<Object?> get props => [username, password, rememberMe];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
