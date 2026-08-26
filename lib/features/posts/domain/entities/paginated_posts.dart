import 'package:equatable/equatable.dart';

import 'post.dart';

/// A single page of posts plus the pagination metadata needed to compute
/// whether more pages remain (`skip + limit >= total`).
class PaginatedPosts extends Equatable {
  const PaginatedPosts({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Post> posts;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => (skip + limit) < total;

  @override
  List<Object?> get props => [posts, total, skip, limit];
}
