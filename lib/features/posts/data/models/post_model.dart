import '../../../../core/error/exceptions.dart';
import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
    required super.userId,
    required super.tags,
    required super.likes,
    required super.dislikes,
    required super.views,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    try {
      final reactions = json['reactions'];
      int likes = 0;
      int dislikes = 0;
      // DummyJSON has shipped `reactions` both as a plain int (older API
      // versions) and as an object `{likes, dislikes}` (current API) -
      // handle both so parsing doesn't break if the API reverts/changes.
      if (reactions is Map) {
        likes = (reactions['likes'] as num?)?.toInt() ?? 0;
        dislikes = (reactions['dislikes'] as num?)?.toInt() ?? 0;
      } else if (reactions is num) {
        likes = reactions.toInt();
      }

      return PostModel(
        id: json['id'] as int,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        userId: (json['userId'] as num?)?.toInt() ?? 0,
        tags: (json['tags'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
        likes: likes,
        dislikes: dislikes,
        views: (json['views'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      throw ParsingException('Malformed post JSON: $e');
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'userId': userId,
        'tags': tags,
        'reactions': {'likes': likes, 'dislikes': dislikes},
        'views': views,
      };
}
