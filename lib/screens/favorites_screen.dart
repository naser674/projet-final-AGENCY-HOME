import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/favorites_service.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : beige;

  Color get ahText => ahDark ? gold : green;

  Color get ahSurface => ahDark ? const Color(0xFF20332A) : Colors.white;

  Color get ahMuted => ahDark ? Colors.white70 : Colors.grey.shade700;

  Color ahStatus(Color color) =>
      ahDark ? Color.lerp(color, Colors.white, 0.55)! : color;

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final favoritesService = FavoritesService.instance;

  String selectedStatus = 'Tous';

  bool isLoading = true;
  bool loadFailed = false;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    setState(() {
      isLoading = true;
      loadFailed = false;
    });

    try {
      await favoritesService.init();

      if (!mounted) return;

      setState(() => isLoading = false);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadFailed = true;
      });
    }
  }

  List<Map<String, String>> get favoriteProperties {
    return PropertiesData.properties
        .where((property) => favoritesService.isFavorite(property['id'] ?? ''))
        .toList()
        .reversed
        .toList();
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Vendu':
        return Colors.red.shade800;

      case 'Déjà loué':
        return Colors.blue.shade800;

      case 'Réservé':
        return Colors.orange.shade900;

      default:
        return green;
    }
  }

  IconData statusIcon(String status) {
    switch (status) {
      case 'Vendu':
        return Icons.sell_outlined;

      case 'Déjà loué':
        return Icons.key;

      case 'Réservé':
        return Icons.schedule;

      default:
        return Icons.check_circle_outline;
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: green));
  }

  Future<void> removeFavorite(Map<String, String> property) async {
    try {
      await favoritesService.removeFavorite(property['id']!);

      if (!mounted) return;

      showMessage('Bien retiré des favoris');
    } catch (_) {
      showMessage('Impossible de retirer ce favori.');
    }
  }

  Future<void> openDetails(Map<String, String> property) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: property),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> clearFavorites() async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer les favoris'),

        content: const Text('Voulez-vous supprimer tous vos favoris ?'),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),

            child: const Text('Annuler'),
          ),

          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),

            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await favoritesService.clearFavorites();

      if (!mounted) return;

      showMessage('Tous les favoris ont été supprimés.');
    } catch (_) {
      showMessage('Impossible de supprimer les favoris.');
    }
  }

  Widget emptyFavorites() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              padding: const EdgeInsets.all(30),

              decoration: BoxDecoration(
                color: ahSurface,
                shape: BoxShape.circle,
              ),

              child: const Icon(Icons.favorite_border, size: 90, color: gold),
            ),

            const SizedBox(height: 30),

            Text(
              'Aucun favori pour le moment',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: ahText,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              'Retrouvez ici toutes les propriétés '
              'que vous aimez. Ajoutez un bien à vos '
              'favoris en cliquant sur le cœur.',

              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 16, color: ahMuted, height: 1.6),
            ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),

              icon: const Icon(Icons.search),

              label: const Text('Découvrir les propriétés'),

              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: gold,
                padding: const EdgeInsets.all(20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),

      decoration: BoxDecoration(
        color: statusColor(status),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(statusIcon(status), size: 17, color: Colors.white),

          const SizedBox(width: 6),

          Text(
            status.toUpperCase(),

            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget characteristic(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(icon, color: ahText, size: 20),

        const SizedBox(width: 5),

        Text(value),
      ],
    );
  }

  Widget propertyCard(Map<String, String> property) {
    final status = property['status'] ?? 'Disponible';

    final available = status == 'Disponible';

    return Card(
      color: ahSurface,
      elevation: 3,

      margin: const EdgeInsets.only(bottom: 25),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: () => openDetails(property),

                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    available ? Colors.transparent : Colors.black26,

                    BlendMode.darken,
                  ),

                  child: Image.asset(
                    property['image']!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stack) {
                      return Container(
                        height: 250,
                        color: ahBg,

                        child: Center(
                          child: Icon(
                            Icons.home_work_outlined,
                            size: 70,
                            color: ahText,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              Positioned(
                top: 15,
                left: 15,

                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),

                  decoration: BoxDecoration(
                    color: green,

                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    property['type'] == 'vente' ? 'VENTE' : 'LOCATION',

                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 15,
                right: 15,

                child: CircleAvatar(
                  backgroundColor: ahSurface,
                  radius: 24,

                  child: IconButton(
                    tooltip: 'Retirer des favoris',

                    onPressed: () => removeFavorite(property),

                    icon: const Icon(Icons.favorite, color: Colors.red),
                  ),
                ),
              ),

              Positioned(bottom: 15, left: 15, child: statusBadge(status)),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  "${property['reference']} • "
                  "${property['category']}",

                  style: TextStyle(color: ahMuted, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text(
                  property['price'] ?? '',

                  style: TextStyle(
                    fontSize: 27,
                    color: ahText,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  property['name'] ?? '',

                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: ahText),

                    const SizedBox(width: 5),

                    Expanded(child: Text(property['city'] ?? '')),
                  ],
                ),

                const Divider(height: 30),

                Wrap(
                  spacing: 20,
                  runSpacing: 12,

                  children: [
                    characteristic(
                      Icons.square_foot,
                      property['surface'] ?? '',
                    ),

                    characteristic(
                      Icons.bed_outlined,
                      property['bedrooms'] ?? '',
                    ),

                    characteristic(
                      Icons.meeting_room_outlined,
                      property['rooms'] ?? '',
                    ),

                    characteristic(
                      Icons.bathtub_outlined,
                      "${property['bathrooms']} SDB",
                    ),
                  ],
                ),

                if (!available) ...[
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(15),

                    decoration: BoxDecoration(
                      color: ahBg,

                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: ahStatus(statusColor(status)),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            status == 'Vendu'
                                ? 'Cette propriété a été vendue.'
                                : status == 'Déjà loué'
                                ? 'Cette propriété est déjà louée.'
                                : 'Cette propriété est indisponible.',

                            style: TextStyle(
                              color: ahStatus(statusColor(status)),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: () => openDetails(property),

                    icon: const Icon(Icons.arrow_forward),

                    label: const Text('Voir la propriété'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: gold,
                      padding: const EdgeInsets.all(17),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget filterDropdown() {
    return DropdownButtonFormField<String>(
      key: ValueKey(selectedStatus),

      initialValue: selectedStatus,
      isExpanded: true,

      decoration: InputDecoration(
        labelText: 'Disponibilité',

        prefixIcon: Icon(Icons.fact_check_outlined, color: ahText),

        filled: true,
        fillColor: ahSurface,

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),

      items: ['Tous', 'Disponible', 'Réservé', 'Vendu', 'Déjà loué'].map((
        status,
      ) {
        return DropdownMenuItem(
          value: status,

          child: Text(status == 'Tous' ? 'Tous les statuts' : status),
        );
      }).toList(),

      onChanged: (value) {
        setState(() {
          selectedStatus = value ?? 'Tous';
        });
      },
    );
  }

  Widget summary(List<Map<String, String>> properties) {
    final available = properties
        .where(
          (property) => (property['status'] ?? 'Disponible') == 'Disponible',
        )
        .length;

    final unavailable = properties.length - available;

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          const Icon(Icons.favorite, color: gold, size: 45),

          const SizedBox(height: 12),

          Text(
            '${properties.length} favoris',

            style: const TextStyle(
              color: gold,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$available',

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Text(
                      'Disponibles',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$unavailable',

                      style: const TextStyle(
                        color: gold,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Text(
                      'Indisponibles',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget emptyResults() {
    return Padding(
      padding: const EdgeInsets.all(30),

      child: Column(
        children: [
          Icon(Icons.search_off, color: ahText, size: 65),

          const SizedBox(height: 15),

          const Text(
            'Aucun favori ne correspond à ce statut.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 15),

          OutlinedButton(
            onPressed: () {
              setState(() {
                selectedStatus = 'Tous';
              });
            },

            child: const Text('Afficher tous les favoris'),
          ),
        ],
      ),
    );
  }

  Widget favoritesContent(List<Map<String, String>> properties) {
    final filtered = properties
        .where(
          (property) =>
              selectedStatus == 'Tous' ||
              (property['status'] ?? 'Disponible') == selectedStatus,
        )
        .toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),

        child: ListView(
          padding: const EdgeInsets.all(24),

          children: [
            Text(
              'Vos propriétés préférées',

              style: TextStyle(
                fontSize: 28,
                color: ahText,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            summary(properties),

            const SizedBox(height: 25),

            filterDropdown(),

            const SizedBox(height: 20),

            Text(
              '${filtered.length} propriété(s)',

              style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            if (filtered.isEmpty)
              emptyResults()
            else
              ...filtered.map(propertyCard),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favoritesService,

      builder: (context, child) {
        final properties = favoriteProperties;

        return Scaffold(
          backgroundColor: ahBg,

          appBar: AppBar(
            backgroundColor: green,
            foregroundColor: gold,

            title: const Text('Mes favoris'),

            actions: [
              IconButton(
                tooltip: 'Actualiser',

                onPressed: isLoading ? null : loadFavorites,

                icon: const Icon(Icons.refresh),
              ),

              if (favoritesService.count > 0)
                IconButton(
                  tooltip: 'Supprimer tous les favoris',

                  onPressed: clearFavorites,

                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),

          body: isLoading
              ? Center(child: CircularProgressIndicator(color: ahText))
              : loadFailed
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      const Text('Impossible de charger les favoris.'),

                      const SizedBox(height: 15),

                      OutlinedButton(
                        onPressed: loadFavorites,

                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : properties.isEmpty
              ? emptyFavorites()
              : favoritesContent(properties),
        );
      },
    );
  }
}
