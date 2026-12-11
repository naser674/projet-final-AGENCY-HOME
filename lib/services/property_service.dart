import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/properties_data.dart';
import 'auth_service.dart';
import 'favorites_service.dart';

class PropertyService {
  static const String storageKey = 'agency_home_properties';

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static final properties = PropertiesData.properties;

  static bool _initialized = false;
  static bool _saving = false;
  static int _nextId = 101;

  static Set<String> _pendingCleanup = {};

  static bool get isInitialized => _initialized;

  static int get total => properties.length;

  static int get totalAvailable => countByStatus('Disponible');

  static int get totalReserved => countByStatus('Réservé');

  static int get totalSold => countByStatus('Vendu');

  static int get totalRented => countByStatus('Déjà loué');

  static int countByStatus(String status) {
    return properties
        .where((property) => (property['status'] ?? 'Disponible') == status)
        .length;
  }

  static Future<void> init() async {
    if (_initialized) return;

    final data = await _prefs.getString(storageKey);

    if (data != null) {
      final decoded = jsonDecode(data) as Map<String, dynamic>;

      final savedProperties = (decoded['properties'] as List)
          .map((property) => Map<String, String>.from(property))
          .toList();

      final savedNextId = decoded['nextId'] as int;

      properties
        ..clear()
        ..addAll(savedProperties);

      _nextId = savedNextId;

      _pendingCleanup = (decoded['pendingCleanup'] as List? ?? [])
          .whereType<String>()
          .toSet();
    }

    await _cleanupDeletedProperties();

    _initialized = true;
  }

  static Map<String, String>? getProperty(String id) {
    for (final property in properties) {
      if (property['id'] == id) {
        return Map<String, String>.from(property);
      }
    }

    return null;
  }

  static bool isAvailable(String id) {
    final property = getProperty(id);

    return property != null &&
        (property['status'] ?? 'Disponible') == 'Disponible';
  }

  static void checkAdmin() {
    if (!AuthService.isAdmin) {
      throw StateError('Accès réservé aux administrateurs.');
    }

    if (!_initialized) {
      throw StateError('Le catalogue doit être initialisé.');
    }

    if (_saving) {
      throw StateError('Une sauvegarde est déjà en cours.');
    }
  }

  static Future<void> _writeSnapshot(
    List<Map<String, String>> updatedProperties,
    int nextId,
    Set<String> pendingCleanup,
  ) async {
    await _prefs.setString(
      storageKey,

      jsonEncode({
        'properties': updatedProperties,
        'nextId': nextId,
        'pendingCleanup': pendingCleanup.toList(),
      }),
    );
  }

  static Future<void> _saveProperties(
    List<Map<String, String>> updatedProperties,
    int nextId, {
    Set<String>? pendingCleanup,
  }) async {
    final pending = pendingCleanup ?? _pendingCleanup;

    await _writeSnapshot(updatedProperties, nextId, pending);

    properties
      ..clear()
      ..addAll(updatedProperties);

    _nextId = nextId;

    _pendingCleanup = {...pending};
  }

  static String formatPrice(int price, String type) {
    final formatted = PropertiesData.formatPrice(price);

    return type == 'vente' ? '$formatted €' : '$formatted € / mois';
  }

  static Map<String, String> buildProperty({
    required String id,
    required String name,
    required String city,
    required String neighborhood,
    required String category,
    required String type,
    required int price,
    required int surface,
    required int rooms,
    required int bedrooms,
    required int bathrooms,
    required String description,
    required String image,
  }) {
    if (name.trim().isEmpty ||
        neighborhood.trim().isEmpty ||
        description.trim().isEmpty) {
      throw ArgumentError('Les informations obligatoires sont manquantes.');
    }

    if (!PropertiesData.cities.contains(city)) {
      throw ArgumentError('Ville invalide.');
    }

    if (!(PropertiesData.neighborhoods[city] ?? []).contains(
      neighborhood.trim(),
    )) {
      throw ArgumentError('Quartier invalide.');
    }

    if (!PropertiesData.categories.contains(category)) {
      throw ArgumentError('Catégorie invalide.');
    }

    if (type != 'vente' && type != 'location') {
      throw ArgumentError('Transaction invalide.');
    }

    if (price <= 0 ||
        surface <= 0 ||
        rooms <= 0 ||
        bedrooms < 0 ||
        bedrooms > rooms ||
        bathrooms <= 0) {
      throw ArgumentError('Les caractéristiques sont invalides.');
    }

    if (!image.startsWith('assets/images/')) {
      throw ArgumentError('Image invalide.');
    }

    return {
      'id': id,
      'reference': id,
      'name': name.trim(),
      'city': '$city - ${neighborhood.trim()}',
      'ville': city,
      'neighborhood': neighborhood.trim(),
      'category': category,
      'type': type,
      'price': formatPrice(price, type),
      'priceValue': price.toString(),
      'surface': '$surface m²',
      'rooms': '$rooms pièces',
      'bedrooms': '$bedrooms chambres',
      'bathrooms': bathrooms.toString(),
      'description': description.trim(),
      'image': image,
      'status': 'Disponible',
      'address': '${neighborhood.trim()}, $city',
    };
  }

