import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/utils/result.dart';
import 'package:posts_app/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_app/features/posts/data/models/paginated_posts_model.dart';
import 'package:posts_app/features/posts/data/models/post_model.dart';
import 'package:posts_app/features/posts/data/repositories/posts_repository_impl.dart';

import '../../../../helpers/fixtures.dart';

class MockPostsRemoteDataSource extends Mock implements PostsRemoteDataSource {}

void main() {
  late MockPostsRemoteDataSource remote;
  late PostsRepositoryImpl repository;

  setUp(() {
    remote = MockPostsRemoteDataSource();
    repository = PostsRepositoryImpl(remote);
  });

  group('getPosts', () {
    test('getPosts_onSuccess_returnsOkWithPaginatedPosts', () async {
      final page = PaginatedPostsModel.fromJson(paginatedPostsJson());
      when(() => remote.fetchPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);

      final result = await repository.getPosts(limit: 10, skip: 0);

      expect(result, isA<Ok<dynamic>>());
      expect((result as Ok).value.posts, hasLength(10));
    });

    test('getPosts_onNetworkError_returnsNetworkFailure', () async {
      when(() => remote.fetchPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const NetworkException());

      final result = await repository.getPosts(limit: 10, skip: 0);

      expect((result as Err).failure, isA<NetworkFailure>());
    });

    test('getPosts_onServerError_returnsServerFailure', () async {
      when(() => remote.fetchPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const ServerException());

      final result = await repository.getPosts(limit: 10, skip: 0);

      expect((result as Err).failure, isA<ServerFailure>());
    });

    test('getPosts_onMalformedJson_returnsParsingFailure', () async {
      when(() => remote.fetchPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const ParsingException());

      final result = await repository.getPosts(limit: 10, skip: 0);

      expect((result as Err).failure, isA<ParsingFailure>());
    });

    test('getPosts_withEmptyResults_returnsOkWithEmptyList', () async {
      final page = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 0, count: 0));
      when(() => remote.fetchPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);

      final result = await repository.getPosts(limit: 10, skip: 0);

      expect((result as Ok).value.posts, isEmpty);
    });
  });

  group('searchPosts', () {
    test('searchPosts_onSuccess_returnsOkWithMatchingPosts', () async {
      final page = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 3, count: 3));
      when(
        () => remote.searchPosts(
          query: any(named: 'query'),
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
        ),
      ).thenAnswer((_) async => page);

      final result = await repository.searchPosts(query: 'love', limit: 10, skip: 0);

      expect((result as Ok).value.posts, hasLength(3));
    });
  });

  group('getPostById', () {
    test('getPostById_onSuccess_returnsOkWithPost', () async {
      final post = PostModel.fromJson(postJson(id: 7));
      when(() => remote.fetchPostById(any())).thenAnswer((_) async => post);

      final result = await repository.getPostById(7);

      expect((result as Ok).value.id, 7);
    });

    test('getPostById_onNotFound_returnsNotFoundFailure', () async {
      when(() => remote.fetchPostById(any())).thenThrow(const NotFoundException());

      final result = await repository.getPostById(99999);

      expect((result as Err).failure, isA<NotFoundFailure>());
    });
  });
}
