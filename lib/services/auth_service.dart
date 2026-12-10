class AuthService {
  static final List<Map<String, String>> _users = [];

  static bool register(String name, String email, String password) {
    email = email.trim().toLowerCase();

    final exists = _users.any((user) => user['email'] == email);

    if (exists) {
      return false;
    }

    _users.add({'name': name.trim(), 'email': email, 'password': password});

    return true;
  }

  static bool login(String email, String password) {
    return _users.any(
      (user) =>
          user['email'] == email.trim().toLowerCase() &&
          user['password'] == password,
    );
  }
}
