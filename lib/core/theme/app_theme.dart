import 'package:material_ui/material_ui.dart';

/// Paleta semántica base y tokens de estado (contraste WCAG AA).
class AppColors {
  const AppColors._();

  // Dark surfaces (default Instrumento S400)
  static const darkBackground = Color(0xFF0B0F14);
  static const darkSurface = Color(0xFF131A24);
  static const darkSurfaceElevated = Color(0xFF1B2533);
  static const darkBorder = Color(0xFF263447);

  // Light surfaces (default Braun 1968)
  static const lightBackground = Color(0xFFF0EDE5);
  static const lightSurface = Color(0xFFF8F6F0);
  static const lightSurfaceElevated = Color(0xFFE4E0D6);
  static const lightBorder = Color(0xFFCBC6BA);

  // Semantic accents
  static const primary = Color(0xFF2DD4BF);
  static const primaryLightMode = Color(0xFFE05315);
  static const secondary = Color(0xFF60A5FA);
  static const optimal = Color(0xFF34D399);
  static const optimalDark = Color(0xFF059669);
  static const warning = Color(0xFFFBBF24);
  static const warningDark = Color(0xFFD97706);
  static const alert = Color(0xFFF87171);
  static const alertDark = Color(0xFFDC2626);
  static const purple = Color(0xFFA78BFA);
}

