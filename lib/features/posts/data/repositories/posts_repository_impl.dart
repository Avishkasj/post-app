import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/paginated_posts.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/posts_repository.dart';
import '../datasources/posts_remote_data_source.dart';

class PostsRepositoryImpl implements PostsRepository {
  const PostsRepositoryImpl(this._remote);

  final PostsRemoteDataSource _remote;

  @override
  Future<Result<PaginatedPosts>> getPosts({required int limit, required int skip}) async {
    try {
      final result = await _remote.fetchPosts(limit: limit, skip: skip);
      return Ok(result);
    } on AppException catch (e) {
      return Err(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<PaginatedPosts>> searchPosts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    try {
      final result = await _remote.searchPosts(query: query, limit: limit, skip: skip);
      return Ok(result);
    } on AppException catch (e) {
      return Err(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<Post>> getPostById(int id) async {
    try {
      final result = await _remote.fetchPostById(id);
      return Ok(result);
    } on AppException catch (e) {
      return Err(mapExceptionToFailure(e));
    }
  }
}
