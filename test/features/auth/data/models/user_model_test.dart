import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/auth/data/models/user_model.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  group('UserModel.fromJson', () {
    test('fromJson_withValidJson_returnsUserModel', () {
      final model = UserModel.fromJson(currentUserJson(id: 7, username: 'michaelw'));

      expect(model.id, 7);
      expect(model.username, 'michaelw');
      expect(model.email, 'michaelw@example.com');
      expect(model.firstName, 'Emily');
      expect(model.lastName, 'Johnson');
    });

    test('fromJson_withMissingOptionalFields_fillsDefaults', () {
      final model = UserModel.fromJson({'id': 1, 'username': 'emilys'});

      expect(model.id, 1);
      expect(model.username, 'emilys');
      expect(model.email, '');
      expect(model.firstName, '');
      expect(model.lastName, '');
      expect(model.image, isNull);
    });

    test('fromJson_withMissingRequiredId_throwsParsingException', () {
      expect(
        () => UserModel.fromJson({'username': 'emilys'}),
        throwsA(isA<ParsingException>()),
      );
    });

    test('fromJson_withWrongTypeForId_throwsParsingException', () {
      expect(
        () => UserModel.fromJson({'id': 'not-a-number', 'username': 'emilys'}),
        throwsA(isA<ParsingException>()),
      );
    });

    test('toJson_thenFromJson_roundTripsEqualUser', () {
      final original = UserModel.fromJson(currentUserJson());
      final roundTripped = UserModel.fromJson(original.toJson());

      expect(roundTripped, original);
    });
  });

  group('User.initials', () {
    test('initials_withFirstAndLastName_returnsBothLetters', () {
      final model = UserModel.fromJson(currentUserJson());
      expect(model.initials, 'EJ');
    });

    test('initials_withNoNames_fallsBackToUsername', () {
      final model = UserModel.fromJson({
        'id': 1,
        'username': 'emilys',
        'firstName': '',
        'lastName': '',
      });
      expect(model.initials, 'E');
    });
  });
}
