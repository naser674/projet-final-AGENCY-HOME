import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:cryptography/cryptography.dart';

class AuthService {
  static const String usersKey = 'agency_home_users';
  static const String sessionKey = 'agency_home_session';

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static final List<Map<String, String>> _users = [];

  static String? _rememberedEmail;

  static bool get hasAccounts => _users.isNotEmpty;

  static bool get hasRememberedSession =>
      _rememberedEmail != null &&
      _users.any((user) => user['email'] == _rememberedEmail);

  static final _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );

  static Future<void> init() async {
    final data = await _prefs.getString(usersKey);

    _rememberedEmail = await _prefs.getString(sessionKey);

    _users.clear();

    if (data != null) {
      final List decoded = jsonDecode(data);

      _users.addAll(decoded.map((user) => Map<String, String>.from(user)));
    }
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

    final random = Random.secure();

    final salt = List<int>.generate(16, (_) => random.nextInt(256));

    final hash = await hashPassword(password, salt);

    if (_users.any((user) => user['email'] == email)) {
      return false;
    }

    final user = {
      'name': name.trim(),
      'email': email,
      'password': hash,
      'salt': base64Encode(salt),
    };

    _users.add(user);

    try {
      await _prefs.setString(usersKey, jsonEncode(_users));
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

        return user['password'] == hash;
      }
    }

    return false;
  }

  static Future<void> rememberSession(String email) async {
    email = email.trim().toLowerCase();

    await _prefs.setString(sessionKey, email);

    _rememberedEmail = email;
  }

  static Future<void> logout() async {
    await _prefs.remove(sessionKey);

    _rememberedEmail = null;
  }
}
