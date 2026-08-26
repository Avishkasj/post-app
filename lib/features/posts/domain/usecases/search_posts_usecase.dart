import '../../../../core/utils/result.dart';
import '../entities/paginated_posts.dart';
import '../repositories/posts_repository.dart';

/// Fetches a page of search results (`GET /posts/search`).
class SearchPostsUseCase {
  const SearchPostsUseCase(this._repository);

  final PostsRepository _repository;

  Future<Result<PaginatedPosts>> call({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _repository.searchPosts(query: query, limit: limit, skip: skip);
  }
}
