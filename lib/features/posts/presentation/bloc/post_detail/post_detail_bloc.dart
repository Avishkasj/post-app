import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/result.dart';
import '../../../domain/usecases/get_post_detail_usecase.dart';
import 'post_detail_event.dart';
import 'post_detail_state.dart';

/// Kept separate from [PostsBloc] because a post detail screen is a
/// self-contained "load one thing" concern with its own lifecycle - tying
/// it to the list Bloc would force every detail-screen open/close to
/// interact with pagination/search state for no reason.
class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  PostDetailBloc({required GetPostDetailUseCase getPostDetailUseCase})
      : _getPostDetail = getPostDetailUseCase,
        super(const PostDetailInitial()) {
    on<PostDetailRequested>(_onRequested);
  }

  final GetPostDetailUseCase _getPostDetail;

  Future<void> _onRequested(PostDetailRequested event, Emitter<PostDetailState> emit) async {
    emit(const PostDetailLoading());
    final result = await _getPostDetail(event.postId);
    switch (result) {
      case Ok(:final value):
        emit(PostDetailSuccess(value));
      case Err(:final failure):
        emit(PostDetailError(failure));
    }
  }
}
