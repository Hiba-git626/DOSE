import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Palette du cahier des charges.
class AppColors {
  static const night = Color(0xFF01242B);
  static const forest = Color(0xFF0C5E66);
  static const emerald = Color(0xFF2EAB9B);

  /// Teal plus foncé pour les interrupteurs : l'émeraude seul manque de contraste sur le fond papier.
  static const teal = Color(0xFF1B8577);
  static const mint = Color(0xFF8FDCCF);
  static const gold = Color(0xFFF6C752);
  static const coral = Color(0xFFFF6F4F);

  /// Corail foncé pour les messages d'erreur sur fond clair.
  static const brick = Color(0xFFB8402A);
  static const paper = Color(0xFFF9F8F4);
}

/// Thème de l'application : fond papier, texte nuit (E02 à E04).
ThemeData buildLightTheme() => _buildTheme(Brightness.light);

/// Thème de l'écran d'accueil E01 : fond nuit, texte papier.
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark);

/// Bricolage Grotesque pour les titres et les chiffres, DM Sans pour le texte.
TextTheme _buildTextTheme(Color color) {
  final base = ThemeData().textTheme.apply(bodyColor: color, displayColor: color);
  final body = GoogleFonts.getTextTheme('DM Sans', base);
  return body.copyWith(
    displayLarge: GoogleFonts.getFont('Bricolage Grotesque',
        textStyle: body.displayLarge, fontWeight: FontWeight.w800),
    headlineMedium: GoogleFonts.getFont('Bricolage Grotesque',
        textStyle: body.headlineMedium, fontWeight: FontWeight.w700),
    titleLarge: GoogleFonts.getFont('Bricolage Grotesque',
        textStyle: body.titleLarge, fontWeight: FontWeight.w700),
  );
}

ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final background = dark ? AppColors.night : AppColors.paper;
  final foreground = dark ? AppColors.paper : AppColors.night;
  final secondaryText = dark ? AppColors.mint : AppColors.forest;

  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.emerald,
    brightness: brightness,
  ).copyWith(
    surface: background,
    onSurface: foreground,
    onSurfaceVariant: secondaryText,
    primary: AppColors.emerald,
    onPrimary: dark ? AppColors.night : Colors.white,
    secondary: AppColors.gold,
    onSecondary: AppColors.night,
    error: dark ? AppColors.coral : AppColors.brick,
    onError: dark ? AppColors.night : Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    textTheme: _buildTextTheme(foreground),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: dark ? AppColors.gold : AppColors.night,
        foregroundColor: dark ? AppColors.night : AppColors.paper,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.getFont('Bricolage Grotesque',
            fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: secondaryText),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? AppColors.teal : null,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : null,
      ),
    ),
  );
}