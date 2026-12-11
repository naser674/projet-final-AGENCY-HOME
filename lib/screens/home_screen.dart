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
  String selectedStatus = 'Tous';

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get background => isDark ? const Color(0xFF121C18) : beige;

  Color get cardColor => isDark ? const Color(0xFF20332A) : Colors.white;

  Color get textColor => isDark ? gold : green;

  Color get secondaryColor => isDark ? Colors.white70 : Colors.grey.shade700;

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

      setState(() => favoritesReady = true);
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

    setState(() => savingFavorite = true);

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

            style: const TextStyle(color: Colors.white),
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
        setState(() => savingFavorite = false);
      }
    }
  }

  void openScreen(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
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
    openScreen(const MapScreen());
  }

  void openFavorites() {
    openScreen(const FavoritesScreen());
  }

  void openReservations() {
    openScreen(const ReservationsScreen());
  }

  void openSearch() {
    openScreen(SearchScreen(properties: properties));
  }

  void openDetails(Map<String, String> property) {
    openScreen(DetailsScreen(property: property));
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

  Color statusTextColor(String status) {
    if (!isDark) return statusColor(status);

    switch (status) {
      case 'Vendu':
        return Colors.red.shade200;

      case 'Déjà loué':
        return Colors.blue.shade200;

      case 'Réservé':
        return Colors.orange.shade200;

      default:
        return Colors.green.shade200;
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

  List<String> get statuses => [
    'Tous',
    'Disponible',
    'Réservé',
    if (buying) 'Vendu',
    if (!buying) 'Déjà loué',
  ];

  void changeTransaction(bool value) {
    setState(() {
      buying = value;

      if (!statuses.contains(selectedStatus)) {
        selectedStatus = 'Tous';
      }
    });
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
          Icon(statusIcon(status), color: Colors.white, size: 17),

          const SizedBox(width: 6),

          Text(
            status.toUpperCase(),

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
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
        Icon(icon, color: textColor, size: 20),

        const SizedBox(width: 5),

        Text(value, style: TextStyle(color: secondaryColor)),
      ],
    );
  }

  Widget favoriteButton(Map<String, String> property) {
    return ListenableBuilder(
      listenable: favoritesService,

      builder: (context, child) {
        final isFavorite = favoritesService.isFavorite(property['id']!);

        return CircleAvatar(
          backgroundColor: cardColor,
          radius: 24,

          child: IconButton(
            tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',

            onPressed: favoritesReady && !savingFavorite
                ? () => toggleFavorite(property)
                : null,

            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,

              color: isFavorite ? Colors.redAccent : textColor,

              size: 27,
            ),
          ),
        );
      },
    );
  }

  Widget unavailableMessage(String status) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Icon(Icons.info_outline, color: statusTextColor(status)),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              status == 'Vendu'
                  ? 'Cette propriété est vendue.'
                  : status == 'Déjà loué'
                  ? 'Cette propriété est déjà louée.'
                  : 'Cette propriété est indisponible.',

              style: TextStyle(
                color: statusTextColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget propertyCard(Map<String, String> property) {
    final status = property['status'] ?? 'Disponible';

    final available = status == 'Disponible';

    return Card(
      margin: const EdgeInsets.only(bottom: 25),
      elevation: isDark ? 2 : 5,
      color: cardColor,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),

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
                    height: 280,
                    width: double.infinity,
                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stack) {
                      return Container(
                        height: 280,
                        color: background,

                        child: Center(
                          child: Icon(
                            Icons.home_work_outlined,
                            size: 80,
                            color: textColor,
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

              Positioned(top: 15, right: 15, child: favoriteButton(property)),

              Positioned(bottom: 15, left: 15, child: statusBadge(status)),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  property['category'] ?? '',

                  style: TextStyle(
                    color: secondaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  property['price']!,

                  style: TextStyle(
                    color: textColor,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  property['name']!,

                  style: TextStyle(
                    color: isDark ? Colors.white : green,

                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: textColor,
                      size: 20,
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        property['city']!,

                        style: TextStyle(color: secondaryColor),
                      ),
                    ),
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

                if (!available) ...[
                  const SizedBox(height: 20),
                  unavailableMessage(status),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton.icon(
                    onPressed: () => openDetails(property),

                    icon: const Icon(Icons.visibility_outlined),

                    label: const Text('Voir les détails'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? gold : green,

                      foregroundColor: isDark ? green : gold,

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

            child: Icon(Icons.favorite_border, color: textColor, size: 27),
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
          backgroundColor: isDark ? gold : green,
          radius: 20,

          child: Text(
            initials,

            style: TextStyle(
              color: isDark ? green : gold,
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
        backgroundColor: cardColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.all(18),

        side: BorderSide(color: textColor),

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
            'dans ${PropertiesData.cities.length} '
            'villes françaises.',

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

  InputDecoration filterDecoration(String title, IconData icon) {
    return InputDecoration(
      labelText: title,

      labelStyle: TextStyle(color: secondaryColor),

      prefixIcon: Icon(icon, color: textColor),

      filled: true,
      fillColor: cardColor,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget transactionButton(String label, bool value) {
    final selected = buying == value;

    return Expanded(
      child: ElevatedButton(
        onPressed: () => changeTransaction(value),

        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? (isDark ? gold : green) : cardColor,

          foregroundColor: selected ? (isDark ? green : gold) : textColor,

          padding: const EdgeInsets.all(16),
        ),

        child: Text(label),
      ),
    );
  }

  Widget filters() {
    return Column(
      children: [
        Row(
          children: [
            transactionButton('Acheter', true),

            const SizedBox(width: 12),

            transactionButton('Louer', false),
          ],
        ),

        const SizedBox(height: 25),

        DropdownButtonFormField<String>(
          initialValue: selectedCity,
          isExpanded: true,

          dropdownColor: cardColor,

          decoration: filterDecoration(
            'Choisir une ville',
            Icons.location_city,
          ),

          items: ['Toutes les villes', ...PropertiesData.cities].map((city) {
            return DropdownMenuItem(value: city, child: Text(city));
          }).toList(),

          onChanged: (value) {
            setState(() {
              selectedCity = value ?? 'Toutes les villes';
            });
          },
        ),

        const SizedBox(height: 15),

        DropdownButtonFormField<String>(
          key: ValueKey('$buying-$selectedStatus'),

          initialValue: selectedStatus,
          isExpanded: true,

          dropdownColor: cardColor,

          decoration: filterDecoration(
            'Disponibilité',
            Icons.fact_check_outlined,
          ),

          items: statuses.map((status) {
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
        ),
      ],
    );
  }

  Widget heading(String title, {double size = 24}) {
    return Text(
      title,

      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    );
  }

  Widget homeHeader(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        welcomeCard(),

        const SizedBox(height: 25),

        heading('Trouvez votre prochain chez-vous.', size: 32),

        const SizedBox(height: 12),

        Text(
          '${properties.length} propriétés '
          'dans ${PropertiesData.cities.length} villes.',

          style: TextStyle(color: secondaryColor, fontSize: 15),
        ),

        const SizedBox(height: 25),

        quickAccessButton('Rechercher un bien', Icons.search, openSearch),

        const SizedBox(height: 15),

        mapAccessCard(),

        const SizedBox(height: 15),

        ListenableBuilder(
          listenable: favoritesService,

          builder: (context, child) {
            return quickAccessButton(
              'Mes favoris (${favoritesService.count})',

              Icons.favorite,

              favoritesReady && !savingFavorite ? openFavorites : null,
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

        filters(),

        const SizedBox(height: 30),

        heading(buying ? 'Nos annonces de vente' : 'Nos annonces de location'),

        const SizedBox(height: 8),

        Text(
          '$count propriétés trouvées',

          style: TextStyle(color: secondaryColor, fontSize: 15),
        ),

        const SizedBox(height: 20),

        if (count == 0)
          Padding(
            padding: const EdgeInsets.all(30),

            child: Center(
              child: Text(
                'Aucune propriété correspondante.',

                style: TextStyle(color: secondaryColor),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProperties = properties
        .where((property) {
          final matchesType =
              property['type'] == (buying ? 'vente' : 'location');

          final matchesCity =
              selectedCity == 'Toutes les villes' ||
              property['ville'] == selectedCity;

          final matchesStatus =
              selectedStatus == 'Tous' ||
              (property['status'] ?? 'Disponible') == selectedStatus;

          return matchesType && matchesCity && matchesStatus;
        })
        .toList()
        .reversed
        .toList();

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: textColor,
        automaticallyImplyLeading: false,

        title: Row(
          children: [
            Icon(Icons.home_work_rounded, color: textColor),

            const SizedBox(width: 10),

            Flexible(
              child: Text(
                'agency home',
                overflow: TextOverflow.ellipsis,

                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Rechercher un bien',
            onPressed: openSearch,

            icon: Icon(Icons.search, color: textColor),
          ),

          IconButton(
            tooltip: 'Carte interactive',
            onPressed: openMap,

            icon: Icon(Icons.map_outlined, color: textColor),
          ),

          favoritesCounter(),

          IconButton(
            tooltip: 'Mes réservations',
            onPressed: openReservations,

            icon: Icon(Icons.calendar_month, color: textColor),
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
              if (index == 0) {
                return homeHeader(filteredProperties.length);
              }

              return propertyCard(filteredProperties[index - 1]);
            },
          ),
        ),
      ),
    );
  }
}
