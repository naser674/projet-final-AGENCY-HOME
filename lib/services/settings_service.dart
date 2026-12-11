import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static final SettingsService instance = SettingsService._();

  SettingsService._();

  static const String storageKey = 'agency_home_settings';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.light;

  bool _visitReminders = false;
  bool _newListingAlerts = false;
  bool _hideEmailInProfile = false;

  bool _initialized = false;
  bool _isSaving = false;

  ThemeMode get themeMode => _themeMode;

  bool get visitReminders => _visitReminders;

  bool get newListingAlerts => _newListingAlerts;

  bool get hideEmailInProfile => _hideEmailInProfile;

  bool get isInitialized => _initialized;

  bool get isSaving => _isSaving;

  String get themeLabel {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Mode clair';

      case ThemeMode.dark:
        return 'Mode sombre';

      case ThemeMode.system:
        return 'Automatique';
    }
  }

  Future<void> init() async {
    if (_initialized) return;

    final saved = await _prefs.getString(storageKey);

    if (saved != null) {
      final data = jsonDecode(saved) as Map<String, dynamic>;

      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == data['themeMode'],

        orElse: () => ThemeMode.light,
      );

      _visitReminders = data['visitReminders'] == true;

      _newListingAlerts = data['newListingAlerts'] == true;

      _hideEmailInProfile = data['hideEmailInProfile'] == true;
    }

    _initialized = true;

    notifyListeners();
  }

  Future<void> update({
    ThemeMode? themeMode,
    bool? visitReminders,
    bool? newListingAlerts,
    bool? hideEmailInProfile,
  }) async {
    if (!_initialized) {
      throw StateError('Les paramètres doivent être initialisés.');
    }

    if (_isSaving) {
      throw StateError('Une sauvegarde est déjà en cours.');
    }

    _isSaving = true;

    notifyListeners();

    try {
      final updatedTheme = themeMode ?? _themeMode;

      final updatedReminders = visitReminders ?? _visitReminders;

      final updatedAlerts = newListingAlerts ?? _newListingAlerts;

      final updatedPrivacy = hideEmailInProfile ?? _hideEmailInProfile;

      final data = {
        'themeMode': updatedTheme.name,
        'visitReminders': updatedReminders,
        'newListingAlerts': updatedAlerts,
        'hideEmailInProfile': updatedPrivacy,
      };

      await _prefs.setString(storageKey, jsonEncode(data));

      _themeMode = updatedTheme;

      _visitReminders = updatedReminders;

      _newListingAlerts = updatedAlerts;

      _hideEmailInProfile = updatedPrivacy;
    } finally {
      _isSaving = false;

      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await update(themeMode: mode);
  }

  Future<void> setVisitReminders(bool value) async {
    await update(visitReminders: value);
  }

  Future<void> setNewListingAlerts(bool value) async {
    await update(newListingAlerts: value);
  }

  Future<void> setHideEmailInProfile(bool value) async {
    await update(hideEmailInProfile: value);
  }

  Future<void> resetPreferences() async {
    await update(
      themeMode: ThemeMode.light,
      visitReminders: false,
      newListingAlerts: false,
      hideEmailInProfile: false,
    );
  }
}
