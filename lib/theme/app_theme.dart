/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';

class AppTheme {
  static const Color deepNavy = Color(0xFF041A2F);
  static const Color cobalt = Color(0xFF063B63);
  static const Color tealAccent = Color(0xFF2ED8A7);
  static const Color aqua = Color(0xFF2C9FF0);
  static const Color darkBackground = Color(0xFF010A16);

  static ThemeData light() {
    const brightness = Brightness.dark;

    return ThemeData(
      brightness: brightness,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: darkBackground,
      colorScheme: ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: tealAccent,
        primary: aqua,
        onPrimary: Colors.white,
        secondary: tealAccent,
        background: darkBackground,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        hintStyle: TextStyle(
          color: Colors.white.withOpacity(0.6),
        ),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        backgroundColor: Colors.white.withOpacity(0.1),
        selectedColor: tealAccent.withOpacity(0.35),
        labelStyle: const TextStyle(color: Colors.white),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        secondarySelectedColor: aqua,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          backgroundColor: tealAccent,
          foregroundColor: Colors.black,
        ),
      ),
    );
  }
}


