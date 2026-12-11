import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/settings_service.dart';
import '../services/auth_service.dart';
import '../services/favorites_service.dart';

import 'contact_screen.dart';
import 'change_password_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final settings = SettingsService.instance;

  final prefs = SharedPreferencesAsync();

  bool isProcessing = false;

  bool get isDark {
    if (settings.themeMode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }

    return settings.themeMode == ThemeMode.dark;
  }

  Color get background => isDark ? const Color(0xFF121C18) : beige;

  Color get cardColor => isDark ? const Color(0xFF20332A) : Colors.white;

  Color get textColor => isDark ? gold : green;

  Color get secondaryColor => isDark ? Colors.white70 : Colors.grey.shade700;

  bool get isBusy => settings.isSaving || isProcessing;

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: green,

        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> savePreference(Future<void> Function() action) async {
    if (isBusy) return;

    try {
      await action();
    } catch (_) {
      showMessage('Impossible de sauvegarder les paramètres.');
    }
  }

  Future<bool> confirmAction(
    String title,
    String message,
    String buttonLabel,
  ) async {
    final result = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,

        title: Text(title, style: TextStyle(color: textColor)),

        content: Text(message, style: TextStyle(color: secondaryColor)),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),

            child: Text('Annuler', style: TextStyle(color: textColor)),
          ),

          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),

            child: Text(buttonLabel, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    return result == true;
  }

  Future<void> resetSettings() async {
    final confirmed = await confirmAction(
      'Réinitialiser les paramètres',
      'Voulez-vous restaurer les préférences '
          'par défaut ? Vos propriétés, votre compte '
          'et vos réservations seront conservés.',
      'Réinitialiser',
    );

    if (!confirmed || !mounted || isBusy) return;

    try {
      await settings.resetPreferences();

      showMessage('Les paramètres ont été réinitialisés.');
    } catch (_) {
      showMessage('Impossible de réinitialiser les paramètres.');
    }
  }

  Future<void> clearFavorites() async {
    final confirmed = await confirmAction(
      'Supprimer les favoris',
      'Toutes les propriétés enregistrées dans '
          'les favoris de ce navigateur seront '
          'supprimées. Les annonces immobilières '
          'seront conservées.',
      'Supprimer',
    );

    if (!confirmed || !mounted || isBusy) return;

    setState(() => isProcessing = true);

    try {
      await FavoritesService.instance.clearFavorites();

      showMessage('Les favoris ont été supprimés.');
    } catch (_) {
      showMessage('Impossible de supprimer les favoris.');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> clearContactHistory() async {
    final email = AuthService.currentUser?['email'];

    if (email == null || email.isEmpty) {
      showMessage('Vous devez être connecté.');
      return;
    }

    final confirmed = await confirmAction(
      'Supprimer mes demandes',
      'Votre historique local de demandes '
          'd’assistance sera définitivement effacé.',
      'Supprimer',
    );

    if (!confirmed || !mounted || isBusy) return;

    setState(() => isProcessing = true);

    try {
      await prefs.remove('agency_home_contact_$email');

      showMessage('Votre historique a été supprimé.');
    } catch (_) {
      showMessage('Impossible de supprimer votre historique.');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  void openContact() {
    Navigator.push(
      context,

      MaterialPageRoute(builder: (context) => const ContactScreen()),
    );
  }

  void openChangePassword() {
    Navigator.push(
      context,

      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }

  Future<void> showInformation(String title, String content) async {
    await showDialog<void>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,

        title: Text(
          title,

          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),

        content: SingleChildScrollView(
          child: SelectableText(
            content,

            style: TextStyle(color: secondaryColor, fontSize: 15, height: 1.6),
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),

            child: Text('Fermer', style: TextStyle(color: textColor)),
          ),
        ],
      ),
    );
  }

  void showPrivacyPolicy() {
    showInformation(
      'Politique de confidentialité',

      '1. Collecte des données\n'
          'Agency Home utilise les informations '
          'fournies lors de la création du compte.\n\n'
          '2. Stockage local\n'
          'Les comptes, favoris, réservations, annonces '
          'et préférences sont enregistrés localement '
          'dans votre navigateur ou appareil.\n\n'
          '3. Sécurité\n'
          'Les mots de passe sont protégés par '
          'hachage. Cette application de démonstration '
          'ne dispose pas de serveur sécurisé distant.\n\n'
          '4. Confidentialité du profil\n'
          'Vous pouvez masquer votre adresse e-mail '
          'dans votre profil. Cette option ne supprime '
          'pas votre adresse du stockage local.\n\n'
          '5. Services externes\n'
          'La carte interactive et les visites '
          'virtuelles utilisent des services externes '
          'susceptibles de traiter certaines données '
          'de navigation.\n\n'
          '6. Gestion des données\n'
          'Vous pouvez supprimer vos favoris, effacer '
          'vos demandes d’assistance et réinitialiser '
          'vos préférences depuis les paramètres.',
    );
  }

  void showTerms() {
    showInformation(
      'Conditions d’utilisation',

      '1. Présentation\n'
          'Agency Home est une application immobilière '
          'développée dans le cadre d’un projet '
          'éducatif.\n\n'
          '2. Annonces immobilières\n'
          'Les propriétés, descriptions et prix sont '
          'des données de démonstration.\n\n'
          '3. Réservations\n'
          'Les réservations ne constituent pas '
          'des rendez-vous réels avec une agence.\n\n'
          '4. Transactions\n'
          'Aucun paiement, achat ou contrat de '
          'location réel ne peut être effectué.\n\n'
          '5. Administration\n'
          'Les fonctionnalités administratives '
          'permettent de gérer le catalogue local.\n\n'
          '6. Utilisation responsable\n'
          'Les utilisateurs doivent respecter '
          'les autres personnes et éviter de saisir '
          'des informations sensibles.',
    );
  }

  void showAbout() {
    showInformation(
      'À propos d’Agency Home',

      'AGENCY HOME\n\n'
          'Version : 1.0.0\n\n'
          'Application immobilière de démonstration '
          'permettant de découvrir des propriétés '
          'à vendre ou à louer en France.\n\n'
          'Fonctionnalités principales :\n'
          '• Catalogue immobilier\n'
          '• Recherche avancée\n'
          '• Carte interactive\n'
          '• Visites virtuelles\n'
          '• Favoris et réservations\n'
          '• Gestion des comptes\n'
          '• Tableau de bord administrateur\n'
          '• Contact et assistance\n'
          '• Paramètres personnalisables\n\n'
          'Technologies : Flutter et Dart.\n\n'
          'Votre avenir commence chez vous.',
    );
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

  Widget sectionCard(List<Widget> children) {
    return Card(
      color: cardColor,
      elevation: 2,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

      child: Column(children: children),
    );
  }

  Widget header() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: green,

        borderRadius: BorderRadius.circular(25),
      ),

      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: gold,

            child: Icon(Icons.settings_outlined, color: green, size: 55),
          ),

          const SizedBox(height: 20),

          const Text(
            'Personnalisez votre expérience',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Gérez vos préférences, votre sécurité '
            'et vos données Agency Home.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white, fontSize: 15),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),

            decoration: BoxDecoration(
              color: gold,

              borderRadius: BorderRadius.circular(20),
            ),

            child: const Text(
              'Version 1.0.0',

              style: TextStyle(color: green, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget themeOption(
    ThemeMode mode,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final selected = settings.themeMode == mode;

    return ListTile(
      enabled: !isBusy,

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

      trailing: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,

        color: textColor,
      ),

      onTap: isBusy
          ? null
          : () => savePreference(() => settings.setThemeMode(mode)),
    );
  }

  Widget switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Future<void> Function(bool) onChanged,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),

      secondary: CircleAvatar(
        backgroundColor: background,

        child: Icon(icon, color: textColor),
      ),

      title: Text(
        title,

        style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      ),

      subtitle: Text(subtitle, style: TextStyle(color: secondaryColor)),

      value: value,

      activeThumbColor: gold,
      activeTrackColor: green,

      onChanged: isBusy
          ? null
          : (value) => savePreference(() => onChanged(value)),
    );
  }

  Widget menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onPressed, {
    bool danger = false,
  }) {
    final color = danger ? Colors.redAccent : textColor;

    return ListTile(
      enabled: !isBusy,

      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),

      leading: CircleAvatar(
        backgroundColor: background,

        child: Icon(icon, color: color),
      ),

      title: Text(
        title,

        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),

      subtitle: Text(subtitle, style: TextStyle(color: secondaryColor)),

      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: color),

      onTap: isBusy ? null : onPressed,
    );
  }

  Widget footer() {
    return Column(
      children: [
        const SizedBox(height: 35),

        Icon(Icons.home_work_rounded, size: 55, color: textColor),

        const SizedBox(height: 15),

        Text(
          'AGENCY HOME',

          style: TextStyle(
            color: textColor,
            fontSize: 24,
            letterSpacing: 3,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Votre avenir commence chez vous.',

          textAlign: TextAlign.center,

          style: TextStyle(color: secondaryColor),
        ),

        const SizedBox(height: 12),

        Text(
          'Version 1.0.0 • Flutter & Dart',

          style: TextStyle(color: secondaryColor, fontSize: 12),
        ),

        const SizedBox(height: 30),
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
            title: const Text('Paramètres'),
            backgroundColor: green,
            foregroundColor: gold,

            actions: [
              IconButton(
                tooltip: 'À propos',
                onPressed: showAbout,

                icon: const Icon(Icons.info_outline),
              ),
            ],
          ),

          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),

              child: ListView(
                padding: const EdgeInsets.all(24),

                children: [
                  header(),

                  if (isBusy) ...[
                    const SizedBox(height: 15),

                    const LinearProgressIndicator(color: gold),
                  ],

                  sectionTitle('Apparence'),

                  sectionCard([
                    themeOption(
                      ThemeMode.light,
                      Icons.light_mode_outlined,
                      'Mode clair',
                      'Interface lumineuse',
                    ),

                    const Divider(height: 1),

                    themeOption(
                      ThemeMode.dark,
                      Icons.dark_mode_outlined,
                      'Mode sombre',
                      'Interface aux couleurs sombres',
                    ),

                    const Divider(height: 1),

                    themeOption(
                      ThemeMode.system,
                      Icons.devices_outlined,
                      'Automatique',
                      'Suivre le thème de votre appareil',
                    ),
                  ]),

                  sectionTitle('Notifications'),

                  sectionCard([
                    switchTile(
                      icon: Icons.calendar_month,
                      title: 'Rappels de visites',
                      subtitle:
                          'Préférence de rappel '
                          'avant les visites',

                      value: settings.visitReminders,

                      onChanged: settings.setVisitReminders,
                    ),

                    const Divider(height: 1),

                    switchTile(
                      icon: Icons.notifications_outlined,
                      title: 'Nouvelles propriétés',
                      subtitle:
                          'Préférence d’alerte '
                          'pour les nouvelles annonces',

                      value: settings.newListingAlerts,

                      onChanged: settings.setNewListingAlerts,
                    ),
                  ]),

                  Padding(
                    padding: const EdgeInsets.all(12),

                    child: Text(
                      'Les notifications sont simulées. '
                      'Aucune notification réelle '
                      'n’est envoyée.',

                      style: TextStyle(fontSize: 13, color: secondaryColor),
                    ),
                  ),

                  sectionTitle('Confidentialité et sécurité'),

                  sectionCard([
                    switchTile(
                      icon: Icons.visibility_off_outlined,
                      title: 'Masquer mon adresse e-mail',
                      subtitle:
                          'Ne pas afficher mon e-mail '
                          'dans le profil',

                      value: settings.hideEmailInProfile,

                      onChanged: settings.setHideEmailInProfile,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.lock_reset,
                      'Modifier mon mot de passe',
                      'Sécuriser mon compte',
                      openChangePassword,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.shield_outlined,
                      'Politique de confidentialité',
                      'Comprendre le stockage des données',
                      showPrivacyPolicy,
                    ),
                  ]),

                  sectionTitle('Gestion des données locales'),

                  sectionCard([
                    menuTile(
                      Icons.favorite_border,
                      'Supprimer les favoris',
                      'Effacer les favoris de ce navigateur',
                      clearFavorites,
                      danger: true,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.delete_outline,
                      'Supprimer mes demandes',
                      'Effacer mon historique d’assistance',
                      clearContactHistory,
                      danger: true,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.restart_alt,
                      'Réinitialiser les paramètres',
                      'Restaurer les préférences par défaut',
                      resetSettings,
                      danger: true,
                    ),
                  ]),

                  sectionTitle('Informations et assistance'),

                  sectionCard([
                    menuTile(
                      Icons.description_outlined,
                      'Conditions d’utilisation',
                      'Consulter les règles de démonstration',
                      showTerms,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.support_agent,
                      'Contact et assistance',
                      'Accéder au centre d’aide',
                      openContact,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.info_outline,
                      'À propos d’Agency Home',
                      'Informations sur l’application',
                      showAbout,
                    ),

                    const Divider(height: 1),

                    menuTile(
                      Icons.code,
                      'Version de l’application',
                      'Version 1.0.0',
                      showAbout,
                    ),
                  ]),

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
