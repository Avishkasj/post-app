import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

/// API-specific authentication operations. Contains no business rules and
/// no persistence - it only knows how to talk to the DummyJSON endpoints
/// and parse their responses into models.
abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String username,
    required String password,
  });

  Future<UserModel> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);

  final DioClient _client;

  /// DummyJSON tokens are short-lived by default; 30 minutes gives a
  /// comfortable session length for demo/testing purposes without the
  /// token expiring mid-session.
  static const int _expiresInMins = 30;

  @override
  Future<AuthResponseModel> login({
    required String username,
    required String password,
  }) async {
    final json = await _client.post(
      ApiEndpoints.login,
      data: {
        'username': username,
        'password': password,
        'expiresInMins': _expiresInMins,
      },
    );
    return AuthResponseModel.fromJson(json);
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final json = await _client.get(ApiEndpoints.me);
    return UserModel.fromJson(json);
  }
}
