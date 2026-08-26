import '../../../../core/utils/result.dart';
import '../entities/post.dart';
import '../repositories/posts_repository.dart';

/// Fetches a single post (`GET /posts/{id}`).
class GetPostDetailUseCase {
  const GetPostDetailUseCase(this._repository);

  final PostsRepository _repository;

  Future<Result<Post>> call(int id) => _repository.getPostById(id);
}
