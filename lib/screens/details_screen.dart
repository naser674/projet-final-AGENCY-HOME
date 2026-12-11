import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'booking_screen.dart';

class DetailsScreen extends StatelessWidget {
  final Map<String, String> property;

  const DetailsScreen({super.key, required this.property});

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);

  static const mapsKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  static const demoTour = 'https://my.matterport.com/show/?m=dNskc4ofjCG';

  String get location {
    final address = property['address']?.trim();

    if (address != null && address.isNotEmpty) {
      return '$address, France';
    }

    return '${property['city'] ?? ''}, France';
  }

  String get mapQuery {
    final latitude = property['latitude'];
    final longitude = property['longitude'];

    if (latitude != null && longitude != null) {
      return '$latitude,$longitude';
    }

    final street = property['streetAddress'];

    if (street != null && street.isNotEmpty) {
      return '$street, France';
    }

    const positions = <String, String>{
      'Paris|Montmartre': '48.8867,2.3400',
      'Paris|Le Marais': '48.8578,2.3590',
      'Paris|Passy': '48.8575,2.2800',
      'Paris|Bastille': '48.8533,2.3692',
      'Paris|Montparnasse': '48.8422,2.3220',

      'Marseille|Vieux-Port': '43.2948,5.3730',
      'Marseille|Prado': '43.2690,5.3880',
      'Marseille|La Joliette': '43.3045,5.3678',
      'Marseille|Endoume': '43.2820,5.3500',
      'Marseille|Les Goudes': '43.2145,5.3430',

      'Lyon|Bellecour': '45.7578,4.8320',
      'Lyon|Croix-Rousse': '45.7745,4.8320',
      'Lyon|Confluence': '45.7395,4.8155',
      'Lyon|Part-Dieu': '45.7600,4.8580',
      'Lyon|Monplaisir': '45.7450,4.8720',

      'Bordeaux|Caudéran': '44.8510,-0.6180',
      'Bordeaux|Chartrons': '44.8535,-0.5730',
      'Bordeaux|Bastide': '44.8420,-0.5520',
      'Bordeaux|Saint-Michel': '44.8330,-0.5650',
      'Bordeaux|Centre': '44.8405,-0.5750',

      'Nice|Cimiez': '43.7190,7.2760',
      'Nice|Vieux-Nice': '43.6960,7.2760',
      'Nice|Le Port': '43.6975,7.2850',
      'Nice|Fabron': '43.6890,7.2250',
      'Nice|Libération': '43.7105,7.2610',

      'Toulouse|Capitole': '43.6045,1.4430',
      'Toulouse|Carmes': '43.5975,1.4440',
      'Toulouse|Saint-Cyprien': '43.5990,1.4280',
      'Toulouse|Compans': '43.6110,1.4350',
      'Toulouse|Minimes': '43.6210,1.4350',

      'Lille|Vieux-Lille': '50.6420,3.0630',
      'Lille|Vauban': '50.6310,3.0410',
      'Lille|Wazemmes': '50.6250,3.0500',
      'Lille|Centre': '50.6340,3.0640',
      'Lille|Fives': '50.6310,3.0910',

      'Nantes|Centre': '47.2150,-1.5560',
      'Nantes|Île de Nantes': '47.2050,-1.5500',
      'Nantes|Doulon': '47.2280,-1.5120',
      'Nantes|Chantenay': '47.2020,-1.5900',
      'Nantes|Erdre': '47.2510,-1.5350',

      'Montpellier|Antigone': '43.6080,3.8900',
      'Montpellier|Écusson': '43.6110,3.8760',
      'Montpellier|Port Marianne': '43.6010,3.9000',
      'Montpellier|Beaux-Arts': '43.6190,3.8820',
      'Montpellier|Aiguelongue': '43.6290,3.8790',

      'Strasbourg|Orangerie': '48.5920,7.7730',
      'Strasbourg|Krutenau': '48.5790,7.7560',
      'Strasbourg|Neudorf': '48.5650,7.7580',
      'Strasbourg|Robertsau': '48.6090,7.7880',
      'Strasbourg|Centre': '48.5830,7.7460',
    };

    final city = property['ville'] ?? '';
    final neighborhood = property['neighborhood'] ?? '';

    return positions['$city|$neighborhood'] ?? location;
  }

  void openMaps() {
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': mapQuery,
    });

    web.window.open(url.toString(), '_blank');
  }

  String demoTourForProperty() {
    const models = <String, List<String>>{
      'Maison': ['xHWLdL3yKLQ', 'c4bemNhdVJ5'],
      'Villa': ['YvgjewHhhM9', 'zdfhMuxrmNP'],
      'Appartement': ['kydBNhsARat', 'gPeEBt1DzsS'],
      'Studio': ['eewujkJm8bk', 'b8iDaTfmyxQ'],
      'Duplex': ['euquZ8C3WKQ', '1qGxpRRJ2GV'],
      'Penthouse': ['D3EaGsws1DM', 'oyaicKWaEQw'],
    };

    final category = property['category'] ?? 'Maison';

    final tours = models[category] ?? models['Maison']!;

    final id =
        int.tryParse(
          (property['id'] ?? '1').replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        1;

    final index = (id ~/ 6) % tours.length;

    return 'https://my.matterport.com/show/?m=${tours[index]}&play=1&lang=fr';
  }

  void openTour(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VirtualTourScreen(
          url: property['tourUrl'] ?? demoTourForProperty(),
          isDemo: property['tourUrl'] == null,
        ),
      ),
    );
  }

  void openBooking(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(property: property),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: green,
      ),
    );
  }

  Widget characteristic(IconData icon, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: green, size: 30),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget actionButton(String label, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: green,
        foregroundColor: gold,
        padding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget mapPreview() {
    if (mapsKey.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const Icon(Icons.map_outlined, size: 75, color: green),

            const SizedBox(height: 15),

            Text(
              location,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 10),

            const Text(
              'Découvrez le quartier et ses alentours.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final mapUrl = Uri.https('www.google.com', '/maps/embed/v1/place', {
      'key': mapsKey,
      'q': mapQuery,
      'zoom': '18',
      'language': 'fr',
    });

    return SizedBox(
      height: 350,
      child: HtmlElementView.fromTagName(
        tagName: 'iframe',
        onElementCreated: (element) {
          final iframe = element as web.HTMLIFrameElement;

          iframe.src = mapUrl.toString();

          iframe.referrerPolicy = 'no-referrer-when-downgrade';

          iframe.style.width = '100%';
          iframe.style.height = '100%';
          iframe.style.border = '0';

          iframe.setAttribute('title', 'Localisation Google Maps');
        },
      ),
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
          constraints: const BoxConstraints(maxWidth: 850),

          child: ListView(
            padding: const EdgeInsets.all(24),

            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Image.asset(
                  property['image']!,
                  height: 350,
                  width: double.infinity,
                  fit: BoxFit.cover,

                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 350,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.home_work_outlined,
                        size: 80,
                        color: green,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              Wrap(
                spacing: 15,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,

                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      buying ? 'À VENDRE' : 'À LOUER',
                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Text(property['category'] ?? ''),

                  const Text(
                    'Annonce de démonstration',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text(
                property['name']!,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: green),

                  const SizedBox(width: 5),

                  Expanded(child: Text(location)),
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

              const SizedBox(height: 10),

              Text(
                "Référence : ${property['id'] ?? ''}",
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 25),

              actionButton(
                'Réserver une visite',
                Icons.calendar_month,
                () => openBooking(context),
              ),

              const SizedBox(height: 15),

              actionButton(
                'Visiter en 3D',
                Icons.view_in_ar,
                () => openTour(context),
              ),

              const SizedBox(height: 30),

              sectionTitle('Caractéristiques'),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 30,
                  runSpacing: 25,
                  children: [
                    characteristic(Icons.square_foot, property['surface']!),

                    characteristic(
                      Icons.meeting_room_outlined,
                      property['rooms']!,
                    ),

                    characteristic(Icons.bed_outlined, property['bedrooms']!),

                    characteristic(
                      Icons.bathtub_outlined,
                      "${property['bathrooms'] ?? '-'} SDB",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              sectionTitle('Description du bien'),

              const SizedBox(height: 15),

              Text(
                property['description'] ??
                    'Découvrez cette propriété immobilière.',
                style: const TextStyle(fontSize: 17, height: 1.7),
              ),

              const SizedBox(height: 30),

              const Divider(),

              const SizedBox(height: 20),

              sectionTitle('Visite virtuelle 3D'),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  children: [
                    const Icon(Icons.view_in_ar, color: gold, size: 75),

                    const SizedBox(height: 15),

                    const Text(
                      'Explorez une maison en 3D',
                      style: TextStyle(
                        color: gold,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Explorez les différentes pièces, '
                      'déplacez-vous avec votre souris '
                      'et découvrez les espaces.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),

                    const SizedBox(height: 12),

                    if (property['tourUrl'] == null)
                      const Text(
                        'Visite de démonstration : '
                        'ce modèle ne correspond pas '
                        'au bien présenté.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: gold),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              actionButton(
                'Commencer la visite virtuelle',
                Icons.view_in_ar,
                () => openTour(context),
              ),

              const SizedBox(height: 30),

              const Divider(),

              const SizedBox(height: 20),

              sectionTitle('Localisation'),

              const SizedBox(height: 15),

              mapPreview(),

              const SizedBox(height: 12),

              const Text(
                'Repere GPS de demonstration. Adresse exacte non verifiee.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 15),

              actionButton(
                'Ouvrir dans Google Maps',
                Icons.map_outlined,
                openMaps,
              ),

              const SizedBox(height: 30),

              const Divider(),

              const SizedBox(height: 20),

              sectionTitle('Disponibilité des visites'),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  children: [
                    const Icon(Icons.event_available, size: 65, color: green),

                    const SizedBox(height: 15),

                    const Text(
                      'Planifiez votre visite',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: green,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Consultez le calendrier et '
                      'choisissez un créneau disponible.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    const Text('Durée de la visite : 30 minutes'),

                    const SizedBox(height: 8),

                    const Text(
                      'Horaires simulés pour la démonstration.',
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,

                      child: actionButton(
                        'Voir les disponibilités',
                        Icons.calendar_month,
                        () => openBooking(context),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              const Divider(),

              const ListTile(
                contentPadding: EdgeInsets.zero,

                leading: CircleAvatar(
                  backgroundColor: green,
                  foregroundColor: gold,
                  child: Icon(Icons.person),
                ),

                title: Text('Agency Home'),

                subtitle: Text('Service immobilier de démonstration'),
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

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

class VirtualTourScreen extends StatelessWidget {
  final String url;
  final bool isDemo;

  const VirtualTourScreen({super.key, required this.url, required this.isDemo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12372A),

      appBar: AppBar(
        title: const Text('Visite virtuelle 3D'),
        backgroundColor: const Color(0xFF12372A),
        foregroundColor: const Color(0xFFD4AF37),

        actions: [
          IconButton(
            tooltip: 'Ouvrir dans un nouvel onglet',
            icon: const Icon(Icons.open_in_new),

            onPressed: () {
              web.window.open(url, '_blank');
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),

            child: Text(
              isDemo
                  ? 'Maison de démonstration - '
                        'Utilisez votre souris pour explorer.'
                  : 'Utilisez votre souris pour '
                        'vous déplacer dans la propriété.',

              textAlign: TextAlign.center,

              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),

          Expanded(
            child: HtmlElementView.fromTagName(
              tagName: 'iframe',

              onElementCreated: (element) {
                final iframe = element as web.HTMLIFrameElement;

                iframe.src = url;

                iframe.style.width = '100%';
                iframe.style.height = '100%';
                iframe.style.border = '0';

                iframe.setAttribute('allowfullscreen', 'true');

                iframe.setAttribute('allow', 'fullscreen; xr-spatial-tracking');

                iframe.setAttribute('title', 'Visite virtuelle Matterport');
              },
            ),
          ),
        ],
      ),
    );
  }
}
