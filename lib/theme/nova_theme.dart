import 'package:flutter/material.dart';

class NovaTheme {
  static const Color background = Color(0xFF050507);
  static const Color surface = Color(0xFF101018);
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color glowPurple = Color(0xFFA78BFA);
  static const Color silverText = Color(0xFFE5E7EB);
  static const Color mutedSilver = Color(0xFF9CA3AF);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: accentPurple,
        secondary: glowPurple,
        surface: surface,
        onSurface: silverText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: silverText,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
        iconTheme: IconThemeData(color: silverText),
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: accentPurple.withOpacity(0.18)),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: silverText,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.6,
        ),
        bodyLarge: TextStyle(color: silverText, fontSize: 15),
        bodyMedium: TextStyle(color: mutedSilver, fontSize: 13),
      ),
    );
  }
}
