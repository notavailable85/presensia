import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const String _keyToken = 'token';
  static const String _keyUserId = 'user_id';
  static const String _keyName = 'name';
  static const String _keyEmail = 'email';
  static const String _keyThemeMode = 'theme_mode';

  // Token
  static Future<void> saveToken(String token) async => await _prefs.setString(_keyToken, token);
  static String? getToken() => _prefs.getString(_keyToken);
  static Future<void> removeToken() async => await _prefs.remove(_keyToken);

  // User Data
  static Future<void> saveUserData({required int userId, required String name, required String email}) async {
    await _prefs.setInt(_keyUserId, userId);
    await _prefs.setString(_keyName, name);
    await _prefs.setString(_keyEmail, email);
  }

  static int? getUserId() => _prefs.getInt(_keyUserId);
  static String? getName() => _prefs.getString(_keyName);
  static String? getEmail() => _prefs.getString(_keyEmail);

  static Future<void> clearUserData() async {
    await _prefs.remove(_keyUserId);
    await _prefs.remove(_keyName);
    await _prefs.remove(_keyEmail);
  }

  // Theme
  static Future<void> saveThemeMode(String theme) async => await _prefs.setString(_keyThemeMode, theme);
  static String getThemeMode() => _prefs.getString(_keyThemeMode) ?? 'system';
  
  // Clear all (Logout)
  static Future<void> clearAll() async {
    final theme = getThemeMode(); // preserve theme
    await _prefs.clear();
    await saveThemeMode(theme);
  }
}
