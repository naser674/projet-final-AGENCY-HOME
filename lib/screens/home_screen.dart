import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final green = const Color(0xFF12372A);
  final gold = const Color(0xFFD4AF37);

  bool buying = true;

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
      'rooms': '3 pièces',
      'bedrooms': '2 chambres',
      'type': 'location',
    },
  ];

  Widget propertyCard(Map<String, String> property) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                child: Image.asset(
                  property['image']!,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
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
                    style: TextStyle(color: gold, fontWeight: FontWeight.bold),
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
              ],
            ),
          ),
        ],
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
            tooltip: 'Se déconnecter',
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.logout, color: green),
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
