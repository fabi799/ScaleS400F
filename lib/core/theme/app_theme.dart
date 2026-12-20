import 'package:material_ui/material_ui.dart';

/// Paleta semántica calmada con contraste WCAG AA para gráficos y estados.
class AppColors {
  const AppColors._();

  // Dark surfaces
  static const darkBackground = Color(0xFF0B0F14);
  static const darkSurface = Color(0xFF131A24);
  static const darkSurfaceElevated = Color(0xFF1B2533);
  static const darkBorder = Color(0xFF263447);

  // Light surfaces
  static const lightBackground = Color(0xFFF4F7FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceElevated = Color(0xFFEAF0F6);
  static const lightBorder = Color(0xFFD5DFEA);

  // Semantic accents
  static const primary = Color(0xFF2DD4BF);
  static const primaryLightMode = Color(0xFF0F766E);
  static const secondary = Color(0xFF60A5FA);
  static const optimal = Color(0xFF34D399);
  static const optimalDark = Color(0xFF059669);
  static const warning = Color(0xFFFBBF24);
  static const warningDark = Color(0xFFD97706);
  static const alert = Color(0xFFF87171);
  static const alertDark = Color(0xFFDC2626);
  static const purple = Color(0xFFA78BFA);
}

/// Estilos tipográficos con cifras tabulares obligatorias para valores numéricos.
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle numeric(
    TextStyle? base, {
    FontWeight? fontWeight,
    double? fontSize,
    Color? color,
  }) {
    return (base ?? const TextStyle()).copyWith(
      fontWeight: fontWeight,
      fontSize: fontSize,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: Color(0xFF042F2E),
      secondary: AppColors.secondary,
      onSecondary: Color(0xFF082F49),
      surface: AppColors.darkSurface,
      onSurface: Color(0xFFE6EDF5),
      surfaceContainerHighest: AppColors.darkSurfaceElevated,
      outline: AppColors.darkBorder,
      error: AppColors.alert,
      onError: Color(0xFF450A0A),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: Color(0xFF16383B),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: Color(0xFF16383B),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.primaryLightMode,
      onPrimary: Colors.white,
      secondary: Color(0xFF2563EB),
      onSecondary: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: Color(0xFF0F172A),
      surfaceContainerHighest: AppColors.lightSurfaceElevated,
      outline: AppColors.lightBorder,
      error: AppColors.alertDark,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
