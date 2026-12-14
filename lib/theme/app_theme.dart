import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Palette de BusWatch Campus : bleu nuit, bleu électrique et verre dépoli.
abstract final class AppColors {
  static const Color navy = Color(0xFF020A2B);
  static const Color deep = Color(0xFF06185F);
  static const Color royal = Color(0xFF0B3AA8);
  static const Color electric = Color(0xFF2F7BFF);
  static const Color sky = Color(0xFF6CB2FF);
  static const Color amber = Color(0xFFFFB547);
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFFA94D);
  static const Color danger = Color(0xFFFF6B6B);
  static const Color violet = Color(0xFF8B8BFF);
}

/// Thèmes clair et sombre ; l'application suit le réglage du téléphone.
abstract final class AppTheme {
  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static ThemeData light() => _build(Brightness.light, AppPalette.light);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.electric,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.electric,
          onPrimary: Colors.white,
          secondary: p.accent,
          surface: isDark ? AppColors.deep : p.menu,
          onSurface: p.text,
          error: p.danger,
          errorContainer: p.danger.withValues(alpha: isDark ? 0.22 : 0.14),
          onErrorContainer: p.text,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      extensions: [p],
      scaffoldBackgroundColor: p.background.first,
      canvasColor: p.menu,
      textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
      iconTheme: IconThemeData(color: p.text),
      dividerTheme: DividerThemeData(color: p.text.withValues(alpha: 0.12)),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: p.text,
        // Barre d'état lisible dans les deux modes (fond transparent).
        systemOverlayStyle:
            (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: p.text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.glass,
        labelStyle: TextStyle(color: p.textMid),
        hintStyle: TextStyle(color: p.textLow),
        prefixIconColor: p.textMid,
        suffixIconColor: p.textMid,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(p.glassBorder),
        enabledBorder: border(p.glassBorder),
        disabledBorder: border(p.text.withValues(alpha: 0.10)),
        focusedBorder: border(p.accent, 1.6),
        errorBorder: border(p.danger),
        focusedErrorBorder: border(p.danger, 1.6),
        errorStyle: TextStyle(color: p.danger),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.glass,
        selectedColor: AppColors.electric,
        disabledColor: p.text.withValues(alpha: 0.06),
        side: BorderSide(color: p.glassBorder),
        labelStyle: TextStyle(color: p.text, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: Colors.white,
        iconTheme: IconThemeData(color: p.text),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.electric,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.text.withValues(alpha: 0.14),
          disabledForegroundColor: p.text.withValues(alpha: 0.5),
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.menu,
        contentTextStyle: TextStyle(color: p.text),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    );
  }
}
