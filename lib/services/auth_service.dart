import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptography/cryptography.dart';

class AuthService {
  static const String usersKey = 'agency_home_users';
  static const String sessionKey = 'agency_home_session';

  static const String adminEmail = String.fromEnvironment('ADMIN_EMAIL');

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static final List<Map<String, String>> _users = [];

  static String? _rememberedEmail;
  static String? _currentEmail;

  static String? get currentEmail => _currentEmail;

  static bool get hasAccounts => _users.isNotEmpty;

  static bool get isLoggedIn => currentUser != null;

  static bool get isAdmin {
    return _activeUser != null &&
        adminEmail.trim().isNotEmpty &&
        _currentEmail == adminEmail.trim().toLowerCase();
  }

  static String get currentRole => isAdmin ? 'admin' : 'client';

  static int get usersCount => isAdmin ? _users.length : 0;

  static bool get hasRememberedSession =>
      _rememberedEmail != null &&
      _users.any((user) => user['email'] == _rememberedEmail);

  static final _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );

  static Map<String, String>? get _activeUser {
    if (_currentEmail == null) return null;

    for (final user in _users) {
      if (user['email'] == _currentEmail) {
        return user;
      }
    }

    return null;
  }

  static Map<String, String>? get currentUser {
    final user = _activeUser;

    if (user == null) return null;

    return {
      'name': user['name'] ?? '',
      'email': user['email'] ?? '',
      'phone': user['phone'] ?? '',
      'address': user['address'] ?? '',
      'city': user['city'] ?? '',
      'createdAt': user['createdAt'] ?? '',
      'role': currentRole,
    };
  }

  static List<Map<String, String>> getAllUsers() {
    if (!isAdmin) return [];

    return _users.map((user) {
      return {
        'name': user['name'] ?? '',
        'email': user['email'] ?? '',
        'phone': user['phone'] ?? '',
        'city': user['city'] ?? '',
        'createdAt': user['createdAt'] ?? '',
        'role': user['email'] == adminEmail.trim().toLowerCase()
            ? 'admin'
            : 'client',
      };
    }).toList();
  }

  static Future<void> init() async {
    final data = await _prefs.getString(usersKey);

    _rememberedEmail = await _prefs.getString(sessionKey);

    _users.clear();

    if (data != null) {
      final List decoded = jsonDecode(data);

      _users.addAll(decoded.map((user) => Map<String, String>.from(user)));
    }

    _currentEmail = hasRememberedSession ? _rememberedEmail : null;
  }

  static Future<void> saveUsers() async {
    await _prefs.setString(usersKey, jsonEncode(_users));
  }

  static List<int> generateSalt() {
    final random = Random.secure();

    return List<int>.generate(16, (_) => random.nextInt(256));
  }

  static Future<String> hashPassword(String password, List<int> salt) async {
    final key = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    return base64Encode(await key.extractBytes());
  }

  static Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    email = email.trim().toLowerCase();

    if (_users.any((user) => user['email'] == email)) {
      return false;
    }

    final salt = generateSalt();

    final hash = await hashPassword(password, salt);

    if (_users.any((user) => user['email'] == email)) {
      return false;
    }

    final user = {
      'name': name.trim(),
      'email': email,
      'password': hash,
      'salt': base64Encode(salt),
      'phone': '',
      'address': '',
      'city': '',
      'createdAt': DateTime.now().toIso8601String(),
    };

    _users.add(user);

    try {
      await saveUsers();
    } catch (_) {
      _users.remove(user);
      rethrow;
    }

    return true;
  }

  static Future<bool> login(String email, String password) async {
    email = email.trim().toLowerCase();

    for (final user in _users) {
      if (user['email'] == email) {
        final salt = base64Decode(user['salt']!);

        final hash = await hashPassword(password, salt);

        if (user['password'] == hash) {
          _currentEmail = email;
          return true;
        }

        return false;
      }
    }

    return false;
  }

  static Future<void> rememberSession(String email) async {
    email = email.trim().toLowerCase();

    if (_currentEmail != email) {
      throw StateError('Session invalide.');
    }

    await _prefs.setString(sessionKey, email);

    _rememberedEmail = email;
  }

  static Future<void> forgetRememberedSession() async {
    await _prefs.remove(sessionKey);

    _rememberedEmail = null;
  }

  static Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String city,
  }) async {
    final user = _activeUser;

    if (user == null || name.trim().isEmpty) {
      return false;
    }

    final backup = Map<String, String>.from(user);

    user['name'] = name.trim();
    user['phone'] = phone.trim();
    user['address'] = address.trim();
    user['city'] = city.trim();

    try {
      await saveUsers();

      return true;
    } catch (_) {
      user
        ..clear()
        ..addAll(backup);

      rethrow;
    }
  }

  static Future<bool> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    final user = _activeUser;

    if (user == null || newPassword.length < 8) {
      return false;
    }

    final oldSalt = base64Decode(user['salt']!);

    final oldHash = await hashPassword(oldPassword, oldSalt);

    if (user['password'] != oldHash) {
      return false;
    }

    final newSalt = generateSalt();

    final newHash = await hashPassword(newPassword, newSalt);

    if (!identical(_activeUser, user)) {
      return false;
    }

    final backup = Map<String, String>.from(user);

    user['password'] = newHash;
    user['salt'] = base64Encode(newSalt);

    try {
      await saveUsers();

      return true;
    } catch (_) {
      user
        ..clear()
        ..addAll(backup);

      rethrow;
    }
  }

  static Future<void> logout() async {
    await _prefs.remove(sessionKey);

    _rememberedEmail = null;
    _currentEmail = null;
  }
}
