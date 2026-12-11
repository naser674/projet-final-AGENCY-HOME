import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : beige;

  Color get ahText => ahDark ? gold : green;

  Color get ahSurface => ahDark ? const Color(0xFF20332A) : Colors.white;

  Color get ahMuted => ahDark ? Colors.white70 : Colors.grey.shade700;

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  final prefs = SharedPreferencesAsync();

  String selectedCategory = 'Information générale';

  bool isSending = false;

  String get storageKey =>
      'agency_home_contact_${AuthService.currentUser?['email'] ?? 'guest'}';

  final categories = [
    'Information générale',
    'Achat immobilier',
    'Location immobilière',
    'Réservation de visite',
    'Assistance technique',
    'Mon compte',
    'Réclamation',
    'Autre',
  ];

  final questions = [
    {
      'question': 'Comment réserver une visite ?',
      'answer':
          'Choisissez une propriété disponible, ouvrez '
          'ses détails et cliquez sur Réserver une visite. '
          'Sélectionnez ensuite une date et un horaire.',
    },
    {
      'question': 'Comment annuler une réservation ?',
      'answer':
          'Accédez à la rubrique Mes réservations, '
          'sélectionnez la visite concernée et cliquez '
          'sur Annuler la réservation.',
    },
    {
      'question': 'Comment ajouter un bien aux favoris ?',
      'answer':
          'Cliquez sur le cœur affiché sur une annonce. '
          'Vous retrouverez le bien dans Mes favoris.',
    },
    {
      'question': 'Que signifie le statut Vendu ?',
      'answer':
          'La propriété a été vendue et les nouvelles '
          'réservations de visite sont désactivées.',
    },
    {
      'question': 'Que signifie Déjà loué ?',
      'answer':
          'La propriété est actuellement louée et '
          'ne peut plus être réservée.',
    },
    {
      'question': 'Comment effectuer une visite virtuelle ?',
      'answer':
          'Ouvrez les détails du bien et cliquez sur '
          'Visiter en 3D. Les modèles proposés sont '
          'des visites de démonstration.',
    },
    {
      'question': 'Comment modifier mon mot de passe ?',
      'answer':
          'Accédez à votre profil et sélectionnez '
          'Modifier le mot de passe.',
    },
    {
      'question': 'Les annonces sont-elles réelles ?',
      'answer':
          'Agency Home est une application de '
          'démonstration. Les annonces et les '
          'réservations sont simulées.',
    },
  ];

  @override
  void initState() {
    super.initState();

    final user = AuthService.currentUser;

    nameController.text = user?['name'] ?? '';
    emailController.text = user?['email'] ?? '';
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(backgroundColor: green, content: Text(message)));
  }

  Future<void> sendMessage() async {
    if (isSending) return;

    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => isSending = true);

    try {
      final key = storageKey;

      final saved = await prefs.getStringList(key) ?? [];

      final now = DateTime.now();

      final reference = 'SUP-${now.microsecondsSinceEpoch}';

      final request = {
        'reference': reference,
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'category': selectedCategory,
        'subject': subjectController.text.trim(),
        'message': messageController.text.trim(),
        'date': now.toIso8601String(),
        'status': 'Enregistrée localement',
      };

      await prefs.setStringList(key, [...saved, jsonEncode(request)]);

      if (!mounted) return;

      subjectController.clear();
      messageController.clear();

      setState(() {
        selectedCategory = categories.first;
      });

      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          icon: Icon(Icons.check_circle, size: 80, color: ahText),

          title: const Text(
            'Demande enregistrée !',
            textAlign: TextAlign.center,
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Text(
                'Merci pour votre message.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              SelectableText(
                'Référence : $reference',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              const Text(
                'Votre demande a été sauvegardée '
                'dans votre historique local.\n\n'
                'Aucun message réel n’a été envoyé '
                'à une agence.',
                textAlign: TextAlign.center,
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),

              child: const Text('Terminer'),
            ),
          ],
        ),
      );
    } catch (_) {
      showMessage('Impossible d’enregistrer votre demande.');
    } finally {
      if (mounted) {
        setState(() => isSending = false);
      }
    }
  }

  String formatDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final day = date.day.toString().padLeft(2, '0');

    final month = date.month.toString().padLeft(2, '0');

    final hour = date.hour.toString().padLeft(2, '0');

    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} à $hour:$minute';
  }

  Future<void> showHistory() async {
    try {
      final saved = await prefs.getStringList(storageKey) ?? [];

      final requests = saved
          .map((item) => Map<String, dynamic>.from(jsonDecode(item) as Map))
          .toList()
          .reversed
          .toList();

      if (!mounted) return;

      await showDialog<void>(
        context: context,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          title: const Text('Mes demandes'),

          content: SizedBox(
            width: 600,
            height: 450,

            child: requests.isEmpty
                ? const Center(child: Text('Aucune demande enregistrée.'))
                : ListView.builder(
                    itemCount: requests.length,

                    itemBuilder: (context, index) {
                      final request = requests[index];

                      return Card(
                        color: ahSurface,

                        child: ExpansionTile(
                          leading: Icon(Icons.mail_outline, color: ahText),

                          title: Text(request['subject'] ?? ''),

                          subtitle: Text(formatDate(request['date'] ?? '')),

                          childrenPadding: const EdgeInsets.all(18),

                          children: [
                            Text(
                              "Référence : "
                              "${request['reference']}",
                            ),

                            const SizedBox(height: 10),

                            Text(
                              "Catégorie : "
                              "${request['category']}",
                            ),

                            const SizedBox(height: 10),

                            Text(request['message'] ?? ''),

                            const SizedBox(height: 15),

                            Text(
                              'Enregistrée localement',

                              style: TextStyle(
                                color: ahText,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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
    } catch (_) {
      showMessage('Impossible de charger vos demandes.');
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 15),

      child: Text(
        title,

        style: TextStyle(
          color: ahText,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration decoration(String title, IconData icon) {
    return InputDecoration(
      labelText: title,

      prefixIcon: Icon(icon, color: ahText),

      filled: true,
      fillColor: ahSurface,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: BorderSide(color: ahText, width: 2),
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String title,
    required IconData icon,
    int maxLines = 1,
    int maxLength = 150,
    bool email = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),

      child: TextFormField(
        controller: controller,
        enabled: !isSending,
        maxLines: maxLines,
        maxLength: maxLength,

        keyboardType: email
            ? TextInputType.emailAddress
            : maxLines > 1
            ? TextInputType.multiline
            : TextInputType.text,

        decoration: decoration(title, icon),

        validator: (value) {
          final text = value?.trim() ?? '';

          if (text.isEmpty) {
            return 'Ce champ est obligatoire.';
          }

          if (email && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
            return 'Adresse e-mail invalide.';
          }

          if (maxLines > 1 && text.length < 10) {
            return 'Votre message doit contenir '
                'au moins 10 caractères.';
          }

          return null;
        },
      ),
    );
  }

  Widget header() {
    return Container(
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(25),
      ),

      child: const Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: gold,

            child: Icon(Icons.support_agent, color: green, size: 55),
          ),

          SizedBox(height: 20),

          Text(
            'Contact et assistance',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: gold,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 12),

          Text(
            'Bienvenue dans votre espace '
            'd’assistance Agency Home.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget informationTile(IconData icon, String title, String subtitle) {
    return Card(
      color: ahSurface,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

      child: ListTile(
        contentPadding: const EdgeInsets.all(15),

        leading: CircleAvatar(
          backgroundColor: green,
          radius: 25,

          child: Icon(icon, color: gold),
        ),

        title: Text(
          title,

          style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
        ),

        subtitle: Text(subtitle),
      ),
    );
  }

  Widget contactForm() {
    return Form(
      key: formKey,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [
          textField(
            controller: nameController,
            title: 'Nom complet',
            icon: Icons.person_outline,
            maxLength: 100,
          ),

          textField(
            controller: emailController,
            title: 'Adresse e-mail',
            icon: Icons.email_outlined,
            email: true,
            maxLength: 254,
          ),

          DropdownButtonFormField<String>(
            key: ValueKey(selectedCategory),

            initialValue: selectedCategory,
            isExpanded: true,

            decoration: decoration(
              'Catégorie de votre demande',
              Icons.category_outlined,
            ),

            items: categories.map((category) {
              return DropdownMenuItem(value: category, child: Text(category));
            }).toList(),

            onChanged: isSending
                ? null
                : (value) {
                    if (value == null) return;

                    setState(() {
                      selectedCategory = value;
                    });
                  },
          ),

          const SizedBox(height: 20),

          textField(
            controller: subjectController,
            title: 'Sujet',
            icon: Icons.subject,
          ),

          textField(
            controller: messageController,
            title: 'Votre message',
            icon: Icons.message_outlined,
            maxLines: 6,
            maxLength: 2000,
          ),

          Text(
            'Mode démonstration : votre message sera '
            'enregistré localement, sans envoi réel.',

            style: TextStyle(color: ahMuted, fontSize: 13),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: isSending ? null : sendMessage,

            icon: isSending
                ? const SizedBox(
                    height: 20,
                    width: 20,

                    child: CircularProgressIndicator(
                      color: gold,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.send_outlined),

            label: Text(
              isSending ? 'Enregistrement...' : 'Enregistrer ma demande',
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: gold,
              padding: const EdgeInsets.all(20),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),

          const SizedBox(height: 15),

          OutlinedButton.icon(
            onPressed: isSending ? null : showHistory,

            icon: const Icon(Icons.history),

            label: const Text('Historique de mes demandes'),

            style: OutlinedButton.styleFrom(
              foregroundColor: ahText,
              backgroundColor: ahSurface,
              padding: const EdgeInsets.all(18),
            ),
          ),
        ],
      ),
    );
  }

  Widget faqSection() {
    return Column(
      children: questions.map((item) {
        return Card(
          color: ahSurface,

          margin: const EdgeInsets.only(bottom: 12),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          child: ExpansionTile(
            leading: Icon(Icons.help_outline, color: ahText),

            title: Text(
              item['question']!,

              style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
            ),

            childrenPadding: const EdgeInsets.all(20),

            children: [
              Text(
                item['answer']!,

                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    subjectController.dispose();
    messageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,

      appBar: AppBar(
        title: const Text('Contact et assistance'),
        backgroundColor: green,
        foregroundColor: gold,

        actions: [
          IconButton(
            tooltip: 'Mes demandes',
            onPressed: isSending ? null : showHistory,

            icon: const Icon(Icons.history),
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

              sectionTitle('Notre agence'),

              informationTile(
                Icons.apartment,
                'Agency Home',
                'Agence immobilière de démonstration',
              ),

              informationTile(
                Icons.location_on_outlined,
                'France',
                'Présence simulée dans 10 villes',
              ),

              informationTile(
                Icons.support_agent,
                'Service client',
                'Assistance et informations immobilières',
              ),

              sectionTitle('Contactez-nous'),

              contactForm(),

              const SizedBox(height: 20),

              const Divider(),

              sectionTitle('Questions fréquentes'),

              faqSection(),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.all(25),

                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: const Column(
                  children: [
                    Icon(Icons.home_work_rounded, color: gold, size: 45),

                    SizedBox(height: 12),

                    Text(
                      'AGENCY HOME',

                      style: TextStyle(
                        color: gold,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 10),

                    Text(
                      'Votre avenir commence chez vous.',

                      textAlign: TextAlign.center,

                      style: TextStyle(color: Colors.white),
                    ),
                  ],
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
