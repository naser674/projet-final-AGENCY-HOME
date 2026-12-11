import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../services/property_service.dart';
import 'booking_screen.dart';

class DetailsScreen extends StatelessWidget {
  final Map<String, String> property;

  const DetailsScreen({super.key, required this.property});

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  static const mapsKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  static const demoTour = 'https://my.matterport.com/show/?m=dNskc4ofjCG';

  bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color background(BuildContext context) {
    return isDark(context) ? const Color(0xFF121C18) : beige;
  }

  Color cardColor(BuildContext context) {
    return isDark(context) ? const Color(0xFF20332A) : Colors.white;
  }

  Color textColor(BuildContext context) {
    return isDark(context) ? gold : green;
  }

  Color secondaryColor(BuildContext context) {
    return isDark(context) ? Colors.white70 : Colors.grey.shade700;
  }

  String get status => property['status'] ?? 'Disponible';

  bool get available => status == 'Disponible';

  Color get statusColor {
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

  Color statusTextColor(BuildContext context) {
    if (!isDark(context)) return statusColor;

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

  IconData get statusIcon {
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

  String get statusMessage {
    switch (status) {
      case 'Vendu':
        return 'Cette propriété a été vendue. '
            'Les réservations sont fermées.';

      case 'Déjà loué':
        return 'Cette propriété est déjà louée. '
            'Les réservations sont fermées.';

      case 'Réservé':
        return 'Cette propriété est actuellement réservée.';

      case 'Disponible':
        return 'Cette propriété est disponible. '
            'Vous pouvez réserver une visite.';

      default:
        return 'Cette propriété est indisponible.';
    }
  }

  String get location {
    final address = property['address']?.trim();

    if (address != null && address.isNotEmpty) {
      return '$address, France';
    }

    return '${property['city'] ?? ''}, France';
  }

  String get mapQuery {
    final latitude = double.tryParse(property['latitude'] ?? '');

    final longitude = double.tryParse(property['longitude'] ?? '');

    if (latitude != null &&
        longitude != null &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180) {
      return '$latitude,$longitude';
    }

    final street = property['streetAddress'];

    if (street != null && street.trim().isNotEmpty) {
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

    return 'https://my.matterport.com/show/'
        '?m=${tours[index]}&play=1&lang=fr';
  }

  void openTour(BuildContext context) {
    final tourUrl = property['tourUrl']?.trim();

    final isDemo = tourUrl == null || tourUrl.isEmpty;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VirtualTourScreen(
          url: isDemo ? demoTourForProperty() : tourUrl,
          isDemo: isDemo,
        ),
      ),
    );
  }

  void openBooking(BuildContext context) {
    final currentProperty = PropertyService.getProperty(property['id'] ?? '');

    if (currentProperty == null ||
        (currentProperty['status'] ?? 'Disponible') != 'Disponible') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,

          content: Text(
            'Cette propriété est indisponible.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );

      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(property: currentProperty),
      ),
    );
  }

  Widget sectionTitle(BuildContext context, String title) {
    return Text(
      title,

      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: textColor(context),
      ),
    );
  }

