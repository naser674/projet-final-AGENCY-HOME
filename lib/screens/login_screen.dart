import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  bool hidePassword = true;
  bool isLoading = false;
  bool rememberMe = false;

  void openRegister() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  void showError(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,

        icon: const Icon(Icons.error_outline, size: 60, color: Colors.red),

        title: Text(title),

        content: Text(message),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('OK', style: TextStyle(color: green)),
          ),
        ],
      ),
    );
  }

  Future<void> login() async {
    if (isLoading) return;

    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final email = emailController.text.trim().toLowerCase();

    final password = passwordController.text;

    setState(() {
      isLoading = true;
    });

    try {
      final success = await AuthService.login(email, password);

      if (!mounted) return;

      if (!success) {
        showError(
          'Connexion refusée',
          'Adresse e-mail ou mot de passe incorrect.',
        );

        return;
      }

      if (rememberMe) {
        await AuthService.rememberSession(email);
      } else {
        await AuthService.forgetRememberedSession();
      }

      if (!mounted) return;

      passwordController.clear();

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(builder: (context) => const HomeScreen()),

        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      showError(
        'Erreur de connexion',
        'Une erreur est survenue. Veuillez réessayer.',
      );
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
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  InputDecoration fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,

      prefixIcon: Icon(icon, color: green),

      filled: true,
      fillColor: Colors.white,

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),

              child: Form(
                key: formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    const Row(
                      children: [
                        Icon(Icons.home_work_rounded, color: green, size: 35),

                        SizedBox(width: 10),

                        Text(
                          'agency home',

                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(22),

                      child: Stack(
                        children: [
                          Image.asset(
                            'assets/images/appartement.jpg',
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),

                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,

                                  colors: [Colors.transparent, Colors.black87],
                                ),
                              ),
                            ),
                          ),

                          const Positioned(
                            bottom: 22,
                            left: 22,
                            right: 22,

                            child: Text(
                              'Le bon endroit,\npour la suite.',

                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Heureux de vous revoir.',

                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: green,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Retrouvez vos coups de cœur, '
                      'vos visites et vos projets immobiliers.',

                      style: TextStyle(fontSize: 15, height: 1.5),
                    ),

                    const SizedBox(height: 30),

                    TextFormField(
                      controller: emailController,

                      enabled: !isLoading,

                      keyboardType: TextInputType.emailAddress,

                      textInputAction: TextInputAction.next,

                      autofillHints: const [AutofillHints.email],

                      decoration: fieldDecoration(
                        'Adresse e-mail',
                        Icons.email_outlined,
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

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: passwordController,

                      enabled: !isLoading,

                      obscureText: hidePassword,

                      autofillHints: const [AutofillHints.password],

                      textInputAction: TextInputAction.done,

                      onFieldSubmitted: (_) => login(),

                      decoration:
                          fieldDecoration(
                            'Mot de passe',
                            Icons.lock_outline,
                          ).copyWith(
                            suffixIcon: IconButton(
                              tooltip: hidePassword
                                  ? 'Afficher le mot de passe'
                                  : 'Masquer le mot de passe',

                              icon: Icon(
                                hidePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,

                                color: green,
                              ),

                              onPressed: () {
                                setState(() {
                                  hidePassword = !hidePassword;
                                });
                              },
                            ),
                          ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Entrez votre mot de passe';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,

                      activeColor: green,
                      value: rememberMe,

                      controlAffinity: ListTileControlAffinity.leading,

                      title: const Text(
                        'Se souvenir de moi',

                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      onChanged: isLoading
                          ? null
                          : (value) {
                              setState(() {
                                rememberMe = value ?? false;
                              });
                            },
                    ),

                    const SizedBox(height: 18),

                    ElevatedButton(
                      onPressed: isLoading ? null : login,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: gold,

                        padding: const EdgeInsets.all(20),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),

                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,

                              child: CircularProgressIndicator(
                                color: gold,
                                strokeWidth: 3,
                              ),
                            )
                          : const Text(
                              'Se connecter',

                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),

                    const SizedBox(height: 20),

                    TextButton(
                      onPressed: isLoading ? null : openRegister,

                      child: const Text(
                        "Pas encore de compte ? S'inscrire",

                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Agency Home — Votre partenaire immobilier',

                      textAlign: TextAlign.center,

                      style: TextStyle(color: Colors.grey, fontSize: 12),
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
