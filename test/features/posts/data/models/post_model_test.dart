import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/posts/data/models/post_model.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  group('PostModel.fromJson', () {
    test('fromJson_withValidJson_returnsPostModel', () {
      final model = PostModel.fromJson(postJson(id: 5, title: 'Hello world', likes: 20, dislikes: 3));

      expect(model.id, 5);
      expect(model.title, 'Hello world');
      expect(model.likes, 20);
      expect(model.dislikes, 3);
      expect(model.tags, ['tech', 'flutter']);
    });

    test('fromJson_withReactionsAsPlainInt_treatsAsLikes', () {
      final json = postJson()..['reactions'] = 42;

      final model = PostModel.fromJson(json);

      expect(model.likes, 42);
      expect(model.dislikes, 0);
    });

    test('fromJson_withMissingOptionalFields_fillsDefaults', () {
      final model = PostModel.fromJson({'id': 1, 'title': 'T'});

      expect(model.body, '');
      expect(model.tags, isEmpty);
      expect(model.likes, 0);
      expect(model.userId, 0);
    });

    test('fromJson_withMissingId_throwsParsingException', () {
      expect(() => PostModel.fromJson({'title': 'T'}), throwsA(isA<ParsingException>()));
    });

    test('toJson_thenFromJson_roundTripsEqualPost', () {
      final original = PostModel.fromJson(postJson());
      final roundTripped = PostModel.fromJson(original.toJson());

      expect(roundTripped, original);
    });
  });
}
