import 'package:material_ui/material_ui.dart';

import 'data/demo_seeder.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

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
    return MaterialApp(
      title: 'BusWatch Campus',
      debugShowCheckedModeBanner: false,
      // Clair ou sombre selon le réglage du téléphone.
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
