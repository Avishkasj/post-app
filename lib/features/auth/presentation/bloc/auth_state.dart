import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Before startup session-restoration has resolved. The app should show a
/// neutral splash/loading UI, not the login form, in this state.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// A login attempt is in flight. Session-restoration also passes through
/// this state briefly at startup.
class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}

/// No authenticated session. [failure] is only ever populated as the
/// direct result of a *login attempt* the user made - a failed/absent
/// session restoration at startup intentionally reports `failure: null`
/// so the login screen opens cleanly instead of greeting the user with an
/// error the moment the app launches.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.failure});

  final Failure? failure;

  @override
  List<Object?> get props => [failure];
}
