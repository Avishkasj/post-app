import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/post.dart';

enum PostsStatus { initial, loading, success, empty, failure }

class PostsState extends Equatable {
  const PostsState({
    this.status = PostsStatus.initial,
    this.posts = const [],
    this.query = '',
    this.skip = 0,
    this.limit = 10,
    this.total = 0,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failure,
    this.transientFailure,
  });

  /// Overall status of the *primary* load (initial load or a new search).
  final PostsStatus status;

  final List<Post> posts;

  /// Empty string means "browsing all posts"; non-empty means the list
  /// reflects `GET /posts/search?q=...` results.
  final String query;

  final int skip;
  final int limit;
  final int total;
  final bool hasReachedMax;

  /// True while fetching the next page (appending to [posts]).
  final bool isLoadingMore;

  /// True while a pull-to-refresh fetch is in flight.
  final bool isRefreshing;

  /// Populated only when [status] is [PostsStatus.failure] - i.e. there is
  /// no usable data to show, so the UI should render a full error state.
  final Failure? failure;

  /// A failure that occurred during pagination or refresh, while [posts]
  /// already holds valid data. The UI should surface this transiently
  /// (e.g. a snackbar) without discarding [posts].
  final Failure? transientFailure;

  bool get isSearching => query.isNotEmpty;

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? posts,
    String? query,
    int? skip,
    int? limit,
    int? total,
    bool? hasReachedMax,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? failure,
    bool clearFailure = false,
    Failure? transientFailure,
    bool clearTransientFailure = false,
  }) {
    return PostsState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      query: query ?? this.query,
      skip: skip ?? this.skip,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failure: clearFailure ? null : (failure ?? this.failure),
      transientFailure: clearTransientFailure ? null : (transientFailure ?? this.transientFailure),
    );
  }

  @override
  List<Object?> get props => [
        status,
        posts,
        query,
        skip,
        limit,
        total,
        hasReachedMax,
        isLoadingMore,
        isRefreshing,
        failure,
        transientFailure,
      ];
}
