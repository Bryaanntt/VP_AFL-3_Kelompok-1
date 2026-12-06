import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around shared_preferences (SHARED, used by every repository
/// impl). Repositories keep it as a private field and decide their own keys
/// and formats.
class StorageService {
  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }
}