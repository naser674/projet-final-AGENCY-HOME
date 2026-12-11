import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

import 'services/auth_service.dart';
import 'services/property_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AuthService.init();
  await PropertyService.init();
  await SettingsService.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const green = Color(0xFF12372A);
  static const gold = Color(0xFFD4AF37);
  static const beige = Color(0xFFF5EFE6);

  ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,

      brightness: Brightness.light,

      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        brightness: Brightness.light,
      ),

      scaffoldBackgroundColor: beige,

      appBarTheme: const AppBarTheme(
        backgroundColor: green,
        foregroundColor: gold,
        centerTitle: false,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(color: green),
    );
  }

  ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,

      brightness: Brightness.dark,

      colorScheme: ColorScheme.fromSeed(
        seedColor: gold,
        brightness: Brightness.dark,
        surface: const Color(0xFF20332A),
      ),

      scaffoldBackgroundColor: const Color(0xFF121C18),

      appBarTheme: const AppBarTheme(
        backgroundColor: green,
        foregroundColor: gold,
        centerTitle: false,
      ),

      cardTheme: const CardThemeData(color: Color(0xFF20332A)),

      dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF20332A)),

      dividerTheme: const DividerThemeData(color: Colors.white24),

      progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;

    return ListenableBuilder(
      listenable: settings,

      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          title: 'Agency Home',

          theme: lightTheme(),

          darkTheme: darkTheme(),

          themeMode: settings.themeMode,

          home: const WelcomeScreen(),
        );
      },
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,

        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            if (AuthService.hasRememberedSession) {
              return const HomeScreen();
            }

            return const LoginScreen();
          },

          transitionDuration: const Duration(milliseconds: 800),

          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [Color(0xFF091E17), Color(0xFF12372A), Color(0xFF39765C)],
          ),
        ),

        child: SafeArea(
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),

              duration: const Duration(seconds: 2),

              curve: Curves.easeOutCubic,

              builder: (context, value, child) {
                return Opacity(
                  opacity: value,

                  child: Transform.translate(
                    offset: Offset(0, 60 * (1 - value)),

                    child: child,
                  ),
                );
              },

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Container(
                    width: 160,
                    height: 160,

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),

                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,

                        colors: [
                          Color(0xFFFFE8A3),
                          Color(0xFFD4AF37),
                          Color(0xFF96711C),
                        ],
                      ),

                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 30,

                          offset: Offset(12, 20),
                        ),
                      ],
                    ),

                    child: const Icon(
                      Icons.home_work_rounded,
                      size: 95,
                      color: Color(0xFF12372A),

                      shadows: [
                        Shadow(
                          color: Colors.black38,

                          offset: Offset(4, 5),

                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    'AGENCY HOME',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: Color(0xFFD4AF37),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Votre nouvelle vie commence ici.',

                    textAlign: TextAlign.center,

                    style: TextStyle(fontSize: 16, color: Color(0xFFF5EFE6)),
                  ),

                  const SizedBox(height: 50),

                  const SizedBox(
                    width: 100,

                    child: LinearProgressIndicator(
                      color: Color(0xFFD4AF37),
                      backgroundColor: Colors.white24,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'IMMOBILIER • EXCELLENCE • CONFIANCE',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.5,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
