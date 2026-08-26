import '../../../../core/utils/result.dart';
import '../entities/paginated_posts.dart';
import '../entities/post.dart';

abstract interface class PostsRepository {
  Future<Result<PaginatedPosts>> getPosts({required int limit, required int skip});

  Future<Result<PaginatedPosts>> searchPosts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<Result<Post>> getPostById(int id);
}
