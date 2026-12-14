import 'package:material_ui/material_ui.dart';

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

  /// Fond des menus déroulants et du tiroir.
  static const Color menu = Color(0xFF0A1C6B);

  static Color get textMid => Colors.white.withValues(alpha: 0.78);
  static Color get textLow => Colors.white.withValues(alpha: 0.56);
  static Color get glass => Colors.white.withValues(alpha: 0.10);
  static Color get glassBorder => Colors.white.withValues(alpha: 0.22);
}

/// Thème sombre global de l'application.
abstract final class AppTheme {
  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.electric,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.electric,
          onPrimary: Colors.white,
          secondary: AppColors.sky,
          surface: AppColors.deep,
          onSurface: Colors.white,
          error: AppColors.danger,
          errorContainer: AppColors.danger.withValues(alpha: 0.22),
          onErrorContainer: Colors.white,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.navy,
      canvasColor: AppColors.menu,
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      dividerTheme: DividerThemeData(
        color: Colors.white.withValues(alpha: 0.12),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.glass,
        labelStyle: TextStyle(color: AppColors.textMid),
        hintStyle: TextStyle(color: AppColors.textLow),
        prefixIconColor: AppColors.textMid,
        suffixIconColor: AppColors.textMid,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(AppColors.glassBorder),
        enabledBorder: border(AppColors.glassBorder),
        disabledBorder: border(Colors.white.withValues(alpha: 0.10)),
        focusedBorder: border(AppColors.sky, 1.6),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.6),
        errorStyle: const TextStyle(color: AppColors.danger),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.10),
        selectedColor: AppColors.electric,
        disabledColor: Colors.white.withValues(alpha: 0.06),
        side: BorderSide(color: AppColors.glassBorder),
        labelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        checkmarkColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.electric,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white.withValues(alpha: 0.14),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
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
        backgroundColor: AppColors.menu,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.sky,
      ),
    );
  }
}
