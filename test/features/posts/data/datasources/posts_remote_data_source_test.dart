import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/constants/api_endpoints.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/network/dio_client.dart';
import 'package:posts_app/features/posts/data/datasources/posts_remote_data_source.dart';

import '../../../../helpers/fixtures.dart';

class MockDioClient extends Mock implements DioClient {}

void main() {
  late MockDioClient dioClient;
  late PostsRemoteDataSourceImpl dataSource;

  setUp(() {
    dioClient = MockDioClient();
    dataSource = PostsRemoteDataSourceImpl(dioClient);
  });

  group('fetchPosts', () {
    test('fetchPosts_callsPostsEndpointWithLimitAndSkip', () async {
      when(() => dioClient.get(any(), queryParameters: any(named: 'queryParameters')))
          .thenAnswer((_) async => paginatedPostsJson(limit: 10, skip: 0));

      final result = await dataSource.fetchPosts(limit: 10, skip: 0);

      expect(result.posts, hasLength(10));
      verify(() => dioClient.get(ApiEndpoints.posts, queryParameters: {'limit': 10, 'skip': 0})).called(1);
    });

    test('fetchPosts_onServerError_rethrows', () async {
      when(() => dioClient.get(any(), queryParameters: any(named: 'queryParameters')))
          .thenThrow(const ServerException());

      expect(() => dataSource.fetchPosts(limit: 10, skip: 0), throwsA(isA<ServerException>()));
    });
  });

  group('searchPosts', () {
    test('searchPosts_callsSearchEndpointWithQueryLimitAndSkip', () async {
      when(() => dioClient.get(any(), queryParameters: any(named: 'queryParameters')))
          .thenAnswer((_) async => paginatedPostsJson(limit: 10, skip: 0));

      await dataSource.searchPosts(query: 'love', limit: 10, skip: 0);

      verify(
        () => dioClient.get(ApiEndpoints.searchPosts, queryParameters: {'q': 'love', 'limit': 10, 'skip': 0}),
      ).called(1);
    });

    test('searchPosts_withNoMatches_returnsEmptyPostsList', () async {
      when(() => dioClient.get(any(), queryParameters: any(named: 'queryParameters')))
          .thenAnswer((_) async => paginatedPostsJson(total: 0, count: 0));

      final result = await dataSource.searchPosts(query: 'zzz-no-match', limit: 10, skip: 0);

      expect(result.posts, isEmpty);
    });
  });

  group('fetchPostById', () {
    test('fetchPostById_callsPostByIdEndpoint', () async {
      when(() => dioClient.get(any())).thenAnswer((_) async => postJson(id: 42));

      final result = await dataSource.fetchPostById(42);

      expect(result.id, 42);
      verify(() => dioClient.get(ApiEndpoints.postById(42))).called(1);
    });

    test('fetchPostById_onNotFound_rethrows', () async {
      when(() => dioClient.get(any())).thenThrow(const NotFoundException());

      expect(() => dataSource.fetchPostById(9999), throwsA(isA<NotFoundException>()));
    });
  });
}
