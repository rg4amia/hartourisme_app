import 'package:flutter/material.dart';

abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppTheme {
  static final light = _build(
    const ColorScheme.light(
      primary: Color(0xFF0F4C81),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFEAF2FF),
      onPrimaryContainer: Color(0xFF0F4C81),
      secondary: Color(0xFF0B6B61),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFDDF5F2),
      onSecondaryContainer: Color(0xFF0B6B61),
      tertiaryContainer: Color(0xFFFFF1DC),
      onTertiaryContainer: Color(0xFF8A4B00),
      error: Color(0xFFB42318),
      onError: Colors.white,
      surface: Color(0xFFF8FBFF),
      onSurface: Color(0xFF0F172A),
      surfaceContainer: Colors.white,
      onSurfaceVariant: Color(0xFF51627C),
      outline: Color(0xFF71829B),
      outlineVariant: Color(0xFFDCE7F4),
    ),
  );

  static final dark = _build(
    const ColorScheme.dark(
      primary: Color(0xFF8CC4F2),
      onPrimary: Color(0xFF08233C),
      primaryContainer: Color(0xFF1A2F47),
      onPrimaryContainer: Color(0xFF8CC4F2),
      secondary: Color(0xFF7CE0D6),
      onSecondary: Color(0xFF08233C),
      secondaryContainer: Color(0xFF12403D),
      onSecondaryContainer: Color(0xFF7CE0D6),
      tertiaryContainer: Color(0xFF43300F),
      onTertiaryContainer: Color(0xFFFFCE8A),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      surface: Color(0xFF0B1624),
      onSurface: Color(0xFFF1F6FC),
      surfaceContainer: Color(0xFF132235),
      onSurfaceVariant: Color(0xFFA9BAD0),
      outline: Color(0xFF7F92AB),
      outlineVariant: Color(0xFF24384F),
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(colorScheme: colors, fontFamily: 'Inter');
    final radius = BorderRadius.circular(14);
    const buttonText = TextStyle(
      fontFamily: 'Inter',
      fontWeight: FontWeight.w600,
      fontSize: 16,
    );
    const title = TextStyle(
      fontFamily: 'Epilogue',
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    );
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.merge(title),
        titleLarge: base.textTheme.titleLarge?.merge(title),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: colors.primary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: buttonText,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainer,
        errorMaxLines: 3,
        border: border(colors.outline),
        enabledBorder: border(colors.outline),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainer,
        indicatorColor: colors.primaryContainer,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
