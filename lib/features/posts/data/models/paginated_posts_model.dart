import '../../../../core/error/exceptions.dart';
import '../../domain/entities/paginated_posts.dart';
import 'post_model.dart';

class PaginatedPostsModel extends PaginatedPosts {
  const PaginatedPostsModel({
    required super.posts,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory PaginatedPostsModel.fromJson(Map<String, dynamic> json) {
    try {
      final postsJson = json['posts'] as List<dynamic>?;
      if (postsJson == null) {
        throw ParsingException('Expected a "posts" array in the response.');
      }
      return PaginatedPostsModel(
        posts: postsJson.map((e) => PostModel.fromJson(e as Map<String, dynamic>)).toList(),
        total: (json['total'] as num?)?.toInt() ?? postsJson.length,
        skip: (json['skip'] as num?)?.toInt() ?? 0,
        limit: (json['limit'] as num?)?.toInt() ?? postsJson.length,
      );
    } on ParsingException {
      rethrow;
    } catch (e) {
      throw ParsingException('Malformed paginated posts JSON: $e');
    }
  }
}
