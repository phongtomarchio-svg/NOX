import 'package:flutter/material.dart';

/// Tema "estate chiara" — sfondo cream, blu mare e blush/corallo.
/// Palette: navy #0A2947 · blu #4274D9 · sky #95CCDD · blush #F7AF9D · rose #C08497 · cream #F3E4C9.
class AppTheme {
  // Sfondo chiaro e caldo (mai bianco puro: tinta cream).
  static const Color bg = Color(0xFFF8F4EC);
  static const Color surface = Color(0xFFFFFDF8); // card
  static const Color surfaceHi = Color(0xFFEFEADD); // chip / campi
  static const Color surfaceCool = Color(0xFFE7F1F2); // sky tenue

  // Palette
  static const Color navy = Color(0xFF0A2947);
  static const Color indigo = Color(0xFF293681);
  static const Color primary = Color(0xFF4274D9); // blu mare
  static const Color accent = Color(0xFFEE7E5E); // corallo (blush più profondo)
  static const Color rose = Color(0xFFC08497); // old rose
  static const Color sky = Color(0xFF95CCDD);
  static const Color amber = Color(0xFFE0A458);

  // Testo
  static const Color text = Color(0xFF12233F);
  static const Color textMuted = Color(0xFF6E7689);

  // Gradienti firma
  static const List<Color> sunset = [Color(0xFFEE7E5E), Color(0xFFC08497), Color(0xFF4274D9)];
  static const List<Color> coralPink = [Color(0xFFF7AF9D), Color(0xFFC08497)];
  static const List<Color> sea = [Color(0xFF4274D9), Color(0xFF95CCDD)];

  static LinearGradient get sunsetGradient => const LinearGradient(
        colors: sunset, begin: Alignment.topLeft, end: Alignment.bottomRight);

  static ThemeData get dark => light; // compat: l'app ora è chiara

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.light,
        primary: primary,
        onPrimary: Colors.white,
        secondary: accent,
        tertiary: sky,
        surface: surface,
        onSurface: text,
      ),
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text).copyWith(
            headlineLarge: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5, color: text),
            headlineMedium: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.4, color: text),
            titleLarge: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.2, color: text),
            bodyMedium: const TextStyle(height: 1.4, color: text),
            labelLarge: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: text,
        iconTheme: IconThemeData(color: navy),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          side: const BorderSide(color: Color(0x33293681)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primary),
      ),
    );
  }

  /// Colore del badge Night Score in base al punteggio.
  static Color scoreColor(int score) {
    if (score >= 80) return accent; // corallo caldo
    if (score >= 60) return amber;
    return textMuted;
  }
}
