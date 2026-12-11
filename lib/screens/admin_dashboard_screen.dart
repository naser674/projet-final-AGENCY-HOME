import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/auth_service.dart';

import 'details_screen.dart';
import 'add_property_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final properties = PropertiesData.properties;

  String search = '';
  String selectedCity = 'Toutes les villes';
  String selectedType = 'Tous';

  int get totalProperties => properties.length;

  int get totalSales => properties.where((p) => p['type'] == 'vente').length;

  int get totalRentals =>
      properties.where((p) => p['type'] == 'location').length;

  List<Map<String, String>> get filteredProperties {
    return properties
        .where((property) {
          final text = [
            property['name'],
            property['city'],
            property['reference'],
            property['category'],
          ].join(' ').toLowerCase();

          final matchesSearch = text.contains(search.trim().toLowerCase());

          final matchesCity =
              selectedCity == 'Toutes les villes' ||
              property['ville'] == selectedCity;

          final matchesType =
              selectedType == 'Tous' || property['type'] == selectedType;

          return matchesSearch && matchesCity && matchesType;
        })
        .toList()
        .reversed
        .toList();
  }

  Future<void> openAddProperty() async {
    if (!AuthService.isAdmin) return;

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddPropertyScreen()),
    );

    if (!mounted) return;

    setState(() {});
  }

  void openDetails(Map<String, String> property) {
    if (!AuthService.isAdmin) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(property: property),
      ),
    );
  }

  void showUsers() {
    if (!AuthService.isAdmin) return;

    final users = AuthService.getAllUsers();

    showDialog<void>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,

        title: const Text('Utilisateurs inscrits'),

        content: SizedBox(
          width: 550,
          height: 350,

          child: ListView.separated(
            itemCount: users.length,

            separatorBuilder: (context, index) => const Divider(),

            itemBuilder: (context, index) {
              final user = users[index];
              final admin = user['role'] == 'admin';

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: green,

                  child: Icon(
                    admin ? Icons.admin_panel_settings : Icons.person,
                    color: gold,
                  ),
                ),

                title: Text(user['name'] ?? ''),

                subtitle: Text(
                  "${user['email']}\n"
                  "${admin ? 'Administrateur' : 'Client'}",
                ),
              );
            },
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),

            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: green,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: gold,

            child: Icon(Icons.admin_panel_settings, color: green, size: 48),
          ),

          const SizedBox(height: 20),

          const Text(
            'Espace administrateur',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Bienvenue, ${AuthService.currentUser?['name'] ?? 'Administrateur'}",

            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),

          const SizedBox(height: 10),

          const Text(
            'Gérez votre agence immobilière Agency Home.',
            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget addPropertyCard() {
    return Container(
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: green,

        borderRadius: BorderRadius.circular(22),

        border: Border.all(color: gold, width: 2),
      ),

      child: Column(
        children: [
          const Icon(Icons.add_home_work_outlined, color: gold, size: 60),

          const SizedBox(height: 15),

          const Text(
            'Publier une nouvelle annonce',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Ajoutez un nouveau bien immobilier '
            'au catalogue Agency Home.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white, fontSize: 15),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,

            child: ElevatedButton.icon(
              onPressed: openAddProperty,

              icon: const Icon(Icons.add),

              label: const Text(
                'Ajouter une propriété',

                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: green,

                padding: const EdgeInsets.all(18),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statisticCard({
    required IconData icon,
    required String title,
    required int value,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 3,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(icon, color: color, size: 38),

              const SizedBox(height: 12),

              Text(
                '$value',

                style: const TextStyle(
                  fontSize: 32,
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                title,
                textAlign: TextAlign.center,

                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget statistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 800 ? 4 : 2;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          mainAxisSpacing: 10,
          crossAxisSpacing: 10,

          mainAxisExtent: 200,

          children: [
            statisticCard(
              icon: Icons.home_work,
              title: 'Total des propriétés',
              value: totalProperties,
              color: green,

              onTap: () {
                setState(() {
                  selectedType = 'Tous';
                });
              },
            ),

            statisticCard(
              icon: Icons.sell_outlined,
              title: 'Biens à vendre',
              value: totalSales,
              color: Colors.blue,

              onTap: () {
                setState(() {
                  selectedType = 'vente';
                });
              },
            ),

            statisticCard(
              icon: Icons.key_outlined,
              title: 'Biens à louer',
              value: totalRentals,
              color: Colors.orange,

              onTap: () {
                setState(() {
                  selectedType = 'location';
                });
              },
            ),

            statisticCard(
              icon: Icons.people_outline,
              title: 'Utilisateurs',
              value: AuthService.usersCount,
              color: Colors.purple,
              onTap: showUsers,
            ),
          ],
        );
      },
    );
  }

  Widget transactionSummary() {
    final salesRatio = totalProperties == 0
        ? 0.0
        : totalSales / totalProperties;

    final rentalRatio = totalProperties == 0
        ? 0.0
        : totalRentals / totalProperties;

    return Card(
      color: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Padding(
        padding: const EdgeInsets.all(22),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            sectionTitle('Répartition des propriétés'),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text('Ventes'),

                Text('${(salesRatio * 100).round()} %'),
              ],
            ),

            const SizedBox(height: 8),

            LinearProgressIndicator(
              value: salesRatio,
              minHeight: 12,
              color: green,
              backgroundColor: beige,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text('Locations'),

                Text('${(rentalRatio * 100).round()} %'),
              ],
            ),

            const SizedBox(height: 8),

            LinearProgressIndicator(
              value: rentalRatio,
              minHeight: 12,
              color: gold,
              backgroundColor: beige,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }

  Widget cityStatistics() {
    return Card(
      color: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            sectionTitle('Propriétés par ville'),

            const SizedBox(height: 15),

            ...PropertiesData.cities.map((city) {
              final count = properties.where((p) => p['ville'] == city).length;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),

                child: Row(
                  children: [
                    SizedBox(width: 105, child: Text(city)),

                    Expanded(
                      child: LinearProgressIndicator(
                        value: totalProperties == 0
                            ? 0.0
                            : count / totalProperties,

                        minHeight: 10,
                        color: green,
                        backgroundColor: beige,

                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    const SizedBox(width: 15),

                    Text(
                      '$count',

                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget filters() {
    return Column(
      children: [
        TextField(
          onChanged: (value) {
            setState(() {
              search = value;
            });
          },

          decoration: InputDecoration(
            hintText: 'Rechercher une propriété...',

            prefixIcon: const Icon(Icons.search, color: green),

            filled: true,
            fillColor: Colors.white,

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),

        const SizedBox(height: 15),

        DropdownButtonFormField<String>(
          initialValue: selectedCity,
          isExpanded: true,

          decoration: InputDecoration(
            labelText: 'Ville',
            filled: true,
            fillColor: Colors.white,

            prefixIcon: const Icon(Icons.location_city, color: green),

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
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

        Wrap(
          spacing: 10,

          children: [
            filterChip('Tous', 'Tous'),
            filterChip('À vendre', 'vente'),
            filterChip('À louer', 'location'),
          ],
        ),
      ],
    );
  }

  Widget filterChip(String title, String value) {
    final selected = selectedType == value;

    return ChoiceChip(
      label: Text(title),
      selected: selected,
      selectedColor: green,
      backgroundColor: Colors.white,
      showCheckmark: false,

      labelStyle: TextStyle(color: selected ? gold : green),

      onSelected: (_) {
        setState(() {
          selectedType = value;
        });
      },
    );
  }

  Widget propertyTile(Map<String, String> property) {
    return Card(
      color: Colors.white,

      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

      child: Padding(
        padding: const EdgeInsets.all(12),

        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),

              child: Image.asset(
                property['image']!,
                width: 90,
                height: 100,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stack) {
                  return Container(
                    width: 90,
                    height: 100,
                    color: beige,

                    child: const Icon(Icons.home, color: green),
                  );
                },
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    property['reference'] ?? '',

                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    property['name'] ?? '',

                    style: const TextStyle(
                      color: green,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(property['city'] ?? ''),

                  const SizedBox(height: 5),

                  Text(
                    property['price'] ?? '',

                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    property['type'] == 'vente' ? 'À vendre' : 'À louer',

                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            IconButton(
              tooltip: 'Consulter la propriété',

              onPressed: () => openDetails(property),

              icon: const Icon(Icons.visibility_outlined, color: green),
            ),
          ],
        ),
      ),
    );
  }

  Widget accessDenied() {
    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        title: const Text('Accès refusé'),
        backgroundColor: green,
        foregroundColor: gold,
      ),

      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(Icons.lock_outline, size: 85, color: Colors.red),

            const SizedBox(height: 20),

            const Text(
              'Accès réservé aux administrateurs.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Retour'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.isAdmin) {
      return accessDenied();
    }

    final results = filteredProperties;

    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        title: const Text('Tableau de bord'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          IconButton(
            tooltip: 'Ajouter une propriété',
            onPressed: openAddProperty,
            icon: const Icon(Icons.add_circle_outline),
          ),

          IconButton(
            tooltip: 'Utilisateurs',
            onPressed: showUsers,
            icon: const Icon(Icons.people_outline),
          ),

          IconButton(
            tooltip: 'Actualiser',

            onPressed: () {
              setState(() {});
            },

            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddProperty,
        tooltip: 'Ajouter une propriété',
        backgroundColor: green,
        foregroundColor: gold,
        child: const Icon(Icons.add),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),

          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),

            itemCount: results.length + 1,

            itemBuilder: (context, index) {
              if (index > 0) {
                return propertyTile(results[index - 1]);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  header(),

                  const SizedBox(height: 25),

                  addPropertyCard(),

                  const SizedBox(height: 30),

                  sectionTitle('Statistiques générales'),

                  const SizedBox(height: 15),

                  statistics(),

                  const SizedBox(height: 20),

                  transactionSummary(),

                  const SizedBox(height: 20),

                  cityStatistics(),

                  const SizedBox(height: 30),

                  OutlinedButton.icon(
                    onPressed: showUsers,

                    icon: const Icon(Icons.manage_accounts),

                    label: const Text('Consulter les utilisateurs'),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: green,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(20),
                    ),
                  ),

                  const SizedBox(height: 30),

                  sectionTitle('Gestion des propriétés'),

                  const SizedBox(height: 15),

                  filters(),

                  const SizedBox(height: 20),

                  Text(
                    '${results.length} propriétés trouvées',

                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (results.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(25),

                      child: Center(child: Text('Aucune propriété trouvée.')),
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
