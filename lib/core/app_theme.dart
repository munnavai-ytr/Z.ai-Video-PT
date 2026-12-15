import 'package:flutter/material.dart';

/// CapCut-style dark pro theme. One source of truth for every color in the app.
class AppTheme {
  static const bg = Color(0xFF0B0F1A);
  static const surface = Color(0xFF151A28);
  static const surfaceHi = Color(0xFF1E2537);
  static const border = Color(0xFF2A3347);
  static const accent = Color(0xFF5B8CFF);
  static const accentGrad = Color(0xFF9D5CFF);
  static const text = Color(0xFFEAEFF7);
  static const textDim = Color(0xFF9AA3B5);
  static const danger = Color(0xFFFF5C7A);
  static const ok = Color(0xFF3DDC97);

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: accentGrad,
          surface: surface,
          error: danger,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: text,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: const CardThemeData(
          color: surface,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: accent),
          ),
          hintStyle: const TextStyle(color: textDim),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
}
