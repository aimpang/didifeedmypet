import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

class AppRadius {
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double full = 9999.0;
}

extension TextStyleContext on BuildContext {
  TextTheme get textStyles => Theme.of(this).textTheme;
}

class LightModeColors {
  static const primary = Color(0xFFE6E6FA);
  static const onPrimary = Color(0xFF2D2D4A);
  static const primaryContainer = Color(0xFFF0F0FF);
  static const onPrimaryContainer = Color(0xFF1A1A30);
  
  static const secondary = Color(0xFFFFD1DC);
  static const onSecondary = Color(0xFF4A2D35);
  static const secondaryContainer = Color(0xFFFFF0F4);
  static const onSecondaryContainer = Color(0xFF301A20);
  
  static const tertiary = Color(0xFFB5EAD7);
  static const onTertiary = Color(0xFF1A4030);
  
  static const error = Color(0xFFFFADAD);
  static const onError = Color(0xFF4A1A1A);
  static const errorContainer = Color(0xFFFFD6D6);
  static const onErrorContainer = Color(0xFF330D0D);
  
  static const background = Color(0xFFFEFEFF);
  static const onBackground = Color(0xFF2A2A35);
  static const surface = Color(0xFFFEFEFF);
  static const onSurface = Color(0xFF2A2A35);
  
  static const surfaceVariant = Color(0xFFF0F0F8);
  static const onSurfaceVariant = Color(0xFF45454F);
  
  static const outline = Color(0xFF9090A0);
  static const divider = Color(0xFFE0E0E8);
}

class DarkModeColors {
  static const primary = Color(0xFFC8C8F0);
  static const onPrimary = Color(0xFF30304A);
  static const primaryContainer = Color(0xFF404060);
  static const onPrimaryContainer = Color(0xFFE6E6FA);
  
  static const secondary = Color(0xFFF0B8C8);
  static const onSecondary = Color(0xFF4A2830);
  static const secondaryContainer = Color(0xFF603848);
  static const onSecondaryContainer = Color(0xFFFFD1DC);
  
  static const tertiary = Color(0xFF90D0B8);
  static const onTertiary = Color(0xFF183828);
  
  static const error = Color(0xFFF0A0A0);
  static const onError = Color(0xFF4A1818);
  static const errorContainer = Color(0xFF602828);
  static const onErrorContainer = Color(0xFFFFD6D6);
  
  static const background = Color(0xFF1A1A20);
  static const onBackground = Color(0xFFE8E8F0);
  static const surface = Color(0xFF1A1A20);
  static const onSurface = Color(0xFFE8E8F0);
  
  static const surfaceVariant = Color(0xFF40404A);
  static const onSurfaceVariant = Color(0xFFC8C8D0);
  
  static const outline = Color(0xFF7070A0);
  static const divider = Color(0xFF40404A);
}

ThemeData get lightTheme => ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.light(
    primary: LightModeColors.primary,
    onPrimary: LightModeColors.onPrimary,
    primaryContainer: LightModeColors.primaryContainer,
    onPrimaryContainer: LightModeColors.onPrimaryContainer,
    secondary: LightModeColors.secondary,
    onSecondary: LightModeColors.onSecondary,
    tertiary: LightModeColors.tertiary,
    onTertiary: LightModeColors.onTertiary,
    error: LightModeColors.error,
    onError: LightModeColors.onError,
    errorContainer: LightModeColors.errorContainer,
    onErrorContainer: LightModeColors.onErrorContainer,
    surface: LightModeColors.surface,
    onSurface: LightModeColors.onSurface,
    surfaceContainerHighest: LightModeColors.surfaceVariant,
    onSurfaceVariant: LightModeColors.onSurfaceVariant,
    outline: LightModeColors.outline,
    outlineVariant: LightModeColors.divider,
  ),
  brightness: Brightness.light,
  scaffoldBackgroundColor: LightModeColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: LightModeColors.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: LightModeColors.divider, width: 1),
    ),
  ),
  textTheme: _buildTextTheme(),
);

ThemeData get darkTheme => ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.dark(
    primary: DarkModeColors.primary,
    onPrimary: DarkModeColors.onPrimary,
    primaryContainer: DarkModeColors.primaryContainer,
    onPrimaryContainer: DarkModeColors.onPrimaryContainer,
    secondary: DarkModeColors.secondary,
    onSecondary: DarkModeColors.onSecondary,
    tertiary: DarkModeColors.tertiary,
    onTertiary: DarkModeColors.onTertiary,
    error: DarkModeColors.error,
    onError: DarkModeColors.onError,
    errorContainer: DarkModeColors.errorContainer,
    onErrorContainer: DarkModeColors.onErrorContainer,
    surface: DarkModeColors.surface,
    onSurface: DarkModeColors.onSurface,
    surfaceContainerHighest: DarkModeColors.surfaceVariant,
    onSurfaceVariant: DarkModeColors.onSurfaceVariant,
    outline: DarkModeColors.outline,
    outlineVariant: DarkModeColors.divider,
  ),
  brightness: Brightness.dark,
  scaffoldBackgroundColor: DarkModeColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: DarkModeColors.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: DarkModeColors.divider, width: 1),
    ),
  ),
  textTheme: _buildTextTheme(),
);

TextTheme _buildTextTheme() {
  return TextTheme(
    displayLarge: GoogleFonts.outfit(fontSize: 57.0, fontWeight: FontWeight.w400, height: 1.12),
    displayMedium: GoogleFonts.outfit(fontSize: 45.0, fontWeight: FontWeight.w400, height: 1.16),
    displaySmall: GoogleFonts.outfit(fontSize: 36.0, fontWeight: FontWeight.w400, height: 1.22),
    headlineLarge: GoogleFonts.outfit(fontSize: 32.0, fontWeight: FontWeight.w400, height: 1.25),
    headlineMedium: GoogleFonts.outfit(fontSize: 28.0, fontWeight: FontWeight.w400, height: 1.29),
    headlineSmall: GoogleFonts.outfit(fontSize: 24.0, fontWeight: FontWeight.w400, height: 1.33),
    titleLarge: GoogleFonts.outfit(fontSize: 22.0, fontWeight: FontWeight.w400, height: 1.27),
    titleMedium: GoogleFonts.outfit(fontSize: 16.0, fontWeight: FontWeight.w500, height: 1.5),
    titleSmall: GoogleFonts.outfit(fontSize: 14.0, fontWeight: FontWeight.w500, height: 1.43),
    labelLarge: GoogleFonts.outfit(fontSize: 14.0, fontWeight: FontWeight.w500, height: 1.43),
    labelMedium: GoogleFonts.outfit(fontSize: 12.0, fontWeight: FontWeight.w500, height: 1.33),
    labelSmall: GoogleFonts.outfit(fontSize: 11.0, fontWeight: FontWeight.w500, height: 1.45),
    bodyLarge: GoogleFonts.outfit(fontSize: 16.0, fontWeight: FontWeight.w400, height: 1.5),
    bodyMedium: GoogleFonts.outfit(fontSize: 14.0, fontWeight: FontWeight.w400, height: 1.43),
    bodySmall: GoogleFonts.outfit(fontSize: 12.0, fontWeight: FontWeight.w400, height: 1.33),
  );
}

/// Enables click-and-drag scrolling on desktop/web (in addition to touch).
///
/// This makes horizontal carousels (like the pet pills) draggable with a mouse
/// inside the Dreamflow preview.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.unknown,
      };
}
