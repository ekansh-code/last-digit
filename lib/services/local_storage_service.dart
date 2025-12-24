import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

/// Local Storage Service
/// Handles persistent storage using SharedPreferences
class LocalStorageService extends GetxService {
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUserId = 'userId';
  static const String _keyEmail = 'email';
  static const String _keyRole = 'role';

  SharedPreferences? _prefs;

  /// Initialize SharedPreferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Check if user is logged in
  bool get isLoggedIn => _prefs?.getBool(_keyIsLoggedIn) ?? false;

  /// Get stored user ID
  String? get userId => _prefs?.getString(_keyUserId);

  /// Get stored email
  String? get email => _prefs?.getString(_keyEmail);

  /// Get stored role
  String? get role => _prefs?.getString(_keyRole);

  /// Save login session
  Future<void> saveLoginSession({
    required String userId,
    required String email,
    required String role,
  }) async {
    if (_prefs == null) await init();
    
    await _prefs!.setBool(_keyIsLoggedIn, true);
    await _prefs!.setString(_keyUserId, userId);
    await _prefs!.setString(_keyEmail, email);
    await _prefs!.setString(_keyRole, role);
  }

  /// Clear login session
  Future<void> clearLoginSession() async {
    if (_prefs == null) await init();
    
    await _prefs!.remove(_keyIsLoggedIn);
    await _prefs!.remove(_keyUserId);
    await _prefs!.remove(_keyEmail);
    await _prefs!.remove(_keyRole);
  }

  /// Get all stored login data
  Map<String, dynamic>? getLoginData() {
    if (!isLoggedIn) return null;
    
    return {
      'userId': userId,
      'email': email,
      'role': role,
    };
  }
}

