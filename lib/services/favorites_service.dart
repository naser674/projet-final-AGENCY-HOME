import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService extends ChangeNotifier {
  static final FavoritesService instance = FavoritesService._();

  FavoritesService._();

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static const String _storageKey = 'agency_home_favorites';

  final Set<String> _favorites = {};

  Set<String> get favorites => Set.unmodifiable(_favorites);

  int get count => _favorites.length;

  Future<void> init() async {
    final saved = await _prefs.getStringList(_storageKey) ?? [];

    _favorites
      ..clear()
      ..addAll(saved);

    notifyListeners();
  }

  bool isFavorite(String propertyId) {
    return _favorites.contains(propertyId);
  }

  Future<void> toggleFavorite(String propertyId) async {
    final updated = {..._favorites};

    if (updated.contains(propertyId)) {
      updated.remove(propertyId);
    } else {
      updated.add(propertyId);
    }

    await _prefs.setStringList(_storageKey, updated.toList());

    _favorites
      ..clear()
      ..addAll(updated);

    notifyListeners();
  }

  Future<void> removeFavorite(String propertyId) async {
    final updated = {..._favorites}..remove(propertyId);

    await _prefs.setStringList(_storageKey, updated.toList());

    _favorites
      ..clear()
      ..addAll(updated);

    notifyListeners();
  }

  Future<void> clearFavorites() async {
    await _prefs.remove(_storageKey);

    _favorites.clear();

    notifyListeners();
  }
}
