import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/utils/result.dart';
import 'package:posts_app/features/posts/data/models/paginated_posts_model.dart';
import 'package:posts_app/features/posts/domain/entities/paginated_posts.dart';
import 'package:posts_app/features/posts/domain/repositories/posts_repository.dart';
import 'package:posts_app/features/posts/domain/usecases/get_posts_usecase.dart';
import 'package:posts_app/features/posts/domain/usecases/search_posts_usecase.dart';
import 'package:posts_app/features/posts/presentation/bloc/posts_bloc.dart';
import 'package:posts_app/features/posts/presentation/bloc/posts_event.dart';
import 'package:posts_app/features/posts/presentation/bloc/posts_state.dart';

import '../../../../helpers/fixtures.dart';

class MockPostsRepository extends Mock implements PostsRepository {}

void main() {
  late MockPostsRepository repository;

  PostsBloc buildBloc({int debounceMs = 20}) {
    return PostsBloc(
      getPostsUseCase: GetPostsUseCase(repository),
      searchPostsUseCase: SearchPostsUseCase(repository),
      paginationLimit: 10,
      searchDebounceMs: debounceMs,
    );
  }

  PaginatedPosts page({int total = 30, int skip = 0, int limit = 10, int? count}) =>
      PaginatedPostsModel.fromJson(paginatedPostsJson(total: total, skip: skip, limit: limit, count: count));

  setUp(() {
    repository = MockPostsRepository();
  });

  group('initial load', () {
    blocTest<PostsBloc, PostsState>(
      'postsInitialRequested_onSuccess_emitsLoadingThenSuccessWithPosts',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => Ok(page())),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsInitialRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.status == PostsStatus.loading),
        predicate<PostsState>((s) => s.status == PostsStatus.success && s.posts.length == 10 && !s.hasReachedMax),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'postsInitialRequested_onFailure_emitsLoadingThenFailureAndKeepsFailureMessage',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => const Err(NetworkFailure('offline'))),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsInitialRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.status == PostsStatus.loading),
        predicate<PostsState>((s) => s.status == PostsStatus.failure && s.failure is NetworkFailure),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'postsInitialRequested_withNoResults_emitsEmptyStatus',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => Ok(page(total: 0, count: 0))),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsInitialRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.status == PostsStatus.loading),
        predicate<PostsState>((s) => s.status == PostsStatus.empty && s.posts.isEmpty),
      ],
    );
  });

  group('search + debounce', () {
    blocTest<PostsBloc, PostsState>(
      'searchQueryChanged_withRapidKeystrokes_onlyFetchesForFinalQueryAfterDebounce',
      setUp: () {
        when(() => repository.searchPosts(query: 'love', limit: any(named: 'limit'), skip: any(named: 'skip')))
            .thenAnswer((_) async => Ok(page(total: 2, count: 2)));
      },
      build: () => buildBloc(debounceMs: 20),
      act: (bloc) {
        bloc.add(const PostsSearchQueryChanged('l'));
        bloc.add(const PostsSearchQueryChanged('lo'));
        bloc.add(const PostsSearchQueryChanged('love'));
      },
      wait: const Duration(milliseconds: 60),
      expect: () => [
        predicate<PostsState>((s) => s.status == PostsStatus.loading && s.query == 'love'),
        predicate<PostsState>((s) => s.status == PostsStatus.success && s.posts.length == 2),
      ],
      verify: (_) {
        verify(() => repository.searchPosts(query: 'love', limit: 10, skip: 0)).called(1);
        verifyNever(() => repository.searchPosts(query: 'l', limit: any(named: 'limit'), skip: any(named: 'skip')));
        verifyNever(() => repository.searchPosts(query: 'lo', limit: any(named: 'limit'), skip: any(named: 'skip')));
      },
    );

    blocTest<PostsBloc, PostsState>(
      'searchQueryChanged_withNoMatches_emitsEmptyNotFailure',
      setUp: () => when(() => repository.searchPosts(query: any(named: 'query'), limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => Ok(page(total: 0, count: 0))),
      build: () => buildBloc(debounceMs: 5),
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('zzznotfound')),
      wait: const Duration(milliseconds: 30),
      expect: () => [
        predicate<PostsState>((s) => s.status == PostsStatus.loading),
        predicate<PostsState>((s) => s.status == PostsStatus.empty),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'searchQueryChanged_withEmptyQuery_fallsBackToBrowseAllPosts',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => Ok(page())),
      build: () => buildBloc(debounceMs: 5),
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('')),
      wait: const Duration(milliseconds: 30),
      verify: (_) => verify(() => repository.getPosts(limit: 10, skip: 0)).called(1),
    );
  });

  group('pagination', () {
    blocTest<PostsBloc, PostsState>(
      'nextPageRequested_appendsNextPageToExistingPosts',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: 10))
          .thenAnswer((_) async => Ok(page(total: 30, skip: 10))),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: page().posts,
        skip: 0,
        limit: 10,
        total: 30,
        hasReachedMax: false,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.isLoadingMore),
        predicate<PostsState>((s) => !s.isLoadingMore && s.posts.length == 20 && s.skip == 10 && !s.hasReachedMax),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'nextPageRequested_whenAlreadyAtMax_emitsNothing',
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: page().posts,
        skip: 20,
        limit: 10,
        total: 30,
        hasReachedMax: true,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => <PostsState>[],
      verify: (_) => verifyNever(() => repository.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip'))),
    );

    blocTest<PostsBloc, PostsState>(
      'nextPageRequested_whenAlreadyLoadingMore_ignoresDuplicateRequest',
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: page().posts,
        skip: 0,
        limit: 10,
        total: 30,
        isLoadingMore: true,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => <PostsState>[],
      verify: (_) => verifyNever(() => repository.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip'))),
    );

    blocTest<PostsBloc, PostsState>(
      'nextPageRequested_onFailure_keepsExistingPostsAndSetsTransientFailure',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: 10))
          .thenAnswer((_) async => const Err(ServerFailure('boom'))),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: page().posts,
        skip: 0,
        limit: 10,
        total: 30,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.isLoadingMore),
        predicate<PostsState>(
          (s) => !s.isLoadingMore && s.posts.length == 10 && s.transientFailure is ServerFailure,
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'nextPageRequested_whileSearching_callsSearchPostsWithIncrementedSkip',
      setUp: () => when(() => repository.searchPosts(query: 'love', limit: any(named: 'limit'), skip: 10))
          .thenAnswer((_) async => Ok(page(total: 20, skip: 10))),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: page(total: 20).posts,
        query: 'love',
        skip: 0,
        limit: 10,
        total: 20,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.isLoadingMore),
        predicate<PostsState>((s) => s.posts.length == 20 && s.hasReachedMax),
      ],
      verify: (_) => verify(() => repository.searchPosts(query: 'love', limit: 10, skip: 10)).called(1),
    );
  });

  group('refresh', () {
    blocTest<PostsBloc, PostsState>(
      'refreshRequested_onSuccess_replacesPostsAndResetsPagination',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: 0))
          .thenAnswer((_) async => Ok(page(total: 15, count: 10))),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: page(total: 30, skip: 20).posts,
        skip: 20,
        limit: 10,
        total: 30,
        hasReachedMax: true,
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.isRefreshing),
        predicate<PostsState>((s) => !s.isRefreshing && s.posts.length == 10 && s.skip == 0 && !s.hasReachedMax),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'refreshRequested_onFailure_keepsExistingPostsAndSetsTransientFailure',
      setUp: () => when(() => repository.getPosts(limit: any(named: 'limit'), skip: 0))
          .thenAnswer((_) async => const Err(NetworkFailure())),
      build: buildBloc,
      seed: () => PostsState(status: PostsStatus.success, posts: page().posts, skip: 0, limit: 10, total: 30),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      expect: () => [
        predicate<PostsState>((s) => s.isRefreshing),
        predicate<PostsState>((s) => !s.isRefreshing && s.posts.length == 10 && s.transientFailure is NetworkFailure),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'refreshRequested_preservesCurrentSearchQuery',
      setUp: () => when(() => repository.searchPosts(query: 'love', limit: any(named: 'limit'), skip: 0))
          .thenAnswer((_) async => Ok(page(total: 2, count: 2))),
      build: buildBloc,
      seed: () => PostsState(status: PostsStatus.success, posts: page(total: 2, count: 2).posts, query: 'love', skip: 0, limit: 10, total: 2),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      verify: (_) => verify(() => repository.searchPosts(query: 'love', limit: 10, skip: 0)).called(1),
    );
  });

  group('race safety', () {
    test('newerSearchSupersedesSlowerInFlightRequest_staleResponseIsIgnored', () async {
      final slowCompleter = Completer<Result<PaginatedPosts>>();
      when(() => repository.searchPosts(query: 'slow', limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) => slowCompleter.future);
      when(() => repository.searchPosts(query: 'fast', limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => Ok(page(total: 1, count: 1)));

      final bloc = buildBloc(debounceMs: 0);
      final states = <PostsState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const PostsSearchQueryChanged('slow'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const PostsSearchQueryChanged('fast'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // The slow request resolves *after* the fast one has already
      // completed - it must be discarded rather than overwriting state.
      slowCompleter.complete(Ok(page(total: 99, count: 5)));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state.query, 'fast');
      expect(bloc.state.posts, hasLength(1));

      await sub.cancel();
      await bloc.close();
    });
  });
}
