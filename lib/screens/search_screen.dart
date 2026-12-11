import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/properties_data.dart';
import '../services/favorites_service.dart';

import 'details_screen.dart';
import 'favorites_screen.dart';

class SearchScreen extends StatefulWidget {
  final List<Map<String, String>> properties;

  const SearchScreen({super.key, required this.properties});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final favoritesService = FavoritesService.instance;

  final searchController = TextEditingController();
  final minPriceController = TextEditingController();
  final maxPriceController = TextEditingController();
  final surfaceController = TextEditingController();

  final GlobalKey resultsKey = GlobalKey();

  bool favoritesReady = false;
  bool savingFavorite = false;
  bool onlyFavorites = false;

  String selectedCity = 'Toutes les villes';
  String selectedType = 'Tous';
  String selectedCategory = 'Toutes les catégories';
  String selectedSort = 'Par défaut';
  String selectedStatus = 'Tous';

  int selectedBedrooms = 0;
  int selectedBathrooms = 0;
  int resetVersion = 0;

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get background => isDark ? const Color(0xFF121C18) : beige;

  Color get cardColor => isDark ? const Color(0xFF20332A) : Colors.white;

  Color get textColor => isDark ? gold : green;

  Color get secondaryColor => isDark ? Colors.white70 : Colors.grey.shade700;

  Color get primaryButtonColor => isDark ? gold : green;

  Color get primaryButtonText => isDark ? green : gold;

  List<String> get statuses => [
    'Tous',
    'Disponible',
    'Réservé',
    if (selectedType != 'location') 'Vendu',
    if (selectedType != 'vente') 'Déjà loué',
  ];

  @override
  void initState() {
    super.initState();
    loadFavorites();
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

  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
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

  int getNumber(String? value) {
    return int.tryParse((value ?? '').replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  String normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[àâä]'), 'a')
        .replaceAll(RegExp(r'[îï]'), 'i')
        .replaceAll(RegExp(r'[ôö]'), 'o')
        .replaceAll(RegExp(r'[ùûü]'), 'u')
        .replaceAll('ç', 'c');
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

  List<Map<String, String>> get results {
    final search = normalize(searchController.text);

    final minPrice = int.tryParse(minPriceController.text);

    final maxPrice = int.tryParse(maxPriceController.text);

    final minSurface = int.tryParse(surfaceController.text);

    final filtered = widget.properties
        .where((property) {
          final searchableText = normalize(
            [
              property['id'],
              property['reference'],
              property['name'],
              property['city'],
              property['neighborhood'],
              property['category'],
            ].join(' '),
          );

          final price = getNumber(property['priceValue']);

          final surface = getNumber(property['surface']);

          final bedrooms = getNumber(property['bedrooms']);

          final bathrooms = getNumber(property['bathrooms']);

          final status = property['status'] ?? 'Disponible';

          return searchableText.contains(search) &&
              (selectedCity == 'Toutes les villes' ||
                  property['ville'] == selectedCity) &&
              (selectedType == 'Tous' || property['type'] == selectedType) &&
              (selectedCategory == 'Toutes les catégories' ||
                  property['category'] == selectedCategory) &&
              (selectedStatus == 'Tous' || status == selectedStatus) &&
              (minPrice == null || price >= minPrice) &&
              (maxPrice == null || price <= maxPrice) &&
              (minSurface == null || surface >= minSurface) &&
              bedrooms >= selectedBedrooms &&
              bathrooms >= selectedBathrooms &&
              (!onlyFavorites ||
                  favoritesService.isFavorite(property['id'] ?? ''));
        })
        .toList()
        .reversed
        .toList();

    if (selectedSort == 'Prix croissant') {
      filtered.sort(
        (a, b) =>
            getNumber(a['priceValue']).compareTo(getNumber(b['priceValue'])),
      );
    }

    if (selectedSort == 'Prix décroissant') {
      filtered.sort(
        (a, b) =>
            getNumber(b['priceValue']).compareTo(getNumber(a['priceValue'])),
      );
    }

    if (selectedSort == 'Plus grande superficie') {
      filtered.sort(
        (a, b) => getNumber(b['surface']).compareTo(getNumber(a['surface'])),
      );
    }

    return filtered;
  }

  void applySearch() {
    FocusScope.of(context).unfocus();

    final minPrice = int.tryParse(minPriceController.text);

    final maxPrice = int.tryParse(maxPriceController.text);

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le prix minimum doit être inférieur '
            'ou égal au prix maximum.',
          ),
        ),
      );

      return;
    }

    setState(() {});

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final resultContext = resultsKey.currentContext;

