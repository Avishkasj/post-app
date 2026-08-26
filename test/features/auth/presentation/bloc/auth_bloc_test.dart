import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/utils/result.dart';
import 'package:posts_app/features/auth/data/models/user_model.dart';
import 'package:posts_app/features/auth/domain/entities/user.dart';
import 'package:posts_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:posts_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:posts_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:posts_app/features/auth/domain/usecases/restore_session_usecase.dart';
import 'package:posts_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:posts_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:posts_app/features/auth/presentation/bloc/auth_state.dart';

import '../../../../helpers/fixtures.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late AuthBloc bloc;

  final user = UserModel.fromJson(currentUserJson());
  final session = AuthSession(user: user, accessToken: 'tok-1');

  setUp(() {
    repository = MockAuthRepository();
    bloc = AuthBloc(
      loginUseCase: LoginUseCase(repository),
      restoreSessionUseCase: RestoreSessionUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
    );
  });

  tearDown(() => bloc.close());

  test('initial state is AuthInitial', () {
    expect(bloc.state, const AuthInitial());
  });

  blocTest<AuthBloc, AuthState>(
    'appStarted_withStoredValidSession_emitsLoadingThenAuthenticated',
    setUp: () => when(() => repository.restoreSession()).thenAnswer((_) async => Ok(session)),
    build: () => bloc,
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => [const AuthLoading(), AuthAuthenticated(session)],
  );

  blocTest<AuthBloc, AuthState>(
    'appStarted_withMissingToken_emitsLoadingThenUnauthenticatedWithoutFailure',
    setUp: () => when(() => repository.restoreSession())
        .thenAnswer((_) async => const Err(UnauthorizedFailure('No active session.'))),
    build: () => bloc,
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => [const AuthLoading(), const AuthUnauthenticated()],
  );

  blocTest<AuthBloc, AuthState>(
    'loginSubmitted_withValidCredentials_emitsLoadingThenAuthenticated',
    setUp: () => when(() => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
          rememberMe: any(named: 'rememberMe'),
        ))
        .thenAnswer((_) async => Ok(session)),
    build: () => bloc,
    act: (bloc) => bloc.add(const AuthLoginSubmitted(username: 'emilys', password: 'emilyspass')),
    expect: () => [const AuthLoading(), AuthAuthenticated(session)],
  );

  blocTest<AuthBloc, AuthState>(
    'loginSubmitted_withInvalidCredentials_emitsLoadingThenUnauthenticatedWithFailure',
    setUp: () => when(() => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
          rememberMe: any(named: 'rememberMe'),
        ))
        .thenAnswer((_) async => const Err(UnauthorizedFailure('Invalid username or password.'))),
    build: () => bloc,
    act: (bloc) => bloc.add(const AuthLoginSubmitted(username: 'emilys', password: 'wrong')),
    expect: () => [
      const AuthLoading(),
      const AuthUnauthenticated(failure: UnauthorizedFailure('Invalid username or password.')),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'loginSubmitted_onNetworkFailure_emitsUnauthenticatedWithNetworkFailure',
    setUp: () => when(() => repository.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
          rememberMe: any(named: 'rememberMe'),
        ))
        .thenAnswer((_) async => const Err(NetworkFailure())),
    build: () => bloc,
    act: (bloc) => bloc.add(const AuthLoginSubmitted(username: 'emilys', password: 'emilyspass')),
    expect: () => [const AuthLoading(), isA<AuthUnauthenticated>()],
    verify: (bloc) => expect((bloc.state as AuthUnauthenticated).failure, isA<NetworkFailure>()),
  );

  blocTest<AuthBloc, AuthState>(
    'logoutRequested_clearsSessionAndEmitsUnauthenticated',
    setUp: () => when(() => repository.logout()).thenAnswer((_) async {}),
    build: () => bloc,
    seed: () => AuthAuthenticated(session),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [const AuthUnauthenticated()],
    verify: (_) => verify(() => repository.logout()).called(1),
  );
}
