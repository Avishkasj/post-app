import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/utils/result.dart';
import 'package:posts_app/features/posts/data/models/post_model.dart';
import 'package:posts_app/features/posts/domain/repositories/posts_repository.dart';
import 'package:posts_app/features/posts/domain/usecases/get_post_detail_usecase.dart';
import 'package:posts_app/features/posts/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:posts_app/features/posts/presentation/bloc/post_detail/post_detail_event.dart';
import 'package:posts_app/features/posts/presentation/bloc/post_detail/post_detail_state.dart';

import '../../../../helpers/fixtures.dart';

class MockPostsRepository extends Mock implements PostsRepository {}

void main() {
  late MockPostsRepository repository;

  PostDetailBloc buildBloc() => PostDetailBloc(getPostDetailUseCase: GetPostDetailUseCase(repository));

  setUp(() => repository = MockPostsRepository());

  blocTest<PostDetailBloc, PostDetailState>(
    'postDetailRequested_onSuccess_emitsLoadingThenSuccessWithPost',
    setUp: () => when(() => repository.getPostById(any()))
        .thenAnswer((_) async => Ok(PostModel.fromJson(postJson(id: 3)))),
    build: buildBloc,
    act: (bloc) => bloc.add(const PostDetailRequested(3)),
    expect: () => [
      const PostDetailLoading(),
      isA<PostDetailSuccess>().having((s) => s.post.id, 'post.id', 3),
    ],
  );

  blocTest<PostDetailBloc, PostDetailState>(
    'postDetailRequested_onNotFound_emitsLoadingThenError',
    setUp: () => when(() => repository.getPostById(any()))
        .thenAnswer((_) async => const Err(NotFoundFailure('not found'))),
    build: buildBloc,
    act: (bloc) => bloc.add(const PostDetailRequested(99999)),
    expect: () => [
      const PostDetailLoading(),
      isA<PostDetailError>().having((s) => s.failure, 'failure', isA<NotFoundFailure>()),
    ],
  );
}