      if (resultContext != null) {
        Scrollable.ensureVisible(
          resultContext,

          duration: const Duration(milliseconds: 500),

          curve: Curves.easeInOut,
          alignment: 0.05,
        );
      }
    });
  }

  void resetFilters() {
    setState(() {
      searchController.clear();
      minPriceController.clear();
      maxPriceController.clear();
      surfaceController.clear();

      selectedCity = 'Toutes les villes';
      selectedType = 'Tous';
      selectedCategory = 'Toutes les catégories';
      selectedSort = 'Par défaut';
      selectedStatus = 'Tous';

      selectedBedrooms = 0;
      selectedBathrooms = 0;
      onlyFavorites = false;

      resetVersion++;
    });
  }

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,

      labelStyle: TextStyle(color: secondaryColor),

      prefixIcon: Icon(icon, color: textColor),

      filled: true,
      fillColor: cardColor,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: BorderSide(color: textColor, width: 2),
      ),
    );
  }

  Widget dropdown(
    String label,
    String value,
    List<String> options,
    IconData icon,
    ValueChanged<String> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value-$resetVersion'),

      initialValue: value,
      isExpanded: true,
      dropdownColor: cardColor,

      decoration: fieldDecoration(label, icon),

      items: options.map((option) {
        return DropdownMenuItem(
          value: option,

          child: Text(
            label == 'Disponibilité' && option == 'Tous'
                ? 'Tous les statuts'
                : option,
          ),
        );
      }).toList(),

      onChanged: (value) {
        if (value != null) {
          setState(() => onChanged(value));
        }
      },
    );
  }

  Widget numberField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextField(
      controller: controller,

      keyboardType: TextInputType.number,

      inputFormatters: [FilteringTextInputFormatter.digitsOnly],

      decoration: fieldDecoration(label, icon),

      onChanged: (_) => setState(() {}),

      onSubmitted: (_) => applySearch(),
    );
  }

  Widget sectionTitle(String title, {double size = 18}) {
    return Text(
      title,

      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: size,
      ),
    );
  }

  Widget numberChoices(int selected, ValueChanged<int> onChanged) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,

      children: List.generate(6, (index) {
        final active = selected == index;

        return ChoiceChip(
          label: Text(index == 0 ? 'Tous' : '$index+'),

          selected: active,

          selectedColor: primaryButtonColor,

          backgroundColor: cardColor,

          checkmarkColor: primaryButtonText,

          labelStyle: TextStyle(color: active ? primaryButtonText : textColor),

          onSelected: (value) {
            setState(() => onChanged(value ? index : 0));
          },
        );
      }),
    );
  }

  Widget transactionButton(String label, String value) {
    final selected = selectedType == value;

    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? primaryButtonColor : cardColor,

          foregroundColor: selected ? primaryButtonText : textColor,

          padding: const EdgeInsets.all(16),
        ),

        onPressed: () {
          setState(() {
            if (selectedType != value) {
              minPriceController.clear();
              maxPriceController.clear();
            }

            selectedType = value;

            if (!statuses.contains(selectedStatus)) {
              selectedStatus = 'Tous';
            }
          });
        },

        child: Text(label),
      ),
    );
  }

  Widget favoriteButton(Map<String, String> property) {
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

          const SizedBox(width: 7),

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
                  : 'Cette propriété est réservée.',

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

  Widget characteristic(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(icon, color: textColor, size: 19),

        const SizedBox(width: 5),

        Text(value, style: TextStyle(color: secondaryColor)),
      ],
    );
  }

  Widget propertyCard(Map<String, String> property) {
    final status = property['status'] ?? 'Disponible';

    final available = status == 'Disponible';

    return Card(
      color: cardColor,

      elevation: isDark ? 2 : 5,

      margin: const EdgeInsets.only(bottom: 25),

      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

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

                    height: 260,
                    width: double.infinity,

                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stack) {
                      return Container(
                        height: 260,
                        color: background,

                        child: Center(
                          child: Icon(
                            Icons.home_work_outlined,
                            size: 75,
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
                  "${property['reference']} • "
                  "${property['category']}",

                  style: TextStyle(
                    color: secondaryColor,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  property['price']!,

                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  property['name']!,

                  style: TextStyle(
                    color: isDark ? Colors.white : green,

                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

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
                  spacing: 15,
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryButtonColor,

                      foregroundColor: primaryButtonText,

                      padding: const EdgeInsets.all(18),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    onPressed: () => openDetails(property),

                    icon: const Icon(Icons.visibility_outlined),

                    label: const Text('Voir les détails'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget searchFilters(int resultCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        sectionTitle('Trouvez votre bien idéal.', size: 32),

        const SizedBox(height: 10),

        Text(
          'Personnalisez votre recherche '
          'selon vos besoins.',

          style: TextStyle(color: secondaryColor),
        ),

        const SizedBox(height: 25),

        Row(
          children: [
            transactionButton('Tous', 'Tous'),

            const SizedBox(width: 8),

            transactionButton('Acheter', 'vente'),

            const SizedBox(width: 8),

            transactionButton('Louer', 'location'),
          ],
        ),

        const SizedBox(height: 25),

        TextField(
          controller: searchController,

          decoration: fieldDecoration(
            'Nom, référence, ville ou quartier',
            Icons.search,
          ),

          onChanged: (_) => setState(() {}),

          onSubmitted: (_) => applySearch(),
        ),

        const SizedBox(height: 20),

        dropdown(
          'Choisir une ville',
          selectedCity,
          ['Toutes les villes', ...PropertiesData.cities],
          Icons.location_city,
          (value) => selectedCity = value,
        ),

        const SizedBox(height: 20),

        dropdown(
          'Type de propriété',
          selectedCategory,
          ['Toutes les catégories', ...PropertiesData.categories],
          Icons.home_work_outlined,
          (value) => selectedCategory = value,
        ),

        const SizedBox(height: 20),

        dropdown(
          'Disponibilité',
          selectedStatus,
          statuses,
          Icons.fact_check_outlined,
          (value) => selectedStatus = value,
        ),

        const SizedBox(height: 25),

        sectionTitle('Votre budget'),

        const SizedBox(height: 8),

        Text(
          selectedType == 'location'
              ? 'Loyer mensuel en euros'
              : selectedType == 'vente'
              ? 'Prix de vente en euros'
              : 'Prix de vente ou loyer mensuel',

          style: TextStyle(color: secondaryColor),
        ),

        const SizedBox(height: 15),

        Row(
          children: [
            Expanded(
              child: numberField(
                'Prix minimum',
                minPriceController,
                Icons.euro,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: numberField(
                'Prix maximum',
                maxPriceController,
                Icons.euro,
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        sectionTitle('Superficie'),

        const SizedBox(height: 12),

        numberField(
          'Superficie minimum en m²',
          surfaceController,
          Icons.square_foot,
        ),

        const SizedBox(height: 25),

        sectionTitle('Nombre de chambres'),

        const SizedBox(height: 12),

        numberChoices(selectedBedrooms, (value) => selectedBedrooms = value),

        const SizedBox(height: 25),

        sectionTitle('Nombre de salles de bain'),

        const SizedBox(height: 12),

        numberChoices(selectedBathrooms, (value) => selectedBathrooms = value),

        const SizedBox(height: 25),

        Container(
          decoration: BoxDecoration(
            color: cardColor,

            borderRadius: BorderRadius.circular(15),
          ),

          child: SwitchListTile(
            secondary: Icon(Icons.favorite, color: textColor),

            title: Text(
              'Mes favoris uniquement',

              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            ),

            subtitle: Text(
              '${favoritesService.count} '
              'bien(s) enregistré(s)',

              style: TextStyle(color: secondaryColor),
            ),

            value: onlyFavorites,

            activeThumbColor: gold,
            activeTrackColor: green,

            onChanged: favoritesReady
                ? (value) {
                    setState(() => onlyFavorites = value);
                  }
                : null,
          ),
        ),

        const SizedBox(height: 30),

        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryButtonColor,
            foregroundColor: primaryButtonText,

            padding: const EdgeInsets.all(20),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),

          onPressed: applySearch,

          icon: const Icon(Icons.search),

          label: Text(
            'Rechercher ($resultCount)',

            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        const SizedBox(height: 15),

        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: textColor,

            padding: const EdgeInsets.all(16),

            side: BorderSide(color: textColor),
          ),

          onPressed: resetFilters,

          icon: const Icon(Icons.refresh),

          label: const Text('Réinitialiser les filtres'),
        ),

        const SizedBox(height: 30),

        const Divider(),

        const SizedBox(height: 20),

        Text(
          '$resultCount propriétés trouvées',

          key: resultsKey,

          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),

        const SizedBox(height: 20),

        dropdown(
          'Trier les résultats',
          selectedSort,
          [
            'Par défaut',
            'Prix croissant',
            'Prix décroissant',
            'Plus grande superficie',
          ],
          Icons.sort,
          (value) => selectedSort = value,
        ),

        const SizedBox(height: 25),

        if (resultCount == 0)
          Padding(
            padding: const EdgeInsets.all(30),

            child: Column(
              children: [
                Icon(Icons.search_off, size: 80, color: textColor),

                const SizedBox(height: 15),

                Text(
                  'Aucune propriété trouvée.',

                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Modifiez vos critères de recherche.',

                  textAlign: TextAlign.center,

                  style: TextStyle(color: secondaryColor),
                ),

                const SizedBox(height: 20),

                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,

                    side: BorderSide(color: textColor),
                  ),

                  onPressed: resetFilters,

                  child: const Text('Afficher toutes les propriétés'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    surfaceController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favoritesService,

      builder: (context, child) {
        final filteredResults = results;

        return Scaffold(
          backgroundColor: background,

          appBar: AppBar(
            backgroundColor: green,
            foregroundColor: gold,

            title: const Text('Recherche avancée'),

            actions: [
              IconButton(
                tooltip: 'Mes favoris',

                onPressed: favoritesReady && !savingFavorite
                    ? openFavorites
                    : null,

                icon: Badge(
                  isLabelVisible: favoritesService.count > 0,

                  label: Text(favoritesService.count.toString()),

                  child: const Icon(Icons.favorite_border),
                ),
              ),

              IconButton(
                onPressed: resetFilters,

                tooltip: 'Réinitialiser les filtres',

                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),

              child: ListView.builder(
                padding: const EdgeInsets.all(24),

                itemCount: filteredResults.length + 1,

                itemBuilder: (context, index) {
                  if (index == 0) {
                    return searchFilters(filteredResults.length);
                  }

                  return propertyCard(filteredResults[index - 1]);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
