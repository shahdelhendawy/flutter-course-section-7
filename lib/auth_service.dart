import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// A clear message for the user (wrong password, name already taken...).
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Accounts and the logged-in user, saved with shared_preferences.
/// WARNING: saving passwords like this is NOT safe. It is only for practice.
class AuthService {
  static const _usersKey = "users"; // {"username": "password", ...}
  static const _currentKey = "currentUser"; // who is logged in now

  static late SharedPreferences _prefs;

  /// The logged-in username, or null if nobody is logged in.
  static String? currentUser;

  /// Call once in main() before runApp.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    currentUser = _prefs.getString(_currentKey);
  }

  static Map<String, String> _readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {
      // corrupted data: behave as if there are no accounts
    }
    return {};
  }

  static Future<void> signUp(String username, String password) async {
    final users = _readUsers();
    if (users.containsKey(username)) {
      throw const AuthException("Username already exists");
    }
    users[username] = password;
    await _prefs.setString(_usersKey, jsonEncode(users));
  }

  static Future<void> logIn(String username, String password) async {
    final users = _readUsers();
    if (users[username] != password) {
      throw const AuthException("Wrong username or password");
    }
    currentUser = username;
    await _prefs.setString(_currentKey, username);
  }

  static Future<void> logOut() async {
    currentUser = null;
    await _prefs.remove(_currentKey);
  }
}
