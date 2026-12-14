import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Langue choisie par l'utilisateur, mémorisée sur le téléphone.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController([super.value = const Locale('fr')]);

  static const _key = 'language';

  /// Relit le dernier choix (français au premier lancement).
  static Future<LocaleController> load() async {
    final prefs = await SharedPreferences.getInstance();
    return LocaleController(Locale(prefs.getString(_key) ?? 'fr'));
  }

  Future<void> select(String languageCode) async {
    value = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, languageCode);
  }
}

/// Donne accès au [LocaleController] depuis n'importe quel écran.
class LocaleScope extends InheritedWidget {
  const LocaleScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final LocaleController controller;

  static LocaleController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()?.controller;

  @override
  bool updateShouldNotify(LocaleScope old) => controller != old.controller;
}
