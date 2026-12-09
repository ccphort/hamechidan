import 'package:flutter/material.dart';

abstract final class AppPalette {
  static const ink = Color(0xFF243238);
  static const primary = Color(0xFF176B65);
  static const primaryDark = Color(0xFF8BD2C4);
  static const secondary = Color(0xFFE99A42);
  static const coral = Color(0xFFE47767);
  static const canvas = Color(0xFFFFF9F1);
  static const surface = Color(0xFFFFFFFF);
  static const darkCanvas = Color(0xFF151F22);
  static const darkSurface = Color(0xFF202D30);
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
  static const pill = 999.0;
}

abstract final class AppMotion {
  static const short = Duration(milliseconds: 140);
  static const medium = Duration(milliseconds: 220);
  static const long = Duration(milliseconds: 320);
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.light,
      surface: AppPalette.surface,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.canvas,
      visualDensity: VisualDensity.standard,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 28, height: 1.8, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontSize: 22, height: 1.8, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 18, height: 1.8, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 16, height: 1.9),
        bodyMedium: TextStyle(fontSize: 14, height: 1.9),
        labelLarge: TextStyle(fontSize: 14, height: 1.7, fontWeight: FontWeight.w600),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppPalette.primaryDark,
      brightness: Brightness.dark,
      surface: AppPalette.darkSurface,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.darkCanvas,
      visualDensity: VisualDensity.standard,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 28, height: 1.8, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontSize: 22, height: 1.8, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 18, height: 1.8, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 16, height: 1.9),
        bodyMedium: TextStyle(fontSize: 14, height: 1.9),
        labelLarge: TextStyle(fontSize: 14, height: 1.7, fontWeight: FontWeight.w600),
      ),
    );
  }
}
