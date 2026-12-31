import 'package:flutter/material.dart';

/// Consistent spacing tokens for ColourCalm.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Material 3 light and dark themes for ColourCalm.
abstract final class AppTheme {
  // Brand palette: lavender, sage green, blush pink, cream, and dark ink text.
  static const Color lavender = Color(0xFF8B7EC8);
  static const Color sageGreen = Color(0xFF7FA98E);
  static const Color blushPink = Color(0xFFE7B6C1);
  static const Color cream = Color(0xFFFAF6F0);
  static const Color darkText = Color(0xFF23202A);

  static const Color _darkSurface = Color(0xFF17151C);
  static const Color _darkCard = Color(0xFF221F2A);
  static const Color _lightCard = Color(0xFFFFFCF8);

  static const BorderRadius _cardRadius = BorderRadius.all(Radius.circular(20));

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: lavender,
      brightness: Brightness.light,
      primary: lavender,
      secondary: sageGreen,
      tertiary: blushPink,
      surface: cream,
      onSurface: darkText,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: cream,
      textTheme: ThemeData.light().textTheme.apply(
            bodyColor: darkText,
            displayColor: darkText,
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: _lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: _cardRadius),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: lavender,
      brightness: Brightness.dark,
      primary: const Color(0xFFB3A7E6),
      secondary: const Color(0xFF9AC2A7),
      tertiary: const Color(0xFFF0C7D0),
      surface: _darkSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _darkSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: _darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: _cardRadius),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