  Widget characteristic(BuildContext context, IconData icon, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(icon, color: textColor(context), size: 30),

        const SizedBox(height: 8),

        Text(
          value,

          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: secondaryColor(context),
          ),
        ),
      ],
    );
  }

  Widget actionButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback? onPressed,
  ) {
    final dark = isDark(context);

    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: dark ? gold : green,
        foregroundColor: dark ? green : gold,

        disabledBackgroundColor: dark
            ? const Color(0xFF35433D)
            : Colors.grey.shade300,

        disabledForegroundColor: dark ? Colors.white70 : Colors.grey.shade700,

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

  Widget statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(statusIcon, color: Colors.white, size: 18),

          const SizedBox(width: 8),

          Text(
            status.toUpperCase(),

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget statusCard(BuildContext context) {
    final color = statusTextColor(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: cardColor(context),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          Icon(statusIcon, color: color, size: 40),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  status,

                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  statusMessage,

                  style: TextStyle(color: secondaryColor(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingButton(BuildContext context, String label) {
    return actionButton(
      context,

      available ? label : 'Réservation indisponible',

      available ? Icons.calendar_month : Icons.lock_outline,

      available ? () => openBooking(context) : null,
    );
  }

  Widget mapPreview(BuildContext context) {
    if (mapsKey.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(25),

        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(20),
        ),

        child: Column(
          children: [
            Icon(Icons.map_outlined, size: 75, color: textColor(context)),

            const SizedBox(height: 15),

            Text(
              location,
              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 18, color: textColor(context)),
            ),

            const SizedBox(height: 10),

            Text(
              'Découvrez le quartier et ses alentours.',
              textAlign: TextAlign.center,

              style: TextStyle(color: secondaryColor(context)),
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

  Widget characteristicsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        spacing: 30,
        runSpacing: 25,

        children: [
          characteristic(
            context,
            Icons.square_foot,
            property['surface'] ?? '-',
          ),

          characteristic(
            context,
            Icons.meeting_room_outlined,
            property['rooms'] ?? '-',
          ),

          characteristic(
            context,
            Icons.bed_outlined,
            property['bedrooms'] ?? '-',
          ),

          characteristic(
            context,
            Icons.bathtub_outlined,
            "${property['bathrooms'] ?? '-'} SDB",
          ),
        ],
      ),
    );
  }

  Widget virtualTourCard(BuildContext context) {
    return Container(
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

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Explorez les différentes pièces et '
            'déplacez-vous avec votre souris.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white),
          ),

          if ((property['tourUrl'] ?? '').trim().isEmpty) ...[
            const SizedBox(height: 12),

            const Text(
              'Visite de démonstration : ce modèle '
              'ne correspond pas au bien présenté.',

              textAlign: TextAlign.center,

              style: TextStyle(color: gold),
            ),
          ],

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,

            child: ElevatedButton.icon(
              onPressed: () => openTour(context),

              icon: const Icon(Icons.view_in_ar),

              label: const Text('Commencer la visite virtuelle'),

              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: green,
                padding: const EdgeInsets.all(18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingCard(BuildContext context) {
    final color = statusTextColor(context);

    return Container(
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Icon(
            available ? Icons.event_available : Icons.event_busy,

            size: 65,
            color: color,
          ),

          const SizedBox(height: 15),

          Text(
            available ? 'Planifiez votre visite' : 'Visites indisponibles',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            available
                ? 'Consultez le calendrier et choisissez '
                      'un créneau disponible.'
                : statusMessage,

            textAlign: TextAlign.center,

            style: TextStyle(color: secondaryColor(context)),
          ),

          if (available) ...[
            const SizedBox(height: 12),

            const Text('Durée de la visite : 30 minutes'),

            const SizedBox(height: 8),

            Text(
              'Horaires simulés pour la démonstration.',

              style: TextStyle(color: secondaryColor(context)),
            ),
          ],

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,

            child: bookingButton(context, 'Voir les disponibilités'),
          ),
        ],
      ),
    );
  }

  Widget propertyImage(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),

      child: Stack(
        children: [
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              available ? Colors.transparent : Colors.black26,

              BlendMode.darken,
            ),

            child: Image.asset(
              property['image']!,
              height: 350,
              width: double.infinity,
              fit: BoxFit.cover,

              errorBuilder: (context, error, stack) {
                return Container(
                  height: 350,
                  color: cardColor(context),

                  child: Center(
                    child: Icon(
                      Icons.home_work_outlined,
                      size: 80,
                      color: textColor(context),
                    ),
                  ),
                );
              },
            ),
          ),

          Positioned(top: 20, left: 20, child: statusBadge()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buying = property['type'] == 'vente';

    return Scaffold(
      backgroundColor: background(context),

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
              propertyImage(context),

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
                      buying ? 'VENTE' : 'LOCATION',

                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Text(
                    property['category'] ?? '',

                    style: TextStyle(color: textColor(context)),
                  ),

                  Text(
                    'Annonce de démonstration',

                    style: TextStyle(color: secondaryColor(context)),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text(
                property['name'] ?? '',

                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: textColor(context),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: textColor(context)),

                  const SizedBox(width: 5),

                  Expanded(
                    child: Text(
                      location,

                      style: TextStyle(color: secondaryColor(context)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                property['price'] ?? '',

                style: TextStyle(
                  fontSize: 35,
                  color: textColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Référence : ${property['id'] ?? ''}",

                style: TextStyle(color: secondaryColor(context)),
              ),

              const SizedBox(height: 25),

              statusCard(context),

              const SizedBox(height: 20),

              bookingButton(context, 'Réserver une visite'),

              const SizedBox(height: 15),

              actionButton(
                context,
                'Visiter en 3D',
                Icons.view_in_ar,
                () => openTour(context),
              ),

              const SizedBox(height: 30),

              sectionTitle(context, 'Caractéristiques'),

              const SizedBox(height: 15),

              characteristicsCard(context),

              const SizedBox(height: 30),

              sectionTitle(context, 'Description du bien'),

              const SizedBox(height: 15),

              Text(
                property['description'] ??
                    'Découvrez cette propriété immobilière.',

                style: TextStyle(
                  fontSize: 17,
                  height: 1.7,
                  color: secondaryColor(context),
                ),
              ),

              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 20),

              sectionTitle(context, 'Visite virtuelle 3D'),

              const SizedBox(height: 15),

              virtualTourCard(context),

              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 20),

              sectionTitle(context, 'Localisation'),

              const SizedBox(height: 15),

              mapPreview(context),

              const SizedBox(height: 12),

              Text(
                'Repère GPS de démonstration. '
                'Adresse exacte non vérifiée.',

                style: TextStyle(color: secondaryColor(context), fontSize: 13),
              ),

              const SizedBox(height: 15),

              actionButton(
                context,
                'Ouvrir dans Google Maps',
                Icons.map_outlined,
                openMaps,
              ),

              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 20),

              sectionTitle(context, 'Disponibilité des visites'),

              const SizedBox(height: 15),

              bookingCard(context),

              const SizedBox(height: 30),

              const Divider(),

              ListTile(
                contentPadding: EdgeInsets.zero,

                leading: const CircleAvatar(
                  backgroundColor: green,
                  foregroundColor: gold,
                  child: Icon(Icons.person),
                ),

                title: Text(
                  'Agency Home',

                  style: TextStyle(
                    color: textColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Text(
                  'Service immobilier de démonstration',

                  style: TextStyle(color: secondaryColor(context)),
                ),
              ),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),

                icon: const Icon(Icons.arrow_back),

                label: const Text('Retour aux annonces'),

                style: OutlinedButton.styleFrom(
                  foregroundColor: textColor(context),

                  side: BorderSide(color: textColor(context)),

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
                  : 'Utilisez votre souris pour vous '
                        'déplacer dans la propriété.',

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
