import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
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
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final user = AuthService.currentUser ?? {};

    nameController.text = user['name'] ?? '';
    emailController.text = user['email'] ?? '';
    phoneController.text = user['phone'] ?? '';
    addressController.text = user['address'] ?? '';
    cityController.text = user['city'] ?? '';
  }

  String get initials {
    final name = nameController.text.trim();

    if (name.isEmpty) return 'AH';

    return name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;
    });

    try {
      final success = await AuthService.updateProfile(
        name: nameController.text,
        phone: phoneController.text,
        address: addressController.text,
        city: cityController.text,
      );

      if (!mounted) return;

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de modifier le profil.')),
        );

        return;
      }

      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          icon: Icon(Icons.check_circle, color: ahText, size: 75),

          title: const Text('Profil mis à jour !', textAlign: TextAlign.center),

          content: const Text(
            'Vos informations personnelles ont été '
            'enregistrées avec succès.',
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: Text(
                'Terminer',
                style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Une erreur est survenue pendant la sauvegarde.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,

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

  Widget sectionTitle(String title) {
    return Text(
      title,

      style: TextStyle(
        color: ahText,
        fontSize: 23,
        fontWeight: FontWeight.bold,
      ),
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
                  fontSize: 40,
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Modifier mon profil',

            style: TextStyle(
              color: gold,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Personnalisez votre espace Agency Home.',

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,

      appBar: AppBar(
        title: const Text('Modifier mon profil'),
        backgroundColor: green,
        foregroundColor: gold,
      ),

      body: AuthService.currentUser == null
          ? const Center(child: Text('Vous devez être connecté.'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),

                child: Form(
                  key: formKey,

                  child: ListView(
                    padding: const EdgeInsets.all(24),

                    children: [
                      profileHeader(),

                      const SizedBox(height: 30),

                      sectionTitle('Informations personnelles'),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: nameController,

                        enabled: !isSaving,

                        textCapitalization: TextCapitalization.words,

                        decoration: fieldDecoration(
                          'Nom complet',
                          Icons.person_outline,
                        ),

                        onChanged: (_) {
                          setState(() {});
                        },

                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Entrez votre nom complet';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: emailController,

                        readOnly: true,

                        decoration:
                            fieldDecoration(
                              'Adresse e-mail',
                              Icons.email_outlined,
                            ).copyWith(
                              suffixIcon: Icon(
                                Icons.lock_outline,
                                color: ahMuted,
                              ),
                            ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Votre adresse e-mail de connexion '
                        'ne peut pas être modifiée ici.',

                        style: TextStyle(color: ahMuted, fontSize: 13),
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: phoneController,

                        enabled: !isSaving,

                        keyboardType: TextInputType.phone,

                        decoration: fieldDecoration(
                          'Numéro de téléphone',
                          Icons.phone_outlined,
                        ),

                        validator: (value) {
                          final phone = value?.trim() ?? '';

                          if (phone.isEmpty) return null;

                          if (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(phone)) {
                            return 'Numéro de téléphone invalide';
                          }

                          final digits = phone.replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          );

                          if (digits.length < 7 || digits.length > 15) {
                            return 'Numéro de téléphone invalide';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 30),

                      sectionTitle('Mon adresse'),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: addressController,

                        enabled: !isSaving,

                        decoration: fieldDecoration(
                          'Adresse complète',
                          Icons.home_outlined,
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: cityController,

                        enabled: !isSaving,

                        textCapitalization: TextCapitalization.words,

                        decoration: fieldDecoration(
                          'Ville',
                          Icons.location_city,
                        ),
                      ),

                      const SizedBox(height: 30),

                      ElevatedButton.icon(
                        onPressed: isSaving ? null : saveProfile,

                        icon: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,

                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: gold,
                                ),
                              )
                            : const Icon(Icons.save_outlined),

                        label: Text(
                          isSaving
                              ? 'Enregistrement...'
                              : 'Enregistrer les modifications',

                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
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
                        onPressed: isSaving
                            ? null
                            : () => Navigator.pop(context),

                        icon: const Icon(Icons.arrow_back),

                        label: const Text('Annuler'),

                        style: OutlinedButton.styleFrom(
                          foregroundColor: ahText,

                          padding: const EdgeInsets.all(18),

                          side: BorderSide(color: ahText),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          Icon(Icons.lock_outline, color: ahMuted, size: 17),

                          const SizedBox(width: 8),

                          Flexible(
                            child: Text(
                              'Informations enregistrées localement.',

                              style: TextStyle(color: ahMuted, fontSize: 13),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
