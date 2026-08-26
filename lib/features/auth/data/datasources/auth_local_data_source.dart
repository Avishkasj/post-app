import 'dart:convert';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/user_model.dart';

/// Session persistence operations - save/read/clear the access token and
/// the last-known user profile (so the UI can render the signed-in user
/// immediately on restart, before/without an `/auth/me` round trip).
abstract interface class AuthLocalDataSource {
  Future<void> saveSession({required String accessToken, required UserModel user});
  Future<String?> getAccessToken();
  Future<UserModel?> getCachedUser();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  static const String _tokenKey = 'auth.access_token';
  static const String _userKey = 'auth.cached_user';

  @override
  Future<void> saveSession({required String accessToken, required UserModel user}) async {
    await _storage.setString(_tokenKey, accessToken);
    await _storage.setString(_userKey, jsonEncode(user.toJson()));
  }

  @override
  Future<String?> getAccessToken() => _storage.getString(_tokenKey);

  @override
  Future<UserModel?> getCachedUser() async {
    final raw = await _storage.getString(_userKey);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      // A corrupted cache entry should not crash session restoration - treat
      // it as "no cached user" and let the caller fall back appropriately.
      throw CacheException('Stored session data is corrupted: $e');
    }
  }

  @override
  Future<void> clearSession() async {
    await _storage.remove(_tokenKey);
    await _storage.remove(_userKey);
  }
}
