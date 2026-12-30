import 'package:shared_preferences/shared_preferences.dart';
import 'store.dart';

Future<Store> openStore() async => _BrowserStore();

class _BrowserStore implements Store {
  static const key = 'yoi.album.v1';
  final prefs = SharedPreferencesAsync();
  @override
  Future<String?> read() => prefs.getString(key);
  @override
  Future<void> write(String value) => prefs.setString(key, value);
}
