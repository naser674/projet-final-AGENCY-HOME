import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'details_screen.dart';

class SearchScreen extends StatefulWidget {
  final List<Map<String, String>> properties;

  const SearchScreen({super.key, required this.properties});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final green = const Color(0xFF12372A);
  final gold = const Color(0xFFD4AF37);

  final searchController = TextEditingController();
  final priceController = TextEditingController();

  String selectedType = 'Tous';

  List<Map<String, String>> get results {
    final search = searchController.text.trim().toLowerCase();
    final maxPrice = int.tryParse(priceController.text);

    return widget.properties.where((property) {
      final name = property['name']!.toLowerCase();
      final city = property['city']!.toLowerCase();

      final price = int.tryParse(
        property['price']!.split('€').first.replaceAll(RegExp(r'[^0-9]'), ''),
      );

      final matchesSearch = name.contains(search) || city.contains(search);

      final matchesPrice =
          maxPrice == null || (price != null && price <= maxPrice);

      final matchesType =
          selectedType == 'Tous' || property['type'] == selectedType;

      return matchesSearch && matchesPrice && matchesType;
    }).toList();
  }

  void resetFilters() {
    setState(() {
      searchController.clear();
      priceController.clear();
      selectedType = 'Tous';
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredResults = results;

    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),

      appBar: AppBar(
        title: const Text('Recherche immobilière'),
        backgroundColor: green,
        foregroundColor: gold,
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),

          child: ListView(
            padding: const EdgeInsets.all(24),

            children: [
              Text(
                'Trouvez votre bien idéal.',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 10),

              const Text('Personnalisez votre recherche selon vos besoins.'),

              const SizedBox(height: 25),

              TextField(
                controller: searchController,
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Ville ou nom du bien',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                key: ValueKey(selectedType),
                initialValue: selectedType,
                decoration: InputDecoration(
                  labelText: 'Type de transaction',
                  prefixIcon: const Icon(Icons.home_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Tous',
                    child: Text('Tous les biens'),
                  ),
                  DropdownMenuItem(value: 'vente', child: Text('Acheter')),
                  DropdownMenuItem(value: 'location', child: Text('Louer')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedType = value ?? 'Tous';
                  });
                },
              ),

              const SizedBox(height: 20),

              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Prix maximum',
                  prefixIcon: const Icon(Icons.euro),
                  helperText: selectedType == 'location'
                      ? 'Budget mensuel'
                      : 'Prix de vente ou loyer mensuel',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: green,
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(color: green),
                ),
                onPressed: resetFilters,
                icon: const Icon(Icons.refresh),
                label: const Text('Réinitialiser les filtres'),
              ),

              const SizedBox(height: 30),

              Text(
                '${filteredResults.length} bien(s) trouvé(s)',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 20),

              if (filteredResults.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 70, color: Colors.grey),
                      SizedBox(height: 15),
                      Text('Aucun bien trouvé.'),
                    ],
                  ),
                ),

              ...filteredResults.map(
                (property) => Card(
                  margin: const EdgeInsets.only(bottom: 20),
                  elevation: 5,
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailsScreen(property: property),
                        ),
                      );
                    },

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Stack(
                          children: [
                            Image.asset(
                              property['image']!,
                              height: 220,
                              width: double.infinity,
                              fit: BoxFit.cover,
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
                                  property['type'] == 'vente'
                                      ? 'À VENDRE'
                                      : 'À LOUER',
                                  style: TextStyle(
                                    color: gold,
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
                                style: TextStyle(
                                  color: green,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                property['name']!,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                  Expanded(child: Text(property['city']!)),
                                ],
                              ),

                              const Divider(height: 30),

                              Wrap(
                                spacing: 15,
                                children: [
                                  Text(property['surface']!),
                                  Text(property['rooms']!),
                                  Text(property['bedrooms']!),
                                ],
                              ),

                              const SizedBox(height: 20),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: gold,
                                    padding: const EdgeInsets.all(16),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DetailsScreen(property: property),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.visibility_outlined),
                                  label: const Text('Voir les détails'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
