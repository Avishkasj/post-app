import '../../../../core/error/exceptions.dart';
import 'user_model.dart';

/// Data-layer representation of the payload returned by
/// `POST /auth/login`, which is the user's fields plus token fields
/// flattened into a single JSON object.
class AuthResponseModel {
  const AuthResponseModel({required this.user, required this.accessToken});

  final UserModel user;
  final String accessToken;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    try {
      // DummyJSON returns the token as `accessToken` (current API) or
      // `token` (legacy API) depending on version - accept either so this
      // keeps working regardless of which is live.
      final token = json['accessToken'] as String? ?? json['token'] as String?;
      if (token == null || token.isEmpty) {
        throw ParsingException('Login response did not include an access token.');
      }
      return AuthResponseModel(user: UserModel.fromJson(json), accessToken: token);
    } on ParsingException {
      rethrow;
    } catch (e) {
      throw ParsingException('Malformed login response: $e');
    }
  }
}
