import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/result.dart';
import '../../domain/usecases/get_posts_usecase.dart';
import '../../domain/usecases/search_posts_usecase.dart';
import 'posts_event.dart';
import 'posts_state.dart';

/// Drives the dashboard's post feed: initial load, debounced backend
/// search, backend pagination, and pull-to-refresh - all against the same
/// underlying "current query" concept (an empty query means "browse all
/// posts", matching how `GET /posts` vs `GET /posts/search` are chosen).
///
/// Race-safety: every entry point that performs a "primary" fetch (initial
/// load, a resolved search, refresh, or load-more) is stamped with a
/// monotonically increasing [_requestId]. If a newer request starts before
/// an older one's response arrives, the older response is discarded
/// on arrival instead of clobbering fresher state - this is what lets
/// search debouncing safely "cancel" in-flight requests without needing
/// Dio cancellation tokens.
class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc({
    required GetPostsUseCase getPostsUseCase,
    required SearchPostsUseCase searchPostsUseCase,
    required int paginationLimit,
    required int searchDebounceMs,
  })  : _getPosts = getPostsUseCase,
        _searchPosts = searchPostsUseCase,
        _debounce = Duration(milliseconds: searchDebounceMs),
        super(PostsState(limit: paginationLimit)) {
    on<PostsInitialRequested>(_onInitialRequested);
    on<PostsSearchQueryChanged>(_onSearchQueryChanged);
    on<PostsNextPageRequested>(_onNextPageRequested);
    on<PostsRefreshRequested>(_onRefreshRequested);
  }

  final GetPostsUseCase _getPosts;
  final SearchPostsUseCase _searchPosts;
  final Duration _debounce;

  int _requestId = 0;

  Future<void> _onInitialRequested(PostsInitialRequested event, Emitter<PostsState> emit) async {
    final id = ++_requestId;
    await _fetchFirstPage(emit, query: '', requestId: id);
  }

  Future<void> _onSearchQueryChanged(PostsSearchQueryChanged event, Emitter<PostsState> emit) async {
    final id = ++_requestId;
    final query = event.query.trim();

    await Future.delayed(_debounce);
    if (id != _requestId) return; // a newer keystroke has already superseded this one

    await _fetchFirstPage(emit, query: query, requestId: id);
  }

  Future<void> _onNextPageRequested(PostsNextPageRequested event, Emitter<PostsState> emit) async {
    // Guards evaluated synchronously (before any `await`) so two rapid
    // `PostsNextPageRequested` events cannot both slip past this check.
    if (state.status != PostsStatus.success || state.isLoadingMore || state.hasReachedMax) {
      return;
    }

    final id = ++_requestId;
    final query = state.query;
    final nextSkip = state.skip + state.limit;

    emit(state.copyWith(isLoadingMore: true, clearTransientFailure: true));

    final result = query.isEmpty
        ? await _getPosts(limit: state.limit, skip: nextSkip)
        : await _searchPosts(query: query, limit: state.limit, skip: nextSkip);

    if (id != _requestId) return;

    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            posts: [...state.posts, ...value.posts],
            skip: value.skip,
            total: value.total,
            hasReachedMax: !value.hasMore,
            isLoadingMore: false,
          ),
        );
      case Err(:final failure):
        // Keep the already-loaded posts on screen; only surface the error.
        emit(state.copyWith(isLoadingMore: false, transientFailure: failure));
    }
  }

  Future<void> _onRefreshRequested(PostsRefreshRequested event, Emitter<PostsState> emit) async {
    final id = ++_requestId;
    final query = state.query;

    emit(state.copyWith(isRefreshing: true, clearTransientFailure: true));

    final result = query.isEmpty
        ? await _getPosts(limit: state.limit, skip: 0)
        : await _searchPosts(query: query, limit: state.limit, skip: 0);

    if (id != _requestId) return;

    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: value.posts.isEmpty ? PostsStatus.empty : PostsStatus.success,
            posts: value.posts,
            skip: value.skip,
            total: value.total,
            hasReachedMax: !value.hasMore,
            isRefreshing: false,
            isLoadingMore: false,
          ),
        );
      case Err(:final failure):
        // A failed refresh must not wipe out posts already on screen.
        emit(state.copyWith(isRefreshing: false, transientFailure: failure));
    }
  }

  Future<void> _fetchFirstPage(
    Emitter<PostsState> emit, {
    required String query,
    required int requestId,
  }) async {
    emit(
      state.copyWith(
        status: PostsStatus.loading,
        query: query,
        isLoadingMore: false,
        isRefreshing: false,
        clearFailure: true,
        clearTransientFailure: true,
      ),
    );

    final result = query.isEmpty
        ? await _getPosts(limit: state.limit, skip: 0)
        : await _searchPosts(query: query, limit: state.limit, skip: 0);

    if (requestId != _requestId) return;

    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: value.posts.isEmpty ? PostsStatus.empty : PostsStatus.success,
            posts: value.posts,
            skip: value.skip,
            total: value.total,
            hasReachedMax: !value.hasMore,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: PostsStatus.failure,
            posts: const [],
            failure: failure,
          ),
        );
    }
  }
}
