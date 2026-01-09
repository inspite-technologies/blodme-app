import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  // Keys
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const String _fcmTokenKey = 'fcm_token';

  // Init hook
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Generic helpers
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static String? getStringSync(String key) {
    return _prefs?.getString(key);
  }

  static Future<String?> getString(String key) async {
    // Ensure prefs are initialized if accessed asynchronously
    if (_prefs == null) await init();
    return _prefs?.getString(key);
  }

  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  static Future<void> clear() async {
    await _prefs?.clear();
  }

  // Auth-specific helpers used by providers
  static Future<void> saveToken(String token) async {
    print('StorageService: Saving token: ${token.substring(0, 10)}...');
    await setString(_tokenKey, token);
  }

  static String? getToken() {
    final token = getStringSync(_tokenKey);
    print('StorageService: Retrieved token: ${token != null ? "FOUND" : "NULL"}');
    return token;
  }

  static Future<void> clearToken() async {
    print('StorageService: Clearing token');
    await remove(_tokenKey);
  }

  static Future<void> saveUser(Map<String, dynamic> userJson) async {
    await setString(_userKey, jsonEncode(userJson));
  }

  static Map<String, dynamic>? getUser() {
    final userStr = getStringSync(_userKey);
    if (userStr != null) {
      try {
        return jsonDecode(userStr) as Map<String, dynamic>;
      } catch (e) {
        print('Error decoding user from storage: $e');
        return null;
      }
    }
    return null;
  }

  static Future<void> clearUser() => remove(_userKey);

  // FCM Token helpers
  static Future<void> saveFcmToken(String token) async {
    print('StorageService: Saving FCM token: ${token.substring(0, 20)}...');
    await setString(_fcmTokenKey, token);
  }

  static Future<String?> getFcmToken() async {
    if (_prefs == null) await init();
    final token = _prefs?.getString(_fcmTokenKey);
    print('StorageService: Retrieved FCM token: ${token != null ? "FOUND" : "NULL"}');
    return token;
  }

  static Future<void> clearFcmToken() async {
    print('StorageService: Clearing FCM token');
    await remove(_fcmTokenKey);
  }

  static Future<void> clearAuthData() async {
    await clearToken();
    await clearUser();
  }
}
