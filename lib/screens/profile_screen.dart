import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/favorites_service.dart';
import '../services/settings_service.dart';

import 'favorites_screen.dart';
import 'reservations_screen.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'admin_dashboard_screen.dart';
import 'contact_screen.dart';
import 'settings_screen.dart';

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
  final settings = SettingsService.instance;

  bool isLoggingOut = false;

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get background => isDark ? const Color(0xFF121C18) : beige;

  Color get cardColor => isDark ? const Color(0xFF20332A) : Colors.white;

  Color get textColor => isDark ? gold : green;

  Color get secondaryColor => isDark ? Colors.white70 : Colors.grey.shade700;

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

  String get displayedEmail {
    if (settings.hideEmailInProfile) {
      return 'Adresse e-mail masquée';
    }

    return displayValue('email');
  }

  String displayValue(String key) {
    final value = user[key] ?? '';

    return value.isEmpty ? 'Non renseigné' : value;
  }

  void openScreen(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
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

  void openChangePassword() {
    openScreen(const ChangePasswordScreen());
  }

  void openFavorites() {
    openScreen(const FavoritesScreen());
  }

  void openReservations() {
    openScreen(const ReservationsScreen());
  }

  void openContact() {
    openScreen(const ContactScreen());
  }

  void openSettings() {
    openScreen(const SettingsScreen());
  }

  void openAdminDashboard() {
    if (!AuthService.isAdmin) return;

    openScreen(const AdminDashboardScreen());
  }

  Future<void> logout() async {
    if (isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,

        title: Text('Déconnexion', style: TextStyle(color: textColor)),

        content: Text(
          'Voulez-vous vraiment vous déconnecter ?',
          style: TextStyle(color: secondaryColor),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),

          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),

            child: const Text(
              'Se déconnecter',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || isLoggingOut) {
      return;
    }

    setState(() => isLoggingOut = true);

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
        setState(() => isLoggingOut = false);
      }
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 15),

      child: Text(
        title,

        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget informationTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),

      leading: CircleAvatar(
        backgroundColor: background,
        child: Icon(icon, color: textColor),
      ),

      title: Text(title, style: TextStyle(color: secondaryColor, fontSize: 13)),

      subtitle: Text(
        value,

        style: TextStyle(
          color: textColor,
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
        backgroundColor: background,
        child: Icon(icon, color: textColor),
      ),

      title: Text(
        title,

        style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      ),

      subtitle: Text(subtitle, style: TextStyle(color: secondaryColor)),

      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: textColor),

      onTap: onPressed,
    );
  }

  Widget profileHeader() {
    final isAdmin = AuthService.isAdmin;

    return Container(
      width: double.infinity,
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
            displayedEmail,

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

            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.person,

                  color: green,
                  size: 20,
                ),

                const SizedBox(width: 8),

                Flexible(
                  child: Text(
                    isAdmin ? 'Administrateur' : 'Client Agency Home',

                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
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

  Widget featureCard({
    required IconData icon,
    required String title,
    required String description,
    required String buttonLabel,
    required IconData buttonIcon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: green,

        borderRadius: BorderRadius.circular(22),

        border: Border.all(color: gold, width: 1.5),
      ),

      child: Column(
        children: [
          Icon(icon, size: 60, color: gold),

          const SizedBox(height: 15),

          Text(
            title,

            textAlign: TextAlign.center,

            style: const TextStyle(
              color: gold,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            description,

            textAlign: TextAlign.center,

            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,

            child: ElevatedButton.icon(
              onPressed: onPressed,

              icon: Icon(buttonIcon),

              label: Text(buttonLabel),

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

  Widget adminCard() {
    return featureCard(
      icon: Icons.admin_panel_settings_outlined,

      title: 'Espace administrateur',

      description:
          'Accédez aux statistiques, aux utilisateurs '
          'et à la gestion des annonces immobilières.',

      buttonLabel: 'Ouvrir le tableau de bord',

      buttonIcon: Icons.dashboard_outlined,

      onPressed: openAdminDashboard,
    );
  }

  Widget assistanceCard() {
    return featureCard(
      icon: Icons.support_agent,

      title: 'Besoin d’aide ?',

      description:
          'Consultez les questions fréquentes '
          'ou enregistrez une demande d’assistance.',

      buttonLabel: 'Contact et assistance',

      buttonIcon: Icons.contact_support_outlined,

      onPressed: openContact,
    );
  }

  Widget settingsCard() {
    return featureCard(
      icon: Icons.settings_outlined,

      title: 'Personnalisez votre expérience',

      description:
          'Apparence, notifications, confidentialité '
          'et gestion des données locales.',

      buttonLabel: 'Paramètres de l’application',

      buttonIcon: Icons.settings,

      onPressed: openSettings,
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
        color: cardColor,
        elevation: 3,
        clipBehavior: Clip.antiAlias,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        child: InkWell(
          onTap: onPressed,

          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                Icon(icon, color: textColor, size: 38),

                const SizedBox(height: 12),

                Text(
                  value,

                  style: TextStyle(
                    fontSize: 25,
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  title,

                  textAlign: TextAlign.center,

                  style: TextStyle(color: secondaryColor, fontSize: 14),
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
      color: cardColor,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Column(children: children),
    );
  }

  Widget footer() {
    return Column(
      children: [
        const SizedBox(height: 30),

        Icon(Icons.home_work_rounded, color: textColor, size: 45),

        const SizedBox(height: 12),

        Text(
          'Agency Home',

          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Votre partenaire immobilier',

          style: TextStyle(color: secondaryColor),
        ),

        const SizedBox(height: 10),

        Text(
          'Version 1.0.0',

          style: TextStyle(color: secondaryColor, fontSize: 12),
        ),

        const SizedBox(height: 25),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,

      builder: (context, child) {
        return Scaffold(
          backgroundColor: background,

          appBar: AppBar(
            title: const Text('Mon profil'),
            backgroundColor: green,
            foregroundColor: gold,

            actions: [
              if (AuthService.isAdmin)
                IconButton(
                  tooltip: 'Administration',

                  onPressed: openAdminDashboard,

                  icon: const Icon(Icons.admin_panel_settings),
                ),

              if (AuthService.currentUser != null) ...[
                IconButton(
                  tooltip: 'Contact et assistance',
                  onPressed: openContact,

                  icon: const Icon(Icons.support_agent),
                ),

                IconButton(
                  tooltip: 'Paramètres',
                  onPressed: openSettings,

                  icon: const Icon(Icons.settings_outlined),
                ),

                IconButton(
                  tooltip: 'Modifier mon profil',
                  onPressed: openEditProfile,

                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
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

                        if (AuthService.isAdmin) ...[
                          const SizedBox(height: 25),
                          adminCard(),
                        ],

                        sectionTitle('Mon activité'),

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

                        sectionTitle('Informations personnelles'),

                        sectionCard([
                          informationTile(
                            Icons.person_outline,
                            'Nom complet',
                            displayValue('name'),
                          ),

                          const Divider(height: 1),

                          informationTile(
                            settings.hideEmailInProfile
                                ? Icons.visibility_off_outlined
                                : Icons.email_outlined,

                            'Adresse e-mail',
                            displayedEmail,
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

                          const Divider(height: 1),

                          informationTile(
                            Icons.badge_outlined,
                            'Type de compte',

                            AuthService.isAdmin ? 'Administrateur' : 'Client',
                          ),
                        ]),

                        sectionTitle('Gestion du compte'),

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

                          const Divider(height: 1),

                          menuTile(
                            Icons.settings_outlined,
                            'Paramètres',
                            settings.themeLabel,
                            openSettings,
                          ),
                        ]),

                        sectionTitle('Mon espace immobilier'),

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

                        sectionTitle('Assistance'),

                        assistanceCard(),

                        sectionTitle('Paramètres'),

                        settingsCard(),

                        const SizedBox(height: 30),

                        OutlinedButton.icon(
                          onPressed: isLoggingOut ? null : logout,

                          icon: const Icon(Icons.logout),

                          label: Text(
                            isLoggingOut ? 'Déconnexion...' : 'Se déconnecter',
                          ),

                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,

                            padding: const EdgeInsets.all(20),

                            side: const BorderSide(color: Colors.redAccent),

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),

                        footer(),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