  static void validateStatus(String type, String status) {
    if (type != 'vente' && type != 'location') {
      throw ArgumentError('Type de transaction invalide.');
    }

    final allowedStatuses = [
      'Disponible',
      'Réservé',
      if (type == 'vente') 'Vendu',
      if (type == 'location') 'Déjà loué',
    ];

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError(
        'Ce statut ne correspond pas '
        'au type de transaction.',
      );
    }
  }

  static Future<Map<String, String>> addProperty({
    required String name,
    required String city,
    required String neighborhood,
    required String category,
    required String type,
    required int price,
    required int surface,
    required int rooms,
    required int bedrooms,
    required int bathrooms,
    required String description,
    required String image,
  }) async {
    checkAdmin();

    _saving = true;

    try {
      int nextId = _nextId;

      String id = 'AH-${nextId.toString().padLeft(3, '0')}';

      while (getProperty(id) != null || _pendingCleanup.contains(id)) {
        nextId++;

        id = 'AH-${nextId.toString().padLeft(3, '0')}';
      }

      final property = buildProperty(
        id: id,
        name: name,
        city: city,
        neighborhood: neighborhood,
        category: category,
        type: type,
        price: price,
        surface: surface,
        rooms: rooms,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        description: description,
        image: image,
      );

      final updatedProperties = [...properties, property];

      await _saveProperties(updatedProperties, nextId + 1);

      return Map<String, String>.from(property);
    } finally {
      _saving = false;
    }
  }

  static Future<bool> updateProperty(
    String id,
    Map<String, String> changes,
  ) async {
    checkAdmin();

    final index = properties.indexWhere((property) => property['id'] == id);

    if (index == -1) return false;

    _saving = true;

    try {
      final updatedProperties = properties
          .map((property) => Map<String, String>.from(property))
          .toList();

      final updatedProperty = updatedProperties[index];

      updatedProperty.addAll(changes);

      updatedProperty['id'] = id;
      updatedProperty['reference'] = id;

      final type = updatedProperty['type'] ?? '';

      final status = updatedProperty['status'] ?? 'Disponible';

      validateStatus(type, status);

      updatedProperty['status'] = status;

      await _saveProperties(updatedProperties, _nextId);

      return true;
    } finally {
      _saving = false;
    }
  }

  static Future<bool> updateStatus(String id, String status) async {
    return updateProperty(id, {'status': status});
  }

  static Future<bool> markAsSold(String id) async {
    return updateStatus(id, 'Vendu');
  }

  static Future<bool> markAsRented(String id) async {
    return updateStatus(id, 'Déjà loué');
  }

  static Future<bool> markAsReserved(String id) async {
    return updateStatus(id, 'Réservé');
  }

  static Future<bool> markAsAvailable(String id) async {
    return updateStatus(id, 'Disponible');
  }

  static Future<void> _cleanupDeletedProperties() async {
    if (_pendingCleanup.isEmpty) return;

    final remaining = {..._pendingCleanup};

    for (final id in _pendingCleanup) {
      // Protection des annonces encore présentes.
      if (getProperty(id) != null) {
        remaining.remove(id);
        continue;
      }

      try {
        // Supprimer les favoris associés.
        final favoritesService = FavoritesService.instance;

        await favoritesService.init();

        if (favoritesService.isFavorite(id)) {
          await favoritesService.removeFavorite(id);
        }

        // Supprimer les réservations associées.
        await _prefs.remove('agency_home_bookings_$id');

        remaining.remove(id);
      } catch (error) {
        debugPrint('Nettoyage à réessayer pour $id : $error');
      }
    }

    try {
      await _writeSnapshot(properties, _nextId, remaining);

      _pendingCleanup = remaining;
    } catch (error) {
      debugPrint('Impossible de sauvegarder le nettoyage : $error');
    }
  }

  static Future<bool> deleteProperty(String id) async {
    checkAdmin();

    if (getProperty(id) == null) return false;

    _saving = true;

    try {
      final updatedProperties = properties
          .where((property) => property['id'] != id)
          .toList();

      final pending = {..._pendingCleanup, id};

      // Enregistrer la suppression de l'annonce.
      await _saveProperties(
        updatedProperties,
        _nextId,
        pendingCleanup: pending,
      );

      // Nettoyer les données associées.
      await _cleanupDeletedProperties();

      return true;
    } finally {
      _saving = false;
    }
  }
}
