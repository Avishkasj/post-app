import 'package:shared_preferences/shared_preferences.dart';

import '../error/exceptions.dart';

/// Minimal key-value persistence abstraction.
///
/// This is the *only* place `package:shared_preferences` is imported.
/// Feature-level local data sources (e.g. `AuthLocalDataSource`) depend on
/// this interface, not on `SharedPreferences` directly, so they can be
/// unit-tested with a fake/mock implementation.
abstract interface class LocalStorage {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  Future<void> remove(String key);
}

class SharedPreferencesStorage implements LocalStorage {
  const SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> getString(String key) async {
    try {
      return _prefs.getString(key);
    } catch (e) {
      throw CacheException('Failed to read "$key" from local storage: $e');
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _prefs.remove(key);
    } catch (e) {
      throw CacheException('Failed to remove "$key" from local storage: $e');
    }
  }

  @override
  Future<void> setString(String key, String value) async {
    try {
      await _prefs.setString(key, value);
    } catch (e) {
      throw CacheException('Failed to write "$key" to local storage: $e');
    }
  }
}
