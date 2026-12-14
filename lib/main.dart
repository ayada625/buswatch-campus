import 'package:material_ui/material_ui.dart';

import 'data/demo_seeder.dart';
import 'screens/home_screen.dart';

/// Point d'entrée : on prépare la base SQLite (création des tables +
/// données de démo au premier lancement) AVANT d'afficher l'application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DemoSeeder.seedIfEmpty();
  runApp(const BusWatchApp());
}

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF1E6BB8);
    return MaterialApp(
      title: 'BusWatch Campus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
