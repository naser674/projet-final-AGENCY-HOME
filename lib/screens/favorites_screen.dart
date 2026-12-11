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
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final favoritesService = FavoritesService.instance;

  @override
  void initState() {
    super.initState();
    favoritesService.init();
  }

  Future<void> removeFavorite(Map<String, String> property) async {
    try {
      await favoritesService.removeFavorite(property['id']!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bien retiré des favoris'),
          backgroundColor: green,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de retirer ce favori.')),
      );
    }
  }

  void openDetails(Map<String, String> property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: property),
      ),
    );
  }

  Future<void> clearFavorites() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer les favoris'),

        content: const Text('Voulez-vous supprimer tous vos favoris ?'),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Annuler'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await favoritesService.clearFavorites();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de supprimer les favoris.')),
      );
    }
  }

  Widget emptyFavorites() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              padding: const EdgeInsets.all(30),

              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),

              child: const Icon(Icons.favorite_border, size: 90, color: gold),
            ),

            const SizedBox(height: 30),

            const Text(
              'Aucun favori pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Retrouvez ici toutes les propriétés '
              'que vous aimez. Ajoutez un bien à vos '
              'favoris en cliquant sur le cœur.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.6),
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

  Widget propertyCard(Map<String, String> property) {
    return Card(
      color: Colors.white,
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

                child: Image.asset(
                  property['image']!,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,

                  errorBuilder: (context, error, stack) {
                    return Container(
                      height: 250,
                      color: beige,
                      child: const Center(
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 70,
                          color: green,
                        ),
                      ),
                    );
                  },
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
                    property['type'] == 'vente' ? 'À VENDRE' : 'À LOUER',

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
                  backgroundColor: Colors.white,
                  radius: 24,

                  child: IconButton(
                    tooltip: 'Retirer des favoris',

                    onPressed: () {
                      removeFavorite(property);
                    },

                    icon: const Icon(Icons.favorite, color: Colors.red),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  property['price'] ?? '',

                  style: const TextStyle(
                    fontSize: 27,
                    color: green,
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
                    const Icon(Icons.location_on_outlined, color: green),

                    Expanded(child: Text(property['city'] ?? '')),
                  ],
                ),

                const SizedBox(height: 20),

                Wrap(
                  spacing: 20,
                  runSpacing: 12,

                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.square_foot, color: green),
                        const SizedBox(width: 5),
                        Text(property['surface'] ?? ''),
                      ],
                    ),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bed_outlined, color: green),
                        const SizedBox(width: 5),
                        Text(property['bedrooms'] ?? ''),
                      ],
                    ),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.meeting_room_outlined, color: green),
                        const SizedBox(width: 5),
                        Text(property['rooms'] ?? ''),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: () {
                      openDetails(property);
                    },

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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favoritesService,

      builder: (context, child) {
        final properties = PropertiesData.properties
            .where(
              (property) => favoritesService.isFavorite(property['id'] ?? ''),
            )
            .toList();

        return Scaffold(
          backgroundColor: beige,

          appBar: AppBar(
            backgroundColor: green,
            foregroundColor: gold,

            title: const Text('Mes favoris'),

            actions: [
              if (properties.isNotEmpty)
                IconButton(
                  tooltip: 'Supprimer tous les favoris',
                  onPressed: clearFavorites,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),

          body: properties.isEmpty
              ? emptyFavorites()
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 850),

                    child: ListView(
                      padding: const EdgeInsets.all(24),

                      children: [
                        const Text(
                          'Vos propriétés préférées',

                          style: TextStyle(
                            fontSize: 28,
                            color: green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          '${properties.length} bien(s) '
                          'enregistré(s)',

                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 25),

                        ...properties.map(propertyCard),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
