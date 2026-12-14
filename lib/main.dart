import 'package:material_ui/material_ui.dart';

import 'data/demo_seeder.dart';
import 'l10n/app_strings.dart';
import 'l10n/locale_controller.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Point d'entrée : on prépare la base SQLite (création des tables +
/// données de démo au premier lancement) AVANT d'afficher l'application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DemoSeeder.seedIfEmpty();
  runApp(BusWatchApp(localeController: await LocaleController.load()));
}

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key, required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: localeController,
      child: ValueListenableBuilder<Locale>(
        valueListenable: localeController,
        builder: (context, locale, _) => MaterialApp(
          title: 'BusWatch Campus',
          debugShowCheckedModeBanner: false,
          // Français ou arabe (l'arabe passe l'écran de droite à gauche).
          locale: locale,
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            AppStrings.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          // Clair ou sombre selon le réglage du téléphone.
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.system,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
