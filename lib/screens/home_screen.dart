import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/auth_service.dart';
import '../services/favorites_service.dart';

import 'details_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import 'reservations_screen.dart';
import 'profile_screen.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final favoritesService = FavoritesService.instance;
  final scrollController = ScrollController();
  final properties = PropertiesData.properties;

  bool buying = true;
  bool favoritesReady = false;
  bool savingFavorite = false;

  String selectedCity = 'Toutes les villes';

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadFavorites() async {
    try {
      await favoritesService.init();

      if (!mounted) return;

      setState(() {
        favoritesReady = true;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Impossible de charger les favoris.'),
          action: SnackBarAction(label: 'Réessayer', onPressed: loadFavorites),
        ),
      );
    }
  }

  Future<void> toggleFavorite(Map<String, String> property) async {
    if (!favoritesReady || savingFavorite) return;

    final id = property['id']!;

    setState(() {
      savingFavorite = true;
    });

    try {
      await favoritesService.toggleFavorite(id);

      if (!mounted) return;

      final added = favoritesService.isFavorite(id);

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: green,
          duration: const Duration(seconds: 2),
          content: Text(
            added ? 'Bien ajouté aux favoris' : 'Bien retiré des favoris',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier les favoris.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          savingFavorite = false;
        });
      }
    }
  }

  Future<void> openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );

    if (mounted) {
      setState(() {});
    }
  }

  void openMap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapScreen()),
    );
  }

  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  void openReservations() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ReservationsScreen()),
    );
  }

  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchScreen(properties: properties),
      ),
    );
  }

  void openDetails(Map<String, String> property) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: property),
      ),
    );
  }

  void scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  String get userName {
    final name = AuthService.currentUser?['name'] ?? '';

    return name.trim().isEmpty ? 'cher client' : name.trim();
  }

  String get initials {
    final name = AuthService.currentUser?['name']?.trim() ?? '';

    if (name.isEmpty) return 'AH';

    return name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
  }

  Widget characteristic(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: green, size: 20),
        const SizedBox(width: 5),
        Text(value),
      ],
    );
  }

  Widget favoriteButton(Map<String, String> property) {
    return ListenableBuilder(
      listenable: favoritesService,

      builder: (context, child) {
        final isFavorite = favoritesService.isFavorite(property['id']!);

        return CircleAvatar(
          backgroundColor: Colors.white,
          radius: 24,

          child: IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',

            onPressed: favoritesReady && !savingFavorite
                ? () => toggleFavorite(property)
                : null,

            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,

              color: isFavorite ? Colors.red : green,
              size: 27,
            ),
          ),
        );
      },
    );
  }

  Widget propertyCard(Map<String, String> property) {
    return Card(
      margin: const EdgeInsets.only(bottom: 25),
      elevation: 5,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: () => openDetails(property),

                child: Image.asset(
                  property['image']!,
                  height: 280,
                  width: double.infinity,
                  fit: BoxFit.cover,

                  errorBuilder: (context, error, stack) {
                    return Container(
                      height: 280,
                      color: beige,

                      child: const Center(
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 80,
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

              Positioned(top: 15, right: 15, child: favoriteButton(property)),

              Positioned(
                bottom: 15,
                left: 15,

                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    property['category'] ?? '',

                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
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
                  property['price']!,

                  style: const TextStyle(
                    color: green,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  property['name']!,

                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: green,
                      size: 20,
                    ),

                    const SizedBox(width: 5),

                    Expanded(child: Text(property['city']!)),
                  ],
                ),

                const Divider(height: 30),

                Wrap(
                  spacing: 18,
                  runSpacing: 12,

                  children: [
                    characteristic(Icons.square_foot, property['surface']!),

                    characteristic(
                      Icons.meeting_room_outlined,
                      property['rooms']!,
                    ),

                    characteristic(Icons.bed_outlined, property['bedrooms']!),

                    characteristic(
                      Icons.bathtub_outlined,
                      "${property['bathrooms']} SDB",
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: () => openDetails(property),

                    icon: const Icon(Icons.visibility_outlined),

                    label: const Text('Voir les détails'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: gold,
                      padding: const EdgeInsets.all(18),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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

  Widget favoritesCounter() {
    return ListenableBuilder(
      listenable: favoritesService,

      builder: (context, child) {
        return IconButton(
          tooltip: 'Mes favoris',

          onPressed: favoritesReady && !savingFavorite ? openFavorites : null,

          icon: Badge(
            isLabelVisible: favoritesService.count > 0,

            label: Text(favoritesService.count.toString()),

            backgroundColor: Colors.red,
            textColor: Colors.white,

            child: const Icon(Icons.favorite_border, color: green, size: 27),
          ),
        );
      },
    );
  }

  Widget profileButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 12),

      child: IconButton(
        tooltip: 'Mon profil',
        onPressed: openProfile,

        icon: CircleAvatar(
          backgroundColor: green,
          radius: 20,

          child: Text(
            initials,

            style: const TextStyle(
              color: gold,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget navigationButton(
    IconData icon,
    String title,
    VoidCallback? onPressed,
    bool selected,
  ) {
    return Expanded(
      child: TextButton(
        onPressed: onPressed,

        style: TextButton.styleFrom(
          foregroundColor: selected ? gold : Colors.white,

          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Icon(icon, size: 25),

            const SizedBox(height: 5),

            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,

              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget bottomNavigation() {
    return Container(
      color: green,

      child: SafeArea(
        child: Row(
          children: [
            navigationButton(Icons.home_rounded, 'Accueil', scrollToTop, true),

            navigationButton(Icons.search, 'Recherche', openSearch, false),

            navigationButton(Icons.map_outlined, 'Carte', openMap, false),

            navigationButton(
              Icons.favorite_border,
              'Favoris',
              favoritesReady && !savingFavorite ? openFavorites : null,
              false,
            ),

            navigationButton(
              Icons.calendar_month_outlined,
              'Visites',
              openReservations,
              false,
            ),

            navigationButton(
              Icons.person_outline,
              'Profil',
              openProfile,
              false,
            ),
          ],
        ),
      ),
    );
  }

  Widget quickAccessButton(
    String title,
    IconData icon,
    VoidCallback? onPressed,
  ) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),

      label: Text(title, style: const TextStyle(fontSize: 16)),

      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: green,
        padding: const EdgeInsets.all(18),

        side: const BorderSide(color: green),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget mapAccessCard() {
    return Container(
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        children: [
          const Icon(Icons.map_outlined, color: gold, size: 65),

          const SizedBox(height: 15),

          const Text(
            'Explorez les propriétés sur la carte',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            '${properties.length} propriétés réparties '
            'dans ${PropertiesData.cities.length} villes françaises.',

            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,

            child: ElevatedButton.icon(
              onPressed: openMap,

              icon: const Icon(Icons.location_on_outlined),

              label: const Text('Ouvrir la carte interactive'),

              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: green,
                padding: const EdgeInsets.all(18),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget welcomeCard() {
    return Container(
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(22),
      ),

      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: gold,

            child: Text(
              initials,

              style: const TextStyle(
                color: green,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Bonjour, $userName !',

                  style: const TextStyle(
                    color: gold,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Bienvenue dans votre espace immobilier.',

                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: openProfile,
            tooltip: 'Mon profil',

            icon: const Icon(Icons.arrow_forward_ios, color: gold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProperties = properties.where((property) {
      final matchesType = property['type'] == (buying ? 'vente' : 'location');

      final matchesCity =
          selectedCity == 'Toutes les villes' ||
          property['ville'] == selectedCity;

      return matchesType && matchesCity;
    }).toList();

    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        backgroundColor: beige,
        automaticallyImplyLeading: false,

        title: const Row(
          children: [
            Icon(Icons.home_work_rounded, color: green),

            SizedBox(width: 10),

            Flexible(
              child: Text(
                'agency home',
                overflow: TextOverflow.ellipsis,

                style: TextStyle(color: green, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Rechercher un bien',
            onPressed: openSearch,

            icon: const Icon(Icons.search, color: green),
          ),

          IconButton(
            tooltip: 'Carte interactive',
            onPressed: openMap,

            icon: const Icon(Icons.map_outlined, color: green),
          ),

          favoritesCounter(),

          IconButton(
            tooltip: 'Mes réservations',
            onPressed: openReservations,

            icon: const Icon(Icons.calendar_month, color: green),
          ),

          profileButton(),
        ],
      ),

      bottomNavigationBar: bottomNavigation(),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),

          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(24),

            itemCount: filteredProperties.length + 1,

            itemBuilder: (context, index) {
              if (index > 0) {
                return propertyCard(filteredProperties[index - 1]);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  welcomeCard(),

                  const SizedBox(height: 25),

                  const Text(
                    'Trouvez votre prochain chez-vous.',

                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    '${properties.length} propriétés '
                    'dans ${PropertiesData.cities.length} villes.',

                    style: const TextStyle(color: Colors.grey, fontSize: 15),
                  ),

                  const SizedBox(height: 25),

                  quickAccessButton(
                    'Rechercher un bien',
                    Icons.search,
                    openSearch,
                  ),

                  const SizedBox(height: 15),

                  mapAccessCard(),

                  const SizedBox(height: 15),

                  ListenableBuilder(
                    listenable: favoritesService,

                    builder: (context, child) {
                      return quickAccessButton(
                        'Mes favoris (${favoritesService.count})',

                        Icons.favorite,

                        favoritesReady && !savingFavorite
                            ? openFavorites
                            : null,
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  quickAccessButton(
                    'Mes réservations',
                    Icons.calendar_month,
                    openReservations,
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              buying = true;
                            });
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: buying ? green : Colors.white,

                            foregroundColor: buying ? gold : green,

                            padding: const EdgeInsets.all(16),
                          ),

                          child: const Text('Acheter'),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              buying = false;
                            });
                          },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: buying ? Colors.white : green,

                            foregroundColor: buying ? green : gold,

                            padding: const EdgeInsets.all(16),
                          ),

                          child: const Text('Louer'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  DropdownButtonFormField<String>(
                    initialValue: selectedCity,
                    isExpanded: true,

                    decoration: InputDecoration(
                      labelText: 'Choisir une ville',

                      prefixIcon: const Icon(Icons.location_city, color: green),

                      filled: true,
                      fillColor: Colors.white,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    items: [
                      const DropdownMenuItem(
                        value: 'Toutes les villes',
                        child: Text('Toutes les villes'),
                      ),

                      ...PropertiesData.cities.map(
                        (city) =>
                            DropdownMenuItem(value: city, child: Text(city)),
                      ),
                    ],

                    onChanged: (value) {
                      setState(() {
                        selectedCity = value ?? 'Toutes les villes';
                      });
                    },
                  ),

                  const SizedBox(height: 30),

                  Text(
                    buying ? 'Nos biens à vendre' : 'Nos biens à louer',

                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${filteredProperties.length} '
                    'propriétés trouvées',

                    style: const TextStyle(color: Colors.grey, fontSize: 15),
                  ),

                  const SizedBox(height: 20),

                  if (filteredProperties.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),

                      child: Center(child: Text('Aucun bien disponible.')),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
