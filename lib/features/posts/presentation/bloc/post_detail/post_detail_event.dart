import 'package:equatable/equatable.dart';

sealed class PostDetailEvent extends Equatable {
  const PostDetailEvent();

  @override
  List<Object?> get props => [];
}

class PostDetailRequested extends PostDetailEvent {
  const PostDetailRequested(this.postId);

  final int postId;

  @override
  List<Object?> get props => [postId];
}
