import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/utils/result.dart';
import 'package:posts_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:posts_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:posts_app/features/auth/data/models/auth_response_model.dart';
import 'package:posts_app/features/auth/data/models/user_model.dart';
import 'package:posts_app/features/auth/data/repositories/auth_repository_impl.dart';

import '../../../../helpers/fixtures.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late MockAuthRemoteDataSource remote;
  late MockAuthLocalDataSource local;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = MockAuthRemoteDataSource();
    local = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(remoteDataSource: remote, localDataSource: local);
    registerFallbackValue(UserModel.fromJson(currentUserJson()));
  });

  group('login', () {
    test('login_withValidCredentials_returnsUserAndStoresToken', () async {
      final user = UserModel.fromJson(currentUserJson());
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenAnswer((_) async => AuthResponseModel(user: user, accessToken: 'tok-123'));
      when(() => local.saveSession(accessToken: any(named: 'accessToken'), user: any(named: 'user')))
          .thenAnswer((_) async {});

      final result = await repository.login(username: 'emilys', password: 'emilyspass', rememberMe: true);

      expect(result, isA<Ok<dynamic>>());
      final session = (result as Ok).value;
      expect(session.user.username, 'emilys');
      expect(session.accessToken, 'tok-123');
      verify(() => local.saveSession(accessToken: 'tok-123', user: user)).called(1);
    });

    test('login_withInvalidCredentials_returnsUnauthorizedFailure', () async {
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenThrow(const UnauthorizedException('Invalid credentials'));

      final result = await repository.login(username: 'emilys', password: 'wrong', rememberMe: true);

      expect(result, isA<Err<dynamic>>());
      expect((result as Err).failure, isA<UnauthorizedFailure>());
    });

    test('login_withInvalidCredentials_returnsValidationFailureWithServerMessage', () async {
      // DummyJSON's real /auth/login returns HTTP 400 (not 401) for wrong
      // credentials, with body {"message": "Invalid credentials"} - verified
      // against the live API. DioClient therefore surfaces this as a
      // ValidationException, which the repository maps to ValidationFailure.
      // The login screen only ever reads `failure.message`, so this still
      // displays the correct error regardless of the specific Failure
      // subtype - covered here to document the real, verified API contract.
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenThrow(const ValidationException('Invalid credentials'));

      final result = await repository.login(username: 'emilys', password: 'wrongpass', rememberMe: true) as Err;

      expect(result.failure, isA<ValidationFailure>());
      expect(result.failure.message, 'Invalid credentials');
    });

    test('login_onNetworkFailure_returnsNetworkFailure', () async {
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenThrow(const NetworkException());

      final result = await repository.login(username: 'emilys', password: 'emilyspass', rememberMe: true);

      expect((result as Err).failure, isA<NetworkFailure>());
    });

    test('login_onMalformedResponse_returnsParsingFailure', () async {
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenThrow(const ParsingException());

      final result = await repository.login(username: 'emilys', password: 'emilyspass', rememberMe: true);

      expect((result as Err).failure, isA<ParsingFailure>());
    });

    test('login_withRememberMeFalse_returnsSessionWithoutPersistingIt', () async {
      final user = UserModel.fromJson(currentUserJson());
      when(() => remote.login(username: any(named: 'username'), password: any(named: 'password')))
          .thenAnswer((_) async => AuthResponseModel(user: user, accessToken: 'tok-123'));

      final result = await repository.login(username: 'emilys', password: 'emilyspass', rememberMe: false);

      expect(result, isA<Ok<dynamic>>());
      expect((result as Ok).value.accessToken, 'tok-123');
      verifyNever(() => local.saveSession(accessToken: any(named: 'accessToken'), user: any(named: 'user')));
    });
  });

  group('restoreSession', () {
    test('restoreSession_withMissingToken_returnsUnauthorizedFailure', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => null);

      final result = await repository.restoreSession();

      expect((result as Err).failure, isA<UnauthorizedFailure>());
      verifyNever(() => remote.getCurrentUser());
    });

    test('restoreSession_withValidToken_validatesAndReturnsSession', () async {
      final user = UserModel.fromJson(currentUserJson());
      when(() => local.getAccessToken()).thenAnswer((_) async => 'stored-token');
      when(() => remote.getCurrentUser()).thenAnswer((_) async => user);
      when(() => local.saveSession(accessToken: any(named: 'accessToken'), user: any(named: 'user')))
          .thenAnswer((_) async {});

      final result = await repository.restoreSession();

      expect(result, isA<Ok<dynamic>>());
      expect((result as Ok).value.accessToken, 'stored-token');
    });

    test('restoreSession_withInvalidStoredSession_clearsSessionAndReturnsUnauthorizedFailure', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'expired-token');
      when(() => remote.getCurrentUser()).thenThrow(const UnauthorizedException());
      when(() => local.clearSession()).thenAnswer((_) async {});

      final result = await repository.restoreSession();

      expect((result as Err).failure, isA<UnauthorizedFailure>());
      verify(() => local.clearSession()).called(1);
    });

    test('restoreSession_onNetworkErrorWithCachedUser_returnsOfflineSession', () async {
      final cachedUser = UserModel.fromJson(currentUserJson());
      when(() => local.getAccessToken()).thenAnswer((_) async => 'stored-token');
      when(() => remote.getCurrentUser()).thenThrow(const NetworkException());
      when(() => local.getCachedUser()).thenAnswer((_) async => cachedUser);

      final result = await repository.restoreSession();

      expect(result, isA<Ok<dynamic>>());
      expect((result as Ok).value.user, cachedUser);
      verifyNever(() => local.clearSession());
    });

    test('restoreSession_onNetworkErrorWithoutCachedUser_returnsNetworkFailure', () async {
      when(() => local.getAccessToken()).thenAnswer((_) async => 'stored-token');
      when(() => remote.getCurrentUser()).thenThrow(const NetworkException());
      when(() => local.getCachedUser()).thenAnswer((_) async => null);

      final result = await repository.restoreSession();

      expect((result as Err).failure, isA<NetworkFailure>());
    });
  });

  group('logout', () {
    test('logout_clearsPersistedSession', () async {
      when(() => local.clearSession()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => local.clearSession()).called(1);
    });
  });
}
