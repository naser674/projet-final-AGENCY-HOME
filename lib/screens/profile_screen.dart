import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/favorites_service.dart';

import 'favorites_screen.dart';
import 'reservations_screen.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final favoritesService = FavoritesService.instance;

  bool isLoggingOut = false;

  Map<String, String> get user => AuthService.currentUser ?? {};

  String get initials {
    final name = (user['name'] ?? '').trim();

    if (name.isEmpty) return 'AH';

    return name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
  }

  String get memberSince {
    final date = DateTime.tryParse(user['createdAt'] ?? '');

    if (date == null) return 'Non renseignée';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String displayValue(String key) {
    final value = user[key] ?? '';

    return value.isEmpty ? 'Non renseigné' : value;
  }

  Future<void> openEditProfile() async {
    final updated = await Navigator.push<bool>(
      context,

      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    );

    if (updated == true && mounted) {
      setState(() {});
    }
  }

  Future<void> openChangePassword() async {
    await Navigator.push(
      context,

      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }

  void openFavorites() {
    Navigator.push(
      context,

      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  void openReservations() {
    Navigator.push(
      context,

      MaterialPageRoute(builder: (context) => const ReservationsScreen()),
    );
  }

  Future<void> logout() async {
    if (isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,

        title: const Text('Déconnexion'),

        content: const Text('Voulez-vous vraiment vous déconnecter ?'),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },

            child: const Text('Annuler'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            child: const Text(
              'Se déconnecter',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || isLoggingOut) {
      return;
    }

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
    } catch (_) {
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

  Widget sectionTitle(String title) {
    return Text(
      title,

      style: const TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.bold,
        color: green,
      ),
    );
  }

  Widget informationTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),

      leading: CircleAvatar(
        backgroundColor: beige,

        child: Icon(icon, color: green),
      ),

      title: Text(
        title,

        style: const TextStyle(color: Colors.grey, fontSize: 13),
      ),

      subtitle: Text(
        value,

        style: const TextStyle(
          color: green,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onPressed,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),

      leading: CircleAvatar(
        backgroundColor: beige,

        child: Icon(icon, color: green),
      ),

      title: Text(
        title,

        style: const TextStyle(color: green, fontWeight: FontWeight.bold),
      ),

      subtitle: Text(subtitle),

      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: green),

      onTap: onPressed,
    );
  }

  Widget profileHeader() {
    return Container(
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        children: [
          CircleAvatar(
            radius: 57,
            backgroundColor: gold,

            child: CircleAvatar(
              radius: 53,
              backgroundColor: beige,

              child: Text(
                initials,

                style: const TextStyle(
                  color: green,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            user['name'] ?? 'Utilisateur',

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: gold,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            user['email'] ?? '',

            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),

            decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.circular(25),
            ),

            child: const Text(
              'Client Agency Home',

              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 25),

          OutlinedButton.icon(
            onPressed: openEditProfile,

            icon: const Icon(Icons.edit_outlined),

            label: const Text('Modifier mon profil'),

            style: OutlinedButton.styleFrom(
              foregroundColor: gold,

              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),

              side: const BorderSide(color: gold),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget activityCard(
    IconData icon,
    String title,
    String value,
    VoidCallback onPressed,
  ) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 3,
        clipBehavior: Clip.antiAlias,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        child: InkWell(
          onTap: onPressed,

          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                Icon(icon, color: green, size: 38),

                const SizedBox(height: 12),

                Text(
                  value,

                  style: const TextStyle(
                    fontSize: 25,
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
      ),
    );
  }

  Widget sectionCard(List<Widget> children) {
    return Card(
      color: Colors.white,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Column(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        title: const Text('Mon profil'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          if (AuthService.currentUser != null)
            IconButton(
              tooltip: 'Modifier mon profil',
              onPressed: openEditProfile,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),

      body: AuthService.currentUser == null
          ? Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,

                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),

                    (route) => false,
                  );
                },

                child: const Text('Se connecter'),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),

                child: ListView(
                  padding: const EdgeInsets.all(24),

                  children: [
                    profileHeader(),

                    const SizedBox(height: 30),

                    sectionTitle('Mon activité'),

                    const SizedBox(height: 15),

                    ListenableBuilder(
                      listenable: favoritesService,

                      builder: (context, child) {
                        return Row(
                          children: [
                            activityCard(
                              Icons.favorite,
                              'Mes favoris',
                              '${favoritesService.count}',
                              openFavorites,
                            ),

                            const SizedBox(width: 12),

                            activityCard(
                              Icons.calendar_month,
                              'Mes réservations',
                              'Visites',
                              openReservations,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    sectionTitle('Informations personnelles'),

                    const SizedBox(height: 15),

                    sectionCard([
                      informationTile(
                        Icons.person_outline,
                        'Nom complet',
                        displayValue('name'),
                      ),

                      const Divider(height: 1),

                      informationTile(
                        Icons.email_outlined,
                        'Adresse e-mail',
                        displayValue('email'),
                      ),

                      const Divider(height: 1),

                      informationTile(
                        Icons.phone_outlined,
                        'Téléphone',
                        displayValue('phone'),
                      ),

                      const Divider(height: 1),

                      informationTile(
                        Icons.home_outlined,
                        'Adresse',
                        displayValue('address'),
                      ),

                      const Divider(height: 1),

                      informationTile(
                        Icons.location_city,
                        'Ville',
                        displayValue('city'),
                      ),

                      const Divider(height: 1),

                      informationTile(
                        Icons.calendar_today,
                        'Membre depuis',
                        memberSince,
                      ),
                    ]),

                    const SizedBox(height: 30),

                    sectionTitle('Gestion du compte'),

                    const SizedBox(height: 15),

                    sectionCard([
                      menuTile(
                        Icons.edit_outlined,
                        'Modifier mon profil',
                        'Nom, téléphone et adresse',
                        openEditProfile,
                      ),

                      const Divider(height: 1),

                      menuTile(
                        Icons.lock_reset,
                        'Modifier mon mot de passe',
                        'Sécurité de mon compte',
                        openChangePassword,
                      ),
                    ]),

                    const SizedBox(height: 30),

                    sectionTitle('Mon espace immobilier'),

                    const SizedBox(height: 15),

                    sectionCard([
                      menuTile(
                        Icons.favorite_border,
                        'Mes favoris',
                        'Mes propriétés préférées',
                        openFavorites,
                      ),

                      const Divider(height: 1),

                      menuTile(
                        Icons.event_available,
                        'Mes réservations',
                        'Consulter et gérer mes visites',
                        openReservations,
                      ),
                    ]),

                    const SizedBox(height: 30),

                    OutlinedButton.icon(
                      onPressed: isLoggingOut ? null : logout,

                      icon: const Icon(Icons.logout),

                      label: Text(
                        isLoggingOut ? 'Déconnexion...' : 'Se déconnecter',
                      ),

                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,

                        padding: const EdgeInsets.all(20),

                        side: const BorderSide(color: Colors.red),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Agency Home',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Votre partenaire immobilier',
                      textAlign: TextAlign.center,

                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Version 1.0.0',
                      textAlign: TextAlign.center,

                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
    );
  }
}
