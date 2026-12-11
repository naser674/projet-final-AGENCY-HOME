import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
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

  final formKey = GlobalKey<FormState>();

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool hideOldPassword = true;
  bool hideNewPassword = true;
  bool hideConfirmPassword = true;

  bool isSaving = false;

  String get password => newPasswordController.text;

  bool get hasLength => password.length >= 8;

  bool get hasUppercase => RegExp(r'[A-Z]').hasMatch(password);

  bool get hasLowercase => RegExp(r'[a-z]').hasMatch(password);

  bool get hasNumber => RegExp(r'[0-9]').hasMatch(password);

  bool get hasSpecial => RegExp(r'[^a-zA-Z0-9\s]').hasMatch(password);

  int get passwordScore {
    return [
      hasLength,
      hasUppercase,
      hasLowercase,
      hasNumber,
      hasSpecial,
    ].where((value) => value).length;
  }

  String get passwordStrength {
    if (password.isEmpty) return 'Non renseigné';

    if (!hasLength || passwordScore <= 2) {
      return 'Faible';
    }

    if (passwordScore <= 4) {
      return 'Moyen';
    }

    return 'Fort';
  }

  Color get strengthColor {
    if (!hasLength || passwordScore <= 2) {
      return Colors.red;
    }

    if (passwordScore <= 4) {
      return Colors.orange;
    }

    return green;
  }

  Future<void> savePassword() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;
    });

    try {
      final success = await AuthService.changePassword(
        oldPasswordController.text,
        newPasswordController.text,
      );

      if (!mounted) return;

      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,

            content: Text(
              'Mot de passe actuel incorrect '
              'ou session invalide.',
            ),
          ),
        );

        return;
      }

      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

      await showDialog<void>(
        context: context,
        barrierDismissible: false,

        builder: (dialogContext) => AlertDialog(
          backgroundColor: ahBg,

          icon: Icon(Icons.check_circle, color: ahText, size: 80),

          title: const Text(
            'Mot de passe modifié !',
            textAlign: TextAlign.center,
          ),

          content: const Text(
            'Votre nouveau mot de passe a été '
            'enregistré avec succès.',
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
          content: Text('Impossible de modifier le mot de passe.'),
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

  Widget passwordField({
    required String label,
    required TextEditingController controller,
    required bool hidden,
    required VoidCallback toggleVisibility,
    required String? Function(String?) validator,
    bool updateStrength = false,
  }) {
    return TextFormField(
      controller: controller,

      obscureText: hidden,

      enabled: !isSaving,

      enableSuggestions: false,
      autocorrect: false,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(Icons.lock_outline, color: ahText),

        suffixIcon: IconButton(
          onPressed: toggleVisibility,

          tooltip: hidden
              ? 'Afficher le mot de passe'
              : 'Masquer le mot de passe',

          icon: Icon(
            hidden ? Icons.visibility_off : Icons.visibility,

            color: ahText,
          ),
        ),

        filled: true,
        fillColor: ahSurface,

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: BorderSide(color: ahText, width: 2),
        ),
      ),

      validator: validator,

      onChanged: updateStrength
          ? (_) {
              setState(() {});
            }
          : null,
    );
  }

  Widget requirement(String title, bool valid) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),

      child: Row(
        children: [
          Icon(
            valid ? Icons.check_circle : Icons.radio_button_unchecked,

            color: valid ? ahText : ahMuted,
            size: 21,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              title,

              style: TextStyle(color: valid ? ahText : ahMuted, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget strengthIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: ahSurface,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                'Force du mot de passe',

                style: TextStyle(color: ahText, fontWeight: FontWeight.bold),
              ),

              Text(
                passwordStrength,

                style: TextStyle(
                  color: ahStatus(strengthColor),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: passwordScore / 5,

              minHeight: 9,

              backgroundColor: ahDark
                  ? const Color(0xFF35433D)
                  : Colors.grey.shade200,

              valueColor: AlwaysStoppedAnimation<Color>(
                ahStatus(strengthColor),
              ),
            ),
          ),

          const SizedBox(height: 20),

          requirement('Au moins 8 caractères (obligatoire)', hasLength),

          requirement('Une lettre majuscule', hasUppercase),

          requirement('Une lettre minuscule', hasLowercase),

          requirement('Au moins un chiffre', hasNumber),

          requirement('Un caractère spécial', hasSpecial),
        ],
      ),
    );
  }

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,

      appBar: AppBar(
        title: const Text('Modifier le mot de passe'),
        backgroundColor: green,
        foregroundColor: gold,
      ),

      body: AuthService.currentUser == null
          ? const Center(child: Text('Vous devez être connecté.'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),

                child: Form(
                  key: formKey,

                  child: ListView(
                    padding: const EdgeInsets.all(24),

                    children: [
                      Container(
                        padding: const EdgeInsets.all(30),

                        decoration: BoxDecoration(
                          color: green,

                          borderRadius: BorderRadius.circular(25),
                        ),

                        child: const Column(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor: gold,

                              child: Icon(
                                Icons.security,
                                color: green,
                                size: 55,
                              ),
                            ),

                            SizedBox(height: 20),

                            Text(
                              'Sécurité du compte',

                              style: TextStyle(
                                color: gold,
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 12),

                            Text(
                              'Protégez votre espace personnel '
                              'avec un mot de passe fort.',

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      Text(
                        'Mot de passe actuel',

                        style: TextStyle(
                          fontSize: 22,
                          color: ahText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      passwordField(
                        label: 'Mot de passe actuel',

                        controller: oldPasswordController,

                        hidden: hideOldPassword,

                        toggleVisibility: () {
                          setState(() {
                            hideOldPassword = !hideOldPassword;
                          });
                        },

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Entrez votre mot de passe actuel';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 30),

                      Text(
                        'Nouveau mot de passe',

                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: ahText,
                        ),
                      ),

                      const SizedBox(height: 15),

                      passwordField(
                        label: 'Nouveau mot de passe',

                        controller: newPasswordController,

                        hidden: hideNewPassword,

                        updateStrength: true,

                        toggleVisibility: () {
                          setState(() {
                            hideNewPassword = !hideNewPassword;
                          });
                        },

                        validator: (value) {
                          if (value == null || value.length < 8) {
                            return 'Minimum 8 caractères';
                          }

                          if (value == oldPasswordController.text) {
                            return 'Choisissez un mot de passe différent';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      strengthIndicator(),

                      const SizedBox(height: 25),

                      passwordField(
                        label: 'Confirmer le mot de passe',

                        controller: confirmPasswordController,

                        hidden: hideConfirmPassword,

                        toggleVisibility: () {
                          setState(() {
                            hideConfirmPassword = !hideConfirmPassword;
                          });
                        },

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirmez votre mot de passe';
                          }

                          if (value != newPasswordController.text) {
                            return 'Les mots de passe ne correspondent pas';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 30),

                      ElevatedButton.icon(
                        onPressed: isSaving ? null : savePassword,

                        icon: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,

                                child: CircularProgressIndicator(
                                  color: gold,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.lock_reset),

                        label: Text(
                          isSaving
                              ? 'Enregistrement...'
                              : 'Modifier mon mot de passe',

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
                        ),
                      ),

                      const SizedBox(height: 25),

                      Text(
                        'Votre mot de passe est enregistré '
                        'sous forme hachée sur cet appareil.',

                        textAlign: TextAlign.center,

                        style: TextStyle(color: ahMuted, fontSize: 13),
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
