import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/storage/local_storage.dart';
import 'package:posts_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:posts_app/features/auth/data/models/user_model.dart';

import '../../../../helpers/fixtures.dart';

class MockLocalStorage extends Mock implements LocalStorage {}

void main() {
  late MockLocalStorage storage;
  late AuthLocalDataSourceImpl dataSource;

  setUp(() {
    storage = MockLocalStorage();
    dataSource = AuthLocalDataSourceImpl(storage);
  });

  group('saveSession', () {
    test('saveSession_writesTokenAndUserToStorage', () async {
      when(() => storage.setString(any(), any())).thenAnswer((_) async {});
      final user = UserModel.fromJson(currentUserJson());

      await dataSource.saveSession(accessToken: 'tok-1', user: user);

      verify(() => storage.setString('auth.access_token', 'tok-1')).called(1);
      verify(() => storage.setString('auth.cached_user', any())).called(1);
    });
  });

  group('getAccessToken', () {
    test('getAccessToken_whenTokenStored_returnsToken', () async {
      when(() => storage.getString('auth.access_token')).thenAnswer((_) async => 'stored-token');

      final result = await dataSource.getAccessToken();

      expect(result, 'stored-token');
    });

    test('getAccessToken_whenNoTokenStored_returnsNull', () async {
      when(() => storage.getString('auth.access_token')).thenAnswer((_) async => null);

      final result = await dataSource.getAccessToken();

      expect(result, isNull);
    });
  });

  group('getCachedUser', () {
    test('getCachedUser_whenValidJsonStored_returnsUser', () async {
      final user = UserModel.fromJson(currentUserJson(username: 'michaelw'));
      when(() => storage.getString('auth.cached_user')).thenAnswer((_) async => jsonEncode(user.toJson()));

      final result = await dataSource.getCachedUser();

      expect(result?.username, 'michaelw');
    });

    test('getCachedUser_whenNothingStored_returnsNull', () async {
      when(() => storage.getString('auth.cached_user')).thenAnswer((_) async => null);

      final result = await dataSource.getCachedUser();

      expect(result, isNull);
    });

    test('getCachedUser_whenStoredDataIsCorrupted_throwsCacheException', () async {
      when(() => storage.getString('auth.cached_user')).thenAnswer((_) async => 'not-valid-json{{{');

      expect(() => dataSource.getCachedUser(), throwsA(isA<CacheException>()));
    });
  });

  group('clearSession', () {
    test('clearSession_removesTokenAndUserFromStorage', () async {
      when(() => storage.remove(any())).thenAnswer((_) async {});

      await dataSource.clearSession();

      verify(() => storage.remove('auth.access_token')).called(1);
      verify(() => storage.remove('auth.cached_user')).called(1);
    });
  });
}
