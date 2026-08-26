import 'package:equatable/equatable.dart';

class Post extends Equatable {
  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.tags,
    required this.likes,
    required this.dislikes,
    required this.views,
  });

  final int id;
  final String title;
  final String body;
  final int userId;
  final List<String> tags;
  final int likes;
  final int dislikes;
  final int views;

  @override
  List<Object?> get props => [id, title, body, userId, tags, likes, dislikes, views];
}
