import '../../../../core/utils/result.dart';
import '../entities/paginated_posts.dart';
import '../repositories/posts_repository.dart';

/// Fetches a page of the unfiltered post feed (`GET /posts`).
class GetPostsUseCase {
  const GetPostsUseCase(this._repository);

  final PostsRepository _repository;

  Future<Result<PaginatedPosts>> call({required int limit, required int skip}) {
    return _repository.getPosts(limit: limit, skip: skip);
  }
}
