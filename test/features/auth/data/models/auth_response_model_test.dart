import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/auth/data/models/auth_response_model.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  group('AuthResponseModel.fromJson', () {
    test('fromJson_withAccessTokenField_returnsModelWithToken', () {
      final model = AuthResponseModel.fromJson(loginResponseJson(accessToken: 'abc123'));

      expect(model.accessToken, 'abc123');
      expect(model.user.username, 'emilys');
    });

    test('fromJson_withLegacyTokenField_returnsModelWithToken', () {
      final json = loginResponseJson()..remove('accessToken');
      json['token'] = 'legacy-token';

      final model = AuthResponseModel.fromJson(json);

      expect(model.accessToken, 'legacy-token');
    });

    test('fromJson_withoutAnyTokenField_throwsParsingException', () {
      final json = loginResponseJson()..remove('accessToken');

      expect(() => AuthResponseModel.fromJson(json), throwsA(isA<ParsingException>()));
    });

    test('fromJson_withMalformedJson_throwsParsingException', () {
      expect(
        () => AuthResponseModel.fromJson({'accessToken': 'abc123'}),
        throwsA(isA<ParsingException>()),
      );
    });
  });
}
