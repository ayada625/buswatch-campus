import 'package:material_ui/material_ui.dart';

/// Couleurs qui changent entre le mode clair et le mode sombre.
/// À lire avec `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.text,
    required this.textMid,
    required this.textLow,
    required this.glass,
    required this.glassBorder,
    required this.cardTop,
    required this.cardBottom,
    required this.menu,
    required this.accent,
    required this.background,
    required this.glow,
    required this.success,
    required this.warning,
    required this.violet,
    required this.danger,
    required this.amber,
    required this.chart,
  });

  final Color text;
  final Color textMid;
  final Color textLow;

  /// Fond des champs et des petites pastilles « verre ».
  final Color glass;
  final Color glassBorder;

  /// Dégradé des cartes en verre dépoli.
  final Color cardTop;
  final Color cardBottom;

  /// Fond opaque des menus, du tiroir et des notifications.
  final Color menu;

  /// Icônes et liens.
  final Color accent;

  /// Dégradé du fond d'écran, de haut en bas (3 couleurs).
  final List<Color> background;

  /// Intensité des halos du fond (1 = mode sombre).
  final double glow;

  final Color success;
  final Color warning;
  final Color violet;
  final Color danger;
  final Color amber;

  /// Parts du camembert, dans l'ordre PASSAGE, COMPLET, RETARD, PANNE.
  /// Jeux validés pour le daltonisme (toujours accompagnés d'une légende).
  final List<Color> chart;

  static const dark = AppPalette(
    text: Color(0xFFFFFFFF),
    textMid: Color(0xC7FFFFFF),
    textLow: Color(0x8FFFFFFF),
    glass: Color(0x1AFFFFFF),
    glassBorder: Color(0x38FFFFFF),
    cardTop: Color(0x33FFFFFF),
    cardBottom: Color(0x12FFFFFF),
    menu: Color(0xFF0A1C6B),
    accent: Color(0xFF6CB2FF),
    background: [Color(0xFF020A2B), Color(0xFF06185F), Color(0xFF082A8F)],
    glow: 1,
    success: Color(0xFF34D399),
    warning: Color(0xFFFFA94D),
    violet: Color(0xFF8B8BFF),
    danger: Color(0xFFFF6B6B),
    amber: Color(0xFFFFB547),
    chart: [
      Color(0xFF16A37A),
      Color(0xFF8B7CF6),
      Color(0xFFD08A0E),
      Color(0xFFE8575F),
    ],
  );

  static const light = AppPalette(
    text: Color(0xFF0A1A4F),
    textMid: Color(0xFF35437A),
    textLow: Color(0xFF546089),
    glass: Color(0xCCFFFFFF),
    glassBorder: Color(0x38255BC4),
    cardTop: Color(0xF2FFFFFF),
    cardBottom: Color(0xBFFFFFFF),
    menu: Color(0xFFFFFFFF),
    accent: Color(0xFF1A56D6),
    background: [Color(0xFFF5F9FF), Color(0xFFE4EEFF), Color(0xFFCFE0FF)],
    glow: 0.6,
    success: Color(0xFF0F7350),
    warning: Color(0xFF965000),
    violet: Color(0xFF4A3AA7),
    danger: Color(0xFFC02C2C),
    amber: Color(0xFF8F5A00),
    chart: [
      Color(0xFF008300),
      Color(0xFF4A3AA7),
      Color(0xFFEDA100),
      Color(0xFFE34948),
    ],
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      other is! AppPalette || t < 0.5 ? this : other;
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }
}
