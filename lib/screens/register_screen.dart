import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool get ahDark => Theme.of(context).brightness == Brightness.dark;

  Color get ahBg => ahDark ? const Color(0xFF121C18) : const Color(0xFFF5EFE6);

  Color get ahText => ahDark ? gold : green;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool hidePassword = true;
  bool accepted = false;
  bool isLoading = false;

  final green = const Color(0xFF12372A);
  final gold = const Color(0xFFD4AF37);

  void openLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void showMessage(String title, String message, bool success) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: ahBg,
        icon: Icon(
          success ? Icons.check_circle : Icons.error_outline,
          color: success ? ahText : Colors.red,
          size: 65,
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              if (success) {
                passwordController.clear();
                openLogin();
              }
            },
            child: Text(success ? 'Se connecter' : 'OK'),
          ),
        ],
      ),
    );
  }

  Future<void> createAccount() async {
    if (isLoading) return;

    if (!formKey.currentState!.validate()) return;

    if (!accepted) {
      showMessage('Attention', 'Veuillez accepter les conditions.', false);
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final success = await AuthService.register(
        nameController.text,
        emailController.text,
        passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        showMessage(
          'Inscription réussie !',
          'Bienvenue ${nameController.text} ! Votre compte a été enregistré.',
          true,
        );
      } else {
        showMessage(
          'Inscription impossible',
          'Cette adresse e-mail est déjà utilisée.',
          false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage('Erreur', 'Impossible de sauvegarder votre compte.', false);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ahBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.home_work_rounded, color: ahText, size: 35),
                        const SizedBox(width: 10),
                        Text(
                          'agency home',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: ahText,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/villa.jpg',
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      'Votre nouvelle vie commence ici.',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: ahText,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Créez votre compte et trouvez votre futur chez-vous.',
                    ),

                    const SizedBox(height: 25),

                    TextFormField(
                      controller: nameController,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Nom complet',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Entrez votre nom';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      controller: emailController,
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Adresse e-mail',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(value.trim())) {
                          return 'Adresse e-mail invalide';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 15),

                    TextFormField(
                      controller: passwordController,
                      enabled: !isLoading,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 8) {
                          return 'Minimum 8 caractères';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 10),

                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: green,
                      value: accepted,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        "J'accepte les conditions d'utilisation.",
                        style: TextStyle(fontSize: 13),
                      ),
                      onChanged: isLoading
                          ? null
                          : (value) {
                              setState(() {
                                accepted = value ?? false;
                              });
                            },
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: gold,
                        padding: const EdgeInsets.all(18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: isLoading ? null : createAccount,
                      child: isLoading
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: gold,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              'Créer mon compte',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),

                    const SizedBox(height: 15),

                    TextButton(
                      onPressed: isLoading ? null : openLogin,
                      child: Text(
                        'Déjà un compte ? Se connecter',
                        style: TextStyle(
                          color: ahText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