/// 8 temas originales inspirados en diseño industrial, prensa editorial,
/// arquitectura nórdica, artesanía japonesa y relojería analógica.
enum AppThemePreset {
  instrumentS400(
    id: 'instrument_s400',
    name: 'Instrumento S400',
    categoryTag: 'Oscuro · Precisión',
    description: 'Grafito clínico y acento salvia técnico para lectura rápida.',
    brightness: Brightness.dark,
    canvas: Color(0xFF0B0F14),
    surface: Color(0xFF131A24),
    surfaceElevated: Color(0xFF1B2533),
    border: Color(0xFF263447),
    ink: Color(0xFFE6EDF5),
    primary: Color(0xFF2DD4BF),
    onPrimary: Color(0xFF042F2E),
    secondary: Color(0xFF60A5FA),
    onSecondary: Color(0xFF082F49),
    indicator: Color(0xFF16383B),
    cardRadius: 14,
  ),
  gruvboxWarm(
    id: 'gruvbox_studio',
    name: 'Gruvbox Studio',
    categoryTag: 'Oscuro · Analógico 70s',
    description: 'Carbón cálido terroso con ocre y salvia sin fatiga nocturna.',
    brightness: Brightness.dark,
    canvas: Color(0xFF1D2021),
    surface: Color(0xFF282828),
    surfaceElevated: Color(0xFF32302F),
    border: Color(0xFF504945),
    ink: Color(0xFFEBDBB2),
    primary: Color(0xFFD79921),
    onPrimary: Color(0xFF1D2021),
    secondary: Color(0xFF8EC07C),
    onSecondary: Color(0xFF1D2021),
    indicator: Color(0xFF3C3836),
    cardRadius: 8,
  ),
  nordPolar(
    id: 'nord_fjord',
    name: 'Nord Fjord',
    categoryTag: 'Oscuro · Nórdico',
    description: 'Pizarra ártica escandinava con azul escarcha y liquen.',
    brightness: Brightness.dark,
    canvas: Color(0xFF242933),
    surface: Color(0xFF2E3440),
    surfaceElevated: Color(0xFF3B4252),
    border: Color(0xFF4C566A),
    ink: Color(0xFFECEFF4),
    primary: Color(0xFF88C0D0),
    onPrimary: Color(0xFF1E2530),
    secondary: Color(0xFFA3BE8C),
    onSecondary: Color(0xFF1E2530),
    indicator: Color(0xFF3B4252),
    cardRadius: 12,
  ),
  espressoNoir(
    id: 'espresso_brass',
    name: 'Espresso & Latón',
    categoryTag: 'Oscuro · Relojería',
    description: 'Cuero café profundo y latón cepillado estilo esfera vintage.',
    brightness: Brightness.dark,
    canvas: Color(0xFF14110F),
    surface: Color(0xFF1D1916),
    surfaceElevated: Color(0xFF29231E),
    border: Color(0xFF3D342C),
    ink: Color(0xFFEFE7DC),
    primary: Color(0xFFC99752),
    onPrimary: Color(0xFF1B140C),
    secondary: Color(0xFF8C9A7E),
    onSecondary: Color(0xFF14110F),
    indicator: Color(0xFF332920),
    cardRadius: 12,
  ),
  braunAnalog(
    id: 'braun_1968',
    name: 'Braun 1968',
    categoryTag: 'Claro · Dieter Rams',
    description: 'Plástico mate crema anti-reflejos y naranja señal funcional.',
    brightness: Brightness.light,
    canvas: Color(0xFFF0EDE5),
    surface: Color(0xFFF8F6F0),
    surfaceElevated: Color(0xFFE4E0D6),
    border: Color(0xFFCBC6BA),
    ink: Color(0xFF1F1F1D),
    primary: Color(0xFFE05315),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF5C6158),
    onSecondary: Color(0xFFFFFFFF),
    indicator: Color(0xFFE4D7CE),
    cardRadius: 8,
  ),
  wabiSabi(
    id: 'wabi_sabi_kyoto',
    name: 'Wabi-Sabi Kyoto',
    categoryTag: 'Claro · Japandi',
    description:
        'Papel washi sin blanquear, tinta sumi, arcilla cruda y cedro.',
    brightness: Brightness.light,
    canvas: Color(0xFFF4EFE6),
    surface: Color(0xFFFBF8F2),
    surfaceElevated: Color(0xFFE8E0D2),
    border: Color(0xFFD4C9B3),
    ink: Color(0xFF2C2523),
    primary: Color(0xFFB55837),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF5E7153),
    onSecondary: Color(0xFFFFFFFF),
    indicator: Color(0xFFE8D8CC),
    cardRadius: 16,
  ),
  swissMonolith(
    id: 'swiss_monolith',
    name: 'Swiss Monolith',
    categoryTag: 'Claro · Editorial Suizo',
    description:
        'Cuadrícula precisa de alto contraste y Azul Internacional Klein.',
    brightness: Brightness.light,
    canvas: Color(0xFFF5F5F2),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEAEAE6),
    border: Color(0xFFC9C9C4),
    ink: Color(0xFF111111),
    primary: Color(0xFF0033CC),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFC8232C),
    onSecondary: Color(0xFFFFFFFF),
    indicator: Color(0xFFDCE3F7),
    cardRadius: 4,
  ),
  editorialGazette(
    id: 'editorial_monocle',
    name: 'Editorial Monocle',
    categoryTag: 'Claro · Prensa Impresa',
    description: 'Papel crema de revista, tinta espresso, burdeos y ocre.',
    brightness: Brightness.light,
    canvas: Color(0xFFF4F1EA),
    surface: Color(0xFFFBF9F4),
    surfaceElevated: Color(0xFFE8E3D8),
    border: Color(0xFFD5CEC0),
    ink: Color(0xFF1A1816),
    primary: Color(0xFF7A2E33),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF9C7A2C),
    onSecondary: Color(0xFFFFFFFF),
    indicator: Color(0xFFEBDCDF),
    cardRadius: 10,
  );

  const AppThemePreset({
    required this.id,
    required this.name,
    required this.categoryTag,
    required this.description,
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.ink,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.indicator,
    required this.cardRadius,
  });

  final String id;
  final String name;
  final String categoryTag;
  final String description;
  final Brightness brightness;
  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color ink;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color indicator;
  final double cardRadius;

  bool get isDark => brightness == Brightness.dark;

  static AppThemePreset fromId(String? id) {
    if (id == null || id.isEmpty) return AppThemePreset.instrumentS400;
    return AppThemePreset.values.firstWhere(
      (p) => p.id == id,
      orElse: () => AppThemePreset.instrumentS400,
    );
  }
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

  static ThemeData dark() => fromPreset(AppThemePreset.instrumentS400);

  static ThemeData light() => fromPreset(AppThemePreset.braunAnalog);

  static ThemeData fromPreset(AppThemePreset preset) {
    final isDark = preset.isDark;
    final scheme = isDark
        ? ColorScheme.dark(
            primary: preset.primary,
            onPrimary: preset.onPrimary,
            secondary: preset.secondary,
            onSecondary: preset.onSecondary,
            surface: preset.surface,
            onSurface: preset.ink,
            surfaceContainerHighest: preset.surfaceElevated,
            outline: preset.border,
            error: AppColors.alert,
            onError: const Color(0xFF450A0A),
          )
        : ColorScheme.light(
            primary: preset.primary,
            onPrimary: preset.onPrimary,
            secondary: preset.secondary,
            onSecondary: preset.onSecondary,
            surface: preset.surface,
            onSurface: preset.ink,
            surfaceContainerHighest: preset.surfaceElevated,
            outline: preset.border,
            error: AppColors.alertDark,
            onError: Colors.white,
          );

    final radius = BorderRadius.circular(preset.cardRadius);
    final inputRadius = BorderRadius.circular(
      (preset.cardRadius - 2).clamp(4.0, 14.0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: preset.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: preset.canvas,
      appBarTheme: AppBarTheme(
        backgroundColor: preset.surface,
        foregroundColor: preset.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: preset.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: preset.border),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: preset.surface,
        indicatorColor: preset.indicator,
        selectedIconTheme: IconThemeData(color: preset.primary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: preset.surface,
        indicatorColor: preset.indicator,
      ),
      dividerTheme: DividerThemeData(color: preset.border, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: preset.surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: preset.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: preset.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: preset.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: preset.surfaceElevated,
        selectedColor: preset.indicator,
        side: BorderSide(color: preset.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            (preset.cardRadius - 4).clamp(4.0, 12.0),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
