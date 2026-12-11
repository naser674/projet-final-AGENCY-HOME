import 'package:flutter/material.dart';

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

  final List<Map<String, String>> properties = [
    {
      'name': 'La villa des Oliviers',
      'city': 'Bordeaux - Caudéran',
      'price': '685 000 €',
      'image': 'assets/images/villa.jpg',
      'surface': '145 m²',
      'rooms': '5 pièces',
      'bedrooms': '3 chambres',
      'type': 'vente',
    },
    {
      'name': "L'appartement des Chartrons",
      'city': 'Bordeaux - Chartrons',
      'price': '1 250 € / mois',
      'image': 'assets/images/appartement.jpg',
      'surface': '68 m²',
      'rooms': '2 pièces',
      'bedrooms': '2 chambres',
      'type': 'location',
    },
  ];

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
                        size: 17,
                        color: Colors.grey,
                      ),
                      Expanded(child: Text(property['city']!)),
                    ],
                  ),

                  const Divider(height: 30),

                  Wrap(
                    spacing: 15,
                    runSpacing: 8,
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
    final filteredProperties = properties
        .where(
          (property) => property['type'] == (buying ? 'vente' : 'location'),
        )
        .toList();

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
          constraints: const BoxConstraints(maxWidth: 650),

          child: ListView(
            padding: const EdgeInsets.all(24),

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
                        setState(() => buying = true);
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
                        setState(() => buying = false);
                      },
                      child: const Text('Louer'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              Text(
                buying ? 'Nos biens à vendre' : 'Nos biens à louer',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 15),

              ...filteredProperties.map(propertyCard),
            ],
          ),
        ),
      ),
    );
  }
}
