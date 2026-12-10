import 'package:flutter/material.dart';

class DetailsScreen extends StatelessWidget {
  final Map<String, String> property;

  const DetailsScreen({super.key, required this.property});

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);

  Widget characteristic(IconData icon, String value) {
    return Column(
      children: [
        Icon(icon, color: green, size: 30),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final buying = property['type'] == 'vente';

    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE6),
      appBar: AppBar(
        title: const Text('Détails du bien'),
        backgroundColor: green,
        foregroundColor: gold,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Image.asset(
                  property['image']!,
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 25),

              Text(
                buying ? 'À VENDRE' : 'À LOUER',
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                property['name']!,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: Colors.grey),
                  Expanded(child: Text(property['city']!)),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                property['price']!,
                style: const TextStyle(
                  fontSize: 35,
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 25,
                  runSpacing: 20,
                  children: [
                    characteristic(Icons.square_foot, property['surface']!),
                    characteristic(
                      Icons.meeting_room_outlined,
                      property['rooms']!,
                    ),
                    characteristic(Icons.bed_outlined, property['bedrooms']!),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Description du bien',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                buying
                    ? 'Découvrez cette magnifique villa '
                          'avec piscine, jardin et terrasse. '
                          'Un cadre de vie calme et élégant, '
                          'idéal pour toute la famille.'
                    : 'Découvrez cet appartement lumineux '
                          'et chaleureux, situé dans un quartier '
                          'agréable de Bordeaux.',
                style: const TextStyle(fontSize: 16, height: 1.7),
              ),

              const SizedBox(height: 25),

              const Divider(),

              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: green,
                  foregroundColor: gold,
                  child: Text('SL'),
                ),
                title: Text('Sophie Laurent'),
                subtitle: Text('Agent immobilier - Agency Home'),
              ),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Retour aux annonces'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: green,
                  padding: const EdgeInsets.all(18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
