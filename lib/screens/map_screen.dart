import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:web/web.dart' as web;

import '../data/properties_data.dart';
import 'details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : beige;

  Color get ahText => ahDark ? gold : green;

  Color get ahSurface => ahDark ? const Color(0xFF20332A) : Colors.white;

  Color get ahMuted => ahDark ? Colors.white70 : Colors.grey.shade700;

  Color ahStatus(Color color) =>
      ahDark ? Color.lerp(color, Colors.white, 0.55)! : color;

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final mapController = MapController();
  final properties = PropertiesData.properties;

  String selectedCity = 'Toutes les villes';
  String selectedType = 'Tous';
  String selectedStatus = 'Tous';

  bool mapReady = false;

  static final cityCenters = <String, LatLng>{
    'Paris': const LatLng(48.8566, 2.3522),
    'Marseille': const LatLng(43.2965, 5.3698),
    'Lyon': const LatLng(45.7640, 4.8357),
    'Bordeaux': const LatLng(44.8378, -0.5792),
    'Nice': const LatLng(43.7102, 7.2620),
    'Toulouse': const LatLng(43.6047, 1.4442),
    'Lille': const LatLng(50.6292, 3.0573),
    'Nantes': const LatLng(47.2184, -1.5536),
    'Montpellier': const LatLng(43.6108, 3.8767),
    'Strasbourg': const LatLng(48.5734, 7.7521),
  };

  static final positions = <String, LatLng>{
    'Paris|Montmartre': const LatLng(48.8867, 2.3400),
    'Paris|Le Marais': const LatLng(48.8578, 2.3590),
    'Paris|Passy': const LatLng(48.8575, 2.2800),
    'Paris|Bastille': const LatLng(48.8533, 2.3692),
    'Paris|Montparnasse': const LatLng(48.8422, 2.3220),

    'Marseille|Vieux-Port': const LatLng(43.2948, 5.3730),
    'Marseille|Prado': const LatLng(43.2690, 5.3880),
    'Marseille|La Joliette': const LatLng(43.3045, 5.3678),
    'Marseille|Endoume': const LatLng(43.2820, 5.3500),
    'Marseille|Les Goudes': const LatLng(43.2145, 5.3430),

    'Lyon|Bellecour': const LatLng(45.7578, 4.8320),
    'Lyon|Croix-Rousse': const LatLng(45.7745, 4.8320),
    'Lyon|Confluence': const LatLng(45.7395, 4.8155),
    'Lyon|Part-Dieu': const LatLng(45.7600, 4.8580),
    'Lyon|Monplaisir': const LatLng(45.7450, 4.8720),

    'Bordeaux|Caudéran': const LatLng(44.8510, -0.6180),
    'Bordeaux|Chartrons': const LatLng(44.8535, -0.5730),
    'Bordeaux|Bastide': const LatLng(44.8420, -0.5520),
    'Bordeaux|Saint-Michel': const LatLng(44.8330, -0.5650),
    'Bordeaux|Centre': const LatLng(44.8405, -0.5750),

    'Nice|Cimiez': const LatLng(43.7190, 7.2760),
    'Nice|Vieux-Nice': const LatLng(43.6960, 7.2760),
    'Nice|Le Port': const LatLng(43.6975, 7.2850),
    'Nice|Fabron': const LatLng(43.6890, 7.2250),
    'Nice|Libération': const LatLng(43.7105, 7.2610),

    'Toulouse|Capitole': const LatLng(43.6045, 1.4430),
    'Toulouse|Carmes': const LatLng(43.5975, 1.4440),
    'Toulouse|Saint-Cyprien': const LatLng(43.5990, 1.4280),
    'Toulouse|Compans': const LatLng(43.6110, 1.4350),
    'Toulouse|Minimes': const LatLng(43.6210, 1.4350),

    'Lille|Vieux-Lille': const LatLng(50.6420, 3.0630),
    'Lille|Vauban': const LatLng(50.6310, 3.0410),
    'Lille|Wazemmes': const LatLng(50.6250, 3.0500),
    'Lille|Centre': const LatLng(50.6340, 3.0640),
    'Lille|Fives': const LatLng(50.6310, 3.0910),

    'Nantes|Centre': const LatLng(47.2150, -1.5560),
    'Nantes|Île de Nantes': const LatLng(47.2050, -1.5500),
    'Nantes|Doulon': const LatLng(47.2280, -1.5120),
    'Nantes|Chantenay': const LatLng(47.2020, -1.5900),
    'Nantes|Erdre': const LatLng(47.2510, -1.5350),

    'Montpellier|Antigone': const LatLng(43.6080, 3.8900),
    'Montpellier|Écusson': const LatLng(43.6110, 3.8760),
    'Montpellier|Port Marianne': const LatLng(43.6010, 3.9000),
    'Montpellier|Beaux-Arts': const LatLng(43.6190, 3.8820),
    'Montpellier|Aiguelongue': const LatLng(43.6290, 3.8790),

    'Strasbourg|Orangerie': const LatLng(48.5920, 7.7730),
    'Strasbourg|Krutenau': const LatLng(48.5790, 7.7560),
    'Strasbourg|Neudorf': const LatLng(48.5650, 7.7580),
    'Strasbourg|Robertsau': const LatLng(48.6090, 7.7880),
    'Strasbourg|Centre': const LatLng(48.5830, 7.7460),
  };

  List<String> get statuses => [
    'Tous',
    'Disponible',
    'Réservé',
    if (selectedType != 'location') 'Vendu',
    if (selectedType != 'vente') 'Déjà loué',
  ];

  Color statusColor(String status) {
    switch (status) {
      case 'Vendu':
        return Colors.red.shade800;
      case 'Déjà loué':
        return Colors.blue.shade800;
      case 'Réservé':
        return Colors.orange.shade900;
      case 'Disponible':
        return green;
      default:
        return Colors.blueGrey.shade800;
    }
  }

  List<Map<String, String>> get filteredProperties {
    return properties
        .where((property) {
          final matchesCity =
              selectedCity == 'Toutes les villes' ||
              property['ville'] == selectedCity;

          final matchesType =
              selectedType == 'Tous' || property['type'] == selectedType;

          final matchesStatus =
              selectedStatus == 'Tous' ||
              (property['status'] ?? 'Disponible') == selectedStatus;

          return matchesCity && matchesType && matchesStatus;
        })
        .toList()
        .reversed
        .toList();
  }

  LatLng? getPosition(Map<String, String> property) {
    final city = property['ville'] ?? '';
    final neighborhood = property['neighborhood'] ?? '';

    if (selectedCity == 'Toutes les villes') {
      return cityCenters[city];
    }

    final latitude = double.tryParse(property['latitude'] ?? '');

    final longitude = double.tryParse(property['longitude'] ?? '');

    if (latitude != null &&
        longitude != null &&
        latitude.isFinite &&
        longitude.isFinite &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180) {
      return LatLng(latitude, longitude);
    }

    return positions['$city|$neighborhood'] ?? cityCenters[city];
  }

  void changeCity(String? city) {
    if (city == null) return;

    setState(() => selectedCity = city);
    recenterMap();
  }

  void recenterMap() {
    if (!mapReady) return;

    if (selectedCity == 'Toutes les villes') {
      mapController.move(const LatLng(46.6034, 1.8883), 5.7);
    } else {
      final center = cityCenters[selectedCity];

      if (center != null) {
        mapController.move(center, 12);
      }
    }
  }

  void changeZoom(double amount) {
    if (!mapReady) return;

    final camera = mapController.camera;

    mapController.move(
      camera.center,
      (camera.zoom + amount).clamp(4.0, 18.0).toDouble(),
    );
  }

  void resetFilters() {
    setState(() {
      selectedCity = 'Toutes les villes';
      selectedType = 'Tous';
      selectedStatus = 'Tous';
    });

    recenterMap();
  }

  Widget statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

      decoration: BoxDecoration(
        color: statusColor(status),
        borderRadius: BorderRadius.circular(15),
      ),

      child: Text(
        status,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> showProperties(List<Map<String, String>> group) async {
    final property = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ahBg,

      constraints: const BoxConstraints(maxWidth: 750),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),

      builder: (sheetContext) {
        return SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.65,

          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),

                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${group.length} propriété(s)',

                        style: TextStyle(
                          color: ahText,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),

                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: group.length,

                  itemBuilder: (context, index) {
                    final property = group[index];

                    final status = property['status'] ?? 'Disponible';

                    return Card(
                      color: ahSurface,

                      margin: const EdgeInsets.only(bottom: 15),

                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),

                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),

                          child: Image.asset(
                            property['image']!,
                            width: 85,
                            height: 80,
                            fit: BoxFit.cover,

                            errorBuilder: (context, error, stack) {
                              return SizedBox(
                                width: 85,

                                child: Icon(Icons.home, color: ahText),
                              );
                            },
                          ),
                        ),

                        title: Text(
                          property['price'] ?? '',

                          style: TextStyle(
                            color: ahText,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(property['name'] ?? ''),
                            Text(property['city'] ?? ''),
                            Text(property['surface'] ?? ''),
                            Text(property['reference'] ?? ''),

                            const SizedBox(height: 8),

                            statusBadge(status),
                          ],
                        ),

                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: ahText,
                          size: 16,
                        ),

                        onTap: () {
                          Navigator.pop(sheetContext, property);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (property == null || !mounted) return;

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: property),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  List<Marker> buildMarkers() {
    final groups = <String, List<Map<String, String>>>{};

    final coordinates = <String, LatLng>{};

    for (final property in filteredProperties) {
      final position = getPosition(property);

      if (position == null) continue;

      final key = '${position.latitude},${position.longitude}';

      coordinates[key] = position;

      groups.putIfAbsent(key, () => []);
      groups[key]!.add(property);
    }

    return groups.entries.map((entry) {
      final group = entry.value;

      final groupStatuses = group
          .map((property) => property['status'] ?? 'Disponible')
          .toSet();

      final markerColor = groupStatuses.length == 1
          ? statusColor(groupStatuses.first)
          : statusColor('Mixte');

      final label = group.length == 1
          ? group.first['price'] ?? ''
          : '${group.length} biens';

      return Marker(
        point: coordinates[entry.key]!,
        width: 135,
        height: 65,

        child: GestureDetector(
          onTap: () => showProperties(group),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: markerColor,

                  borderRadius: BorderRadius.circular(15),

                  border: Border.all(color: gold, width: 2),

                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 5),
                  ],
                ),

                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),

              Icon(Icons.location_on, color: markerColor, size: 23),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget transactionButton(String title, String value) {
    final selected = selectedType == value;

    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            selectedType = value;

            if (!statuses.contains(selectedStatus)) {
              selectedStatus = 'Tous';
            }
          });
        },

        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? green : ahSurface,

          foregroundColor: selected ? gold : ahText,

          padding: const EdgeInsets.all(14),
        ),

        child: Text(title),
      ),
    );
  }

  Widget zoomButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return Material(
      color: ahSurface,
      elevation: 4,

      borderRadius: BorderRadius.circular(12),

      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: ahText),
      ),
    );
  }

  InputDecoration filterDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: ahText),
      filled: true,
      fillColor: ahSurface,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget legendItem(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        Icon(Icons.circle, size: 12, color: ahStatus(color)),

        const SizedBox(width: 5),

        Text(title, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget legend() {
    return Wrap(
      spacing: 15,
      runSpacing: 8,

      children: [
        legendItem('Disponible', statusColor('Disponible')),

        legendItem('Réservé', statusColor('Réservé')),

        legendItem('Vendu', statusColor('Vendu')),

        legendItem('Déjà loué', statusColor('Déjà loué')),

        legendItem('Statuts mixtes', statusColor('Mixte')),
      ],
    );
  }

  Widget filters() {
    return Padding(
      padding: const EdgeInsets.all(15),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          Text(
            'Explorez nos propriétés',

            style: TextStyle(
              color: ahText,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            key: ValueKey(selectedCity),
            initialValue: selectedCity,
            isExpanded: true,

            decoration: filterDecoration(
              'Choisir une ville',
              Icons.location_city,
            ),

            items: ['Toutes les villes', ...PropertiesData.cities].map((city) {
              return DropdownMenuItem(value: city, child: Text(city));
            }).toList(),

            onChanged: changeCity,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              transactionButton('Tous', 'Tous'),
              const SizedBox(width: 8),
              transactionButton('Acheter', 'vente'),
              const SizedBox(width: 8),
              transactionButton('Louer', 'location'),
            ],
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            key: ValueKey('$selectedType-$selectedStatus'),

            initialValue: selectedStatus,
            isExpanded: true,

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

          const SizedBox(height: 12),

          Text(
            '${filteredProperties.length} propriétés',

            style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          legend(),

          const SizedBox(height: 8),

          Text(
            'Positions indicatives. Sélectionnez une '
            'ville pour explorer ses quartiers.',

            style: TextStyle(color: ahMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,

      appBar: AppBar(
        title: const Text('Carte des propriétés'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          IconButton(
            tooltip: 'Réinitialiser les filtres',
            onPressed: resetFilters,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.5,
                ),

                child: SingleChildScrollView(child: filters()),
              ),

              Expanded(
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: mapController,

                      options: MapOptions(
                        initialCenter: const LatLng(46.6034, 1.8883),

                        initialZoom: 5.7,
                        minZoom: 4,
                        maxZoom: 18,

                        onMapReady: () {
                          mapReady = true;
                        },
                      ),

                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                          userAgentPackageName: 'com.agencyhome.app',
                        ),

                        MarkerLayer(markers: buildMarkers()),
                      ],
                    ),

                    if (filteredProperties.isEmpty)
                      Positioned(
                        top: 15,
                        left: 15,
                        right: 75,

                        child: Card(
                          color: ahSurface,

                          child: Padding(
                            padding: const EdgeInsets.all(15),

                            child: Column(
                              children: [
                                Icon(Icons.search_off, color: ahText, size: 35),

                                const SizedBox(height: 8),

                                const Text(
                                  'Aucune propriété trouvée.',
                                  textAlign: TextAlign.center,
                                ),

                                TextButton(
                                  onPressed: resetFilters,

                                  child: const Text('Réinitialiser'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    Positioned(
                      top: 15,
                      right: 15,

                      child: Column(
                        children: [
                          zoomButton(
                            Icons.add,
                            'Zoom avant',
                            () => changeZoom(1),
                          ),

                          const SizedBox(height: 8),

                          zoomButton(
                            Icons.remove,
                            'Zoom arrière',
                            () => changeZoom(-1),
                          ),

                          const SizedBox(height: 8),

                          zoomButton(
                            Icons.my_location,
                            'Recentrer la carte',
                            recenterMap,
                          ),
                        ],
                      ),
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,

                      child: Material(
                        color: ahSurface,

                        child: InkWell(
                          onTap: () {
                            web.window.open(
                              'https://www.openstreetmap.org/copyright',
                              '_blank',
                            );
                          },

                          child: Padding(
                            padding: const EdgeInsets.all(6),

                            child: Text(
                              '© OpenStreetMap contributors',

                              style: TextStyle(fontSize: 11, color: ahText),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
