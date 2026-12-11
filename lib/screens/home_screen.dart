import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/auth_service.dart';

import 'login_screen.dart';
import 'details_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final green = const Color(0xFF12372A);
  final gold = const Color(0xFFD4AF37);

  bool buying = true;
  bool isLoggingOut = false;

  String selectedCity = 'Toutes les villes';

  final List<Map<String, String>> properties = PropertiesData.properties;

  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchScreen(properties: properties),
      ),
    );
  }

  Future<void> logout() async {
    if (isLoggingOut) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de se déconnecter.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoggingOut = false;
        });
      }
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

  Widget propertyCard(Map<String, String> property) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 8,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: () => openDetails(property),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  property['image']!,
                  height: 240,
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
                      property['type'] == 'vente' ? 'À VENDRE' : 'À LOUER',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      property['category']!,
                      style: TextStyle(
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
                    style: TextStyle(
                      color: green,
                      fontSize: 26,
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

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors.grey,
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.square_foot, color: green, size: 20),
                          const SizedBox(width: 5),
                          Text(property['surface']!),
                        ],
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.meeting_room_outlined,
                            color: green,
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          Text(property['rooms']!),
                        ],
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bed_outlined, color: green, size: 20),
                          const SizedBox(width: 5),
                          Text(property['bedrooms']!),
                        ],
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bathtub_outlined, color: green, size: 20),
                          const SizedBox(width: 5),
                          Text("${property['bathrooms']} SDB"),
                        ],
                      ),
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
      backgroundColor: const Color(0xFFF5EFE6),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5EFE6),
        automaticallyImplyLeading: false,

        title: Row(
          children: [
            Icon(Icons.home_work_rounded, color: green),
            const SizedBox(width: 10),
            Text(
              'agency home',
              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Rechercher un bien',
            onPressed: openSearch,
            icon: Icon(Icons.search, color: green),
          ),

          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: isLoggingOut ? null : logout,
            icon: isLoggingOut
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: green,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(Icons.logout, color: green),
          ),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),

          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: filteredProperties.length + 1,

            itemBuilder: (context, index) {
              if (index > 0) {
                return propertyCard(filteredProperties[index - 1]);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  const Text('Bienvenue chez Agency Home'),

                  const SizedBox(height: 10),

                  Text(
                    'Trouvez votre prochain chez-vous.',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    '${properties.length} propriétés disponibles '
                    'dans ${PropertiesData.cities.length} villes.',
                    style: const TextStyle(color: Colors.grey, fontSize: 15),
                  ),

                  const SizedBox(height: 25),

                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: green,
                      padding: const EdgeInsets.all(18),
                      side: BorderSide(color: green),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: openSearch,
                    icon: const Icon(Icons.search),
                    label: const Text(
                      'Rechercher un bien',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buying ? green : Colors.white,
                            foregroundColor: buying ? gold : green,
                            padding: const EdgeInsets.all(16),
                          ),
                          onPressed: () {
                            setState(() {
                              buying = true;
                            });
                          },
                          child: const Text('Acheter'),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buying ? Colors.white : green,
                            foregroundColor: buying ? green : gold,
                            padding: const EdgeInsets.all(16),
                          ),
                          onPressed: () {
                            setState(() {
                              buying = false;
                            });
                          },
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
                      prefixIcon: Icon(Icons.location_city, color: green),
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
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${filteredProperties.length} propriétés trouvées',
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
