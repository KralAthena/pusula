import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color backgroundDark = Color(0xFF0F0F13);
  /// Yumuşak yeşil (bakiye) – göz yormaz
  static const Color neonGreen = Color(0xFF66BB6A);
  /// Yumuşak mor – göz yormaz (ekranda az kullan)
  static const Color neonPurple = Color(0xFF7E57C2);
  /// Yumuşak mavi – göz yormaz
  static const Color neonBlue = Color(0xFF42A5F5);
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color textBright = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFB0B0B0);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: neonBlue,
        secondary: neonPurple,
        surface: backgroundDark,
        error: Colors.redAccent,
        onPrimary: textBright,
        onSecondary: textBright,
        onSurface: textBright,
        onError: textBright,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.outfit(
              color: textBright,
              fontWeight: FontWeight.bold,
            ),
            titleLarge: GoogleFonts.outfit(
              color: textBright,
              fontWeight: FontWeight.w600,
            ),
            bodyMedium: GoogleFonts.inter(color: textBright),
            bodySmall: GoogleFonts.inter(color: textMuted),
          ),
      useMaterial3: true,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F5F7),
      colorScheme: const ColorScheme.light(
        primary: neonBlue,
        secondary: neonPurple,
        surface: Color(0xFFF5F5F7),
        error: Colors.redAccent,
        onPrimary: Color(0xFF0F0F13),
        onSecondary: Color(0xFF0F0F13),
        onSurface: Color(0xFF0F0F13),
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.outfit(
              color: const Color(0xFF0F0F13),
              fontWeight: FontWeight.bold,
            ),
            titleLarge: GoogleFonts.outfit(
              color: const Color(0xFF0F0F13),
              fontWeight: FontWeight.w600,
            ),
            bodyMedium: GoogleFonts.inter(color: const Color(0xFF0F0F13)),
            bodySmall: GoogleFonts.inter(color: Color(0xFF6E6E73)),
          ),
      useMaterial3: true,
    );
  }
}
