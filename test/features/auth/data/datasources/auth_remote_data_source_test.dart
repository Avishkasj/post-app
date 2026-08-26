import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/constants/api_endpoints.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/network/dio_client.dart';
import 'package:posts_app/features/auth/data/datasources/auth_remote_data_source.dart';

import '../../../../helpers/fixtures.dart';

class MockDioClient extends Mock implements DioClient {}

void main() {
  late MockDioClient dioClient;
  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    dioClient = MockDioClient();
    dataSource = AuthRemoteDataSourceImpl(dioClient);
  });

  group('login', () {
    test('login_withValidCredentials_postsToLoginEndpointAndReturnsModel', () async {
      when(() => dioClient.post(any(), data: any(named: 'data')))
          .thenAnswer((_) async => loginResponseJson(username: 'emilys'));

      final result = await dataSource.login(username: 'emilys', password: 'emilyspass');

      expect(result.user.username, 'emilys');
      expect(result.accessToken, isNotEmpty);

      final captured = verify(() => dioClient.post(ApiEndpoints.login, data: captureAny(named: 'data')))
          .captured
          .single as Map<String, dynamic>;
      expect(captured['username'], 'emilys');
      expect(captured['password'], 'emilyspass');
      expect(captured['expiresInMins'], isA<int>());
    });

    test('login_onUnauthorizedException_rethrowsWithoutCatching', () async {
      when(() => dioClient.post(any(), data: any(named: 'data')))
          .thenThrow(const UnauthorizedException('Invalid credentials'));

      expect(
        () => dataSource.login(username: 'emilys', password: 'wrong'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('login_onNetworkException_rethrowsWithoutCatching', () async {
      when(() => dioClient.post(any(), data: any(named: 'data'))).thenThrow(const NetworkException());

      expect(
        () => dataSource.login(username: 'emilys', password: 'emilyspass'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('login_withMalformedResponse_throwsParsingException', () async {
      when(() => dioClient.post(any(), data: any(named: 'data'))).thenAnswer((_) async => {'foo': 'bar'});

      expect(
        () => dataSource.login(username: 'emilys', password: 'emilyspass'),
        throwsA(isA<ParsingException>()),
      );
    });
  });

  group('getCurrentUser', () {
    test('getCurrentUser_withValidToken_getsMeEndpointAndReturnsUser', () async {
      when(() => dioClient.get(any())).thenAnswer((_) async => currentUserJson());

      final result = await dataSource.getCurrentUser();

      expect(result.username, 'emilys');
      verify(() => dioClient.get(ApiEndpoints.me)).called(1);
    });

    test('getCurrentUser_onUnauthorizedException_rethrows', () async {
      when(() => dioClient.get(any())).thenThrow(const UnauthorizedException());

      expect(() => dataSource.getCurrentUser(), throwsA(isA<UnauthorizedException>()));
    });
  });
}
