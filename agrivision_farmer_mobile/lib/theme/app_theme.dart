import 'package:flutter/material.dart';

class AppTheme {
  static const forest = Color(0xFF1F6B3A);
  static const forestDark = Color(0xFF174D2A);
  static const beige = Color(0xFFF6EFE3);
  static const cream = Color(0xFFFFFCF7);
  static const surface = Color(0xFFFFFFFF);
  static const softSurface = Color(0xFFFBF7EF);
  static const soil = Color(0xFF7A5938);
  static const text = Color(0xFF1B2A20);
  static const mutedText = Color(0xFF647067);
  static const border = Color(0xFFE5D9C8);
  static const dry = Color(0xFFB42318);
  static const moderate = Color(0xFFB7791F);
  static const wet = Color(0xFF207A3A);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      primary: forest,
      secondary: soil,
      surface: cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: beige,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: beige,
        foregroundColor: text,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: surface,
        shadowColor: const Color(0x1A1F6B3A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: forest, width: 2),
        ),
        labelStyle: const TextStyle(color: mutedText, fontSize: 15),
        helperStyle: const TextStyle(color: mutedText, fontSize: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: forestDark,
          minimumSize: const Size.fromHeight(54),
          side: const BorderSide(color: forest),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: forest,
        unselectedItemColor: Color(0xFF69756E),
        type: BottomNavigationBarType.fixed,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: forest.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected) ? forest : mutedText,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? forest : mutedText,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: text,
          fontWeight: FontWeight.w800,
          fontSize: 32,
          height: 1.08,
        ),
        headlineMedium: TextStyle(
          color: text,
          fontWeight: FontWeight.w800,
          fontSize: 26,
          height: 1.12,
        ),
        titleLarge: TextStyle(
          color: text,
          fontWeight: FontWeight.w800,
          fontSize: 20,
          height: 1.18,
        ),
        titleMedium: TextStyle(
          color: text,
          fontWeight: FontWeight.w700,
          fontSize: 16,
          height: 1.22,
        ),
        bodyLarge: TextStyle(color: text, fontSize: 17, height: 1.38),
        bodyMedium: TextStyle(color: text, fontSize: 15, height: 1.35),
        bodySmall: TextStyle(color: mutedText, fontSize: 13, height: 1.3),
        labelLarge: TextStyle(
          color: text,
          fontSize: 14,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    );
  }
}
