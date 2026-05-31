import 'package:flutter/material.dart';
class AppTheme {
  // 🎨 COLORES BASE
  static const Color primary = Color(0xFF111111); // negro fuerte
  static const Color secondary = Color(0xFF6C757D); // gris elegante

  // 🔥 NUEVO (menos blanco, más premium)
  static const Color background = Color(0xFFF1F3F5); // gris claro suave
  static const Color surface = Color(0xFFE9ECEF); // tarjetas
  static const Color inputFill = Color(0xFFF8F9FA); // inputs suaves

  static const Color accent = Color(0xFF2F80ED);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        error: Colors.red,
        onError: Colors.white,
        background: background,
        onBackground: Colors.black,
        surface: surface,
        onSurface: Colors.black,
      ),

      scaffoldBackgroundColor: background,

      // 🧾 TEXTOS
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: primary,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: primary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: Colors.black87,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Colors.black54,
        ),
      ),

      // 🔘 BOTONES
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // 🧱 INPUTS (🔥 mejorados)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: Colors.black38),
      ),

      // 🔝 APPBAR (🔥 ya no blanco plano)
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primary),
        titleTextStyle: TextStyle(
          color: primary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}