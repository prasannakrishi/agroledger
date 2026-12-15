import 'package:flutter/material.dart';

/// Application theme derived from the working palette in docs/BRANDING.md.
///
/// The palette is provisional until the approved logo exports are added.
abstract final class AppTheme {
  static const Color deepGreen = Color(0xFF176B3A);
  static const Color freshGreen = Color(0xFF49A96B);
  static const Color warmGold = Color(0xFFE6B94F);
  static const Color charcoal = Color(0xFF25332B);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: deepGreen,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(centerTitle: false),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
