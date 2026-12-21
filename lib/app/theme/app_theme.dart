import 'package:flutter/material.dart';

/// Core brand palette. The game surfaces use the vibrant "night violet"
/// palette, the library (encyclopedia) keeps a calmer Material 3 scheme.
abstract final class AppPalette {
  static const ink = Color(0xFF1B1036);
  static const primary = Color(0xFF6C3BD1);
  static const primaryDark = Color(0xFFB79CFF);
  static const secondary = Color(0xFFFFC83D);
  static const coral = Color(0xFFFF5A6E);
  static const canvas = Color(0xFFF7F3FF);
  static const surface = Color(0xFFFFFFFF);
  static const darkCanvas = Color(0xFF140C2C);
  static const darkSurface = Color(0xFF221641);
}

/// Game-specific colours: gradients, feedback colours and accents.
abstract final class GamePalette {
  static const nightTop = Color(0xFF3B1E7A);
  static const nightBottom = Color(0xFF150A33);
  static const violet = Color(0xFF6C3BD1);
  static const magenta = Color(0xFFC2357F);
  static const teal = Color(0xFF2EC4A6);
  static const gold = Color(0xFFFFC83D);
  static const goldDeep = Color(0xFFF59E0B);
  static const correct = Color(0xFF22C55E);
  static const correctDeep = Color(0xFF15803D);
  static const wrong = Color(0xFFFF4D6D);
  static const wrongDeep = Color(0xFFB91C3C);
  static const card = Color(0xFFFFFFFF);
  static const cardInk = Color(0xFF241447);
  static const locked = Color(0xFF6B6385);

  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [nightTop, nightBottom],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFE08A), gold, goldDeep],
  );

  static const brandGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [violet, magenta],
  );
}

abstract final class AppSpacing {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x12 = 48.0;
}

abstract final class AppRadii {
  static const small = 12.0;
  static const medium = 18.0;
  static const large = 24.0;
  static const xl = 32.0;
  static const pill = 999.0;
}

abstract final class AppMotion {
  static const short = Duration(milliseconds: 140);
  static const medium = Duration(milliseconds: 220);
  static const long = Duration(milliseconds: 320);
  static const reveal = Duration(milliseconds: 600);
}

abstract final class AppTheme {
  static const _text = TextTheme(
    headlineLarge: TextStyle(fontSize: 32, height: 1.6, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(fontSize: 28, height: 1.7, fontWeight: FontWeight.w700),
    headlineSmall: TextStyle(fontSize: 24, height: 1.7, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontSize: 22, height: 1.8, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(fontSize: 18, height: 1.8, fontWeight: FontWeight.w700),
    bodyLarge: TextStyle(fontSize: 16, height: 1.9),
    bodyMedium: TextStyle(fontSize: 14, height: 1.9),
    labelLarge: TextStyle(fontSize: 14, height: 1.7, fontWeight: FontWeight.w700),
  );

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: isDark ? AppPalette.primaryDark : AppPalette.primary,
      brightness: brightness,
      surface: isDark ? AppPalette.darkSurface : AppPalette.surface,
      secondary: AppPalette.secondary,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppPalette.darkCanvas : AppPalette.canvas,
      visualDensity: VisualDensity.standard,
      textTheme: _text,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.medium)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
