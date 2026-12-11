import 'package:flutter/material.dart';

import '../data/properties_data.dart';
import '../services/auth_service.dart';

import 'details_screen.dart';
import 'add_property_screen.dart';
import 'edit_property_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : beige;

  Color get ahText => ahDark ? gold : green;

  Color get ahSurface => ahDark ? const Color(0xFF20332A) : Colors.white;

  Color get ahMuted => ahDark ? Colors.white70 : Colors.grey.shade700;

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final properties = PropertiesData.properties;

  String search = '';
  String selectedCity = 'Toutes les villes';
  String selectedType = 'Tous';
  String selectedStatus = 'Tous';

  int get totalProperties => properties.length;

  int get totalSales => properties.where((p) => p['type'] == 'vente').length;

  int get totalRentals =>
      properties.where((p) => p['type'] == 'location').length;

  int countStatus(String status) {
    return properties
        .where((p) => (p['status'] ?? 'Disponible') == status)
        .length;
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Vendu':
        return Colors.red;

      case 'Déjà loué':
        return Colors.blue;

      case 'Réservé':
        return Colors.orange.shade800;

      default:
        return green;
    }
  }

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

          final matchesStatus =
              selectedStatus == 'Tous' ||
              (property['status'] ?? 'Disponible') == selectedStatus;

          return matchesSearch && matchesCity && matchesType && matchesStatus;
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

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> openEditProperty(Map<String, String> property) async {
    if (!AuthService.isAdmin) return;

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditPropertyScreen(property: property),
      ),
    );

    if (mounted) {
      setState(() {});
    }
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
        backgroundColor: ahBg,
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

      style: TextStyle(
        color: ahText,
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

              label: const Text('Ajouter une propriété'),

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
      color: ahSurface,
      elevation: 3,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Icon(icon, color: color, size: 38),

              const SizedBox(height: 12),

              Text(
                '$value',

                style: TextStyle(
                  fontSize: 32,
                  color: ahText,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,

                  style: TextStyle(color: ahMuted, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void filterByType(String type) {
    setState(() {
      selectedType = type;
      selectedStatus = 'Tous';
    });
  }

  void filterByStatus(String status) {
    setState(() {
      selectedType = 'Tous';
      selectedStatus = status;
    });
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
              color: ahText,
              onTap: () => filterByType('Tous'),
            ),

            statisticCard(
              icon: Icons.sell_outlined,
              title: 'Annonces de vente',
              value: totalSales,
              color: Colors.blue,
              onTap: () => filterByType('vente'),
            ),

            statisticCard(
              icon: Icons.key_outlined,
              title: 'Annonces de location',
              value: totalRentals,
              color: Colors.orange,
              onTap: () => filterByType('location'),
            ),

            statisticCard(
              icon: Icons.people_outline,
              title: 'Utilisateurs',
              value: AuthService.usersCount,
              color: Colors.purple,
              onTap: showUsers,
            ),

            statisticCard(
              icon: Icons.check_circle_outline,
              title: 'Disponibles',
              value: countStatus('Disponible'),
              color: ahText,
              onTap: () => filterByStatus('Disponible'),
            ),

            statisticCard(
              icon: Icons.schedule,
              title: 'Réservés',
              value: countStatus('Réservé'),
              color: Colors.orange,
              onTap: () => filterByStatus('Réservé'),
            ),

            statisticCard(
              icon: Icons.sell,
              title: 'Vendus',
              value: countStatus('Vendu'),
              color: Colors.red,
              onTap: () => filterByStatus('Vendu'),
            ),

            statisticCard(
              icon: Icons.key,
              title: 'Déjà loués',
              value: countStatus('Déjà loué'),
              color: Colors.blue,
              onTap: () => filterByStatus('Déjà loué'),
            ),
          ],
        );
      },
    );
  }

  Widget progressLine(String title, int count, Color color) {
    final ratio = totalProperties == 0 ? 0.0 : count / totalProperties;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),

      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(title),
              Text('$count — ${(ratio * 100).round()} %'),
            ],
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: ratio,
            minHeight: 12,
            color: color,
            backgroundColor: ahBg,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget summaryCard(String title, List<Widget> children) {
    return Card(
      color: ahSurface,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Padding(
        padding: const EdgeInsets.all(22),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            sectionTitle(title),
            const SizedBox(height: 15),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget transactionSummary() {
    return summaryCard('Répartition des transactions', [
      progressLine('Ventes', totalSales, ahText),
      progressLine('Locations', totalRentals, gold),
    ]);
  }

  Widget statusSummary() {
    return summaryCard('Disponibilité des propriétés', [
      progressLine('Disponibles', countStatus('Disponible'), ahText),

      progressLine('Réservées', countStatus('Réservé'), Colors.orange),

      progressLine('Vendues', countStatus('Vendu'), Colors.red),

      progressLine('Déjà louées', countStatus('Déjà loué'), Colors.blue),
    ]);
  }

  Widget cityStatistics() {
    return summaryCard(
      'Propriétés par ville',

      PropertiesData.cities.map((city) {
        final count = properties.where((p) => p['ville'] == city).length;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),

          child: Row(
            children: [
              SizedBox(width: 105, child: Text(city)),

              Expanded(
                child: LinearProgressIndicator(
                  value: totalProperties == 0 ? 0.0 : count / totalProperties,

                  minHeight: 10,
                  color: ahText,
                  backgroundColor: ahBg,

                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(width: 15),

              Text(
                '$count',

                style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  InputDecoration filterDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: ahSurface,

      prefixIcon: Icon(icon, color: ahText),

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget filters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        TextField(
          onChanged: (value) {
            setState(() {
              search = value;
            });
          },

          decoration: filterDecoration(
            'Rechercher une propriété',
            Icons.search,
          ),
        ),

        const SizedBox(height: 15),

        DropdownButtonFormField<String>(
          initialValue: selectedCity,
          isExpanded: true,

          decoration: filterDecoration('Ville', Icons.location_city),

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

        DropdownButtonFormField<String>(
          key: ValueKey(selectedStatus),
          initialValue: selectedStatus,
          isExpanded: true,

          decoration: filterDecoration(
            'Statut de la propriété',
            Icons.fact_check_outlined,
          ),

          items: ['Tous', 'Disponible', 'Réservé', 'Vendu', 'Déjà loué'].map((
            status,
          ) {
            return DropdownMenuItem(value: status, child: Text(status));
          }).toList(),

          onChanged: (value) {
            setState(() {
              selectedStatus = value ?? 'Tous';
            });
          },
        ),

        const SizedBox(height: 15),

        Wrap(
          spacing: 10,

          children: [
            filterChip('Tous', 'Tous'),
            filterChip('Vente', 'vente'),
            filterChip('Location', 'location'),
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
      backgroundColor: ahSurface,
      showCheckmark: false,

      labelStyle: TextStyle(color: selected ? gold : ahText),

      onSelected: (_) {
        setState(() {
          selectedType = value;
        });
      },
    );
  }

  Widget statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

      decoration: BoxDecoration(
        color: statusColor(status),
        borderRadius: BorderRadius.circular(20),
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

  Widget propertyTile(Map<String, String> property) {
    final status = property['status'] ?? 'Disponible';

    return Card(
      color: ahSurface,
      margin: const EdgeInsets.only(bottom: 15),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

      child: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),

                  child: Image.asset(
                    property['image']!,
                    width: 100,
                    height: 115,
                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stack) {
                      return Container(
                        width: 100,
                        height: 115,
                        color: ahBg,

                        child: Icon(Icons.home, color: ahText),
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

                        style: TextStyle(color: ahMuted, fontSize: 12),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        property['name'] ?? '',

                        style: TextStyle(
                          color: ahText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(property['city'] ?? ''),

                      const SizedBox(height: 5),

                      Text(
                        property['price'] ?? '',

                        style: TextStyle(
                          color: ahText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(property['type'] == 'vente' ? 'Vente' : 'Location'),

                      const SizedBox(height: 10),

                      statusBadge(status),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 30),

            Wrap(
              spacing: 10,
              runSpacing: 10,

              children: [
                OutlinedButton.icon(
                  onPressed: () => openDetails(property),

                  icon: const Icon(Icons.visibility_outlined),

                  label: const Text('Consulter'),

                  style: OutlinedButton.styleFrom(foregroundColor: ahText),
                ),

                ElevatedButton.icon(
                  onPressed: () => openEditProperty(property),

                  icon: const Icon(Icons.edit_outlined),

                  label: const Text('Modifier'),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: gold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget accessDenied() {
    return Scaffold(
      backgroundColor: ahBg,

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
      backgroundColor: ahBg,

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

                  statusSummary(),

                  const SizedBox(height: 20),

                  cityStatistics(),

                  const SizedBox(height: 25),

                  OutlinedButton.icon(
                    onPressed: showUsers,

                    icon: const Icon(Icons.manage_accounts),

                    label: const Text('Consulter les utilisateurs'),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: ahText,
                      backgroundColor: ahSurface,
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

                    style: TextStyle(
                      color: ahText,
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
