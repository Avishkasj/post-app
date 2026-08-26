import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/posts/data/models/paginated_posts_model.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  group('PaginatedPostsModel.fromJson', () {
    test('fromJson_withValidJson_returnsPostsAndMetadata', () {
      final model = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 30, skip: 10, limit: 10));

      expect(model.posts, hasLength(10));
      expect(model.total, 30);
      expect(model.skip, 10);
      expect(model.limit, 10);
    });

    test('fromJson_withEmptyPostsArray_returnsEmptyList', () {
      final model = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 0, count: 0));

      expect(model.posts, isEmpty);
      expect(model.total, 0);
    });

    test('fromJson_withMissingPostsKey_throwsParsingException', () {
      expect(() => PaginatedPostsModel.fromJson({'total': 0}), throwsA(isA<ParsingException>()));
    });

    test('fromJson_withMalformedPostInArray_throwsParsingException', () {
      final json = {
        'posts': [
          {'title': 'missing id'},
        ],
        'total': 1,
        'skip': 0,
        'limit': 10,
      };

      expect(() => PaginatedPostsModel.fromJson(json), throwsA(isA<ParsingException>()));
    });
  });

  group('PaginatedPosts.hasMore', () {
    test('hasMore_whenSkipPlusLimitLessThanTotal_returnsTrue', () {
      final model = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 30, skip: 0, limit: 10));
      expect(model.hasMore, isTrue);
    });

    test('hasMore_whenSkipPlusLimitEqualsTotal_returnsFalse', () {
      final model = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 20, skip: 10, limit: 10));
      expect(model.hasMore, isFalse);
    });

    test('hasMore_whenSkipPlusLimitExceedsTotal_returnsFalse', () {
      final model = PaginatedPostsModel.fromJson(paginatedPostsJson(total: 5, skip: 0, limit: 10, count: 5));
      expect(model.hasMore, isFalse);
    });
  });
}
