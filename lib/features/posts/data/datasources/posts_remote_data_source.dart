import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/paginated_posts_model.dart';
import '../models/post_model.dart';

abstract interface class PostsRemoteDataSource {
  Future<PaginatedPostsModel> fetchPosts({required int limit, required int skip});

  Future<PaginatedPostsModel> searchPosts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<PostModel> fetchPostById(int id);
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  const PostsRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<PaginatedPostsModel> fetchPosts({required int limit, required int skip}) async {
    final json = await _client.get(
      ApiEndpoints.posts,
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return PaginatedPostsModel.fromJson(json);
  }

  @override
  Future<PaginatedPostsModel> searchPosts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final json = await _client.get(
      ApiEndpoints.searchPosts,
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
    );
    return PaginatedPostsModel.fromJson(json);
  }

  @override
  Future<PostModel> fetchPostById(int id) async {
    final json = await _client.get(ApiEndpoints.postById(id));
    return PostModel.fromJson(json);
  }
}
