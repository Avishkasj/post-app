import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferencesStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = SharedPreferencesStorage(await SharedPreferences.getInstance());
  });

  test('setString_thenGetString_returnsStoredValue', () async {
    await storage.setString('key', 'value');
    expect(await storage.getString('key'), 'value');
  });

  test('getString_withNothingStored_returnsNull', () async {
    expect(await storage.getString('missing'), isNull);
  });

  test('remove_deletesStoredValue', () async {
    await storage.setString('key', 'value');
    await storage.remove('key');
    expect(await storage.getString('key'), isNull);
  });
}
