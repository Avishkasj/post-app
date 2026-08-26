import 'package:equatable/equatable.dart';

import '../../../../../core/error/failures.dart';
import '../../../domain/entities/post.dart';

sealed class PostDetailState extends Equatable {
  const PostDetailState();

  @override
  List<Object?> get props => [];
}

class PostDetailInitial extends PostDetailState {
  const PostDetailInitial();
}

class PostDetailLoading extends PostDetailState {
  const PostDetailLoading();
}

class PostDetailSuccess extends PostDetailState {
  const PostDetailSuccess(this.post);

  final Post post;

  @override
  List<Object?> get props => [post];
}

class PostDetailError extends PostDetailState {
  const PostDetailError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
