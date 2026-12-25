// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Visual tokens and semantic hazard colors for Alerty.
class AlertyTheme {
  static const bg = Color(0xFF0A0F1A);
  static const surface = Color(0xFF111827);
  static const surfaceElevated = Color(0xFF1A2334);
  static const border = Color(0xFF273449);
  static const accent = Color(0xFF38BDF8);
  static const textPrimary = Color(0xFFF1F5F9);
  static const textMuted = Color(0xFF94A3B8);

  static const riskLow = Color(0xFF10B981);
  static const riskModerate = Color(0xFFF59E0B);
  static const riskHigh = Color(0xFFF97316);
  static const riskSevere = Color(0xFFEF4444);

  static Color colorForLevel(String level) {
    return switch (level.toLowerCase()) {
      'severe' => riskSevere,
      'high' => riskHigh,
      'moderate' => riskModerate,
      _ => riskLow,
    };
  }

  static Color colorForMagnitude(double mag) {
    if (mag >= 6.0) return riskSevere;
    if (mag >= 4.5) return riskHigh;
    if (mag >= 3.0) return riskModerate;
    return riskLow;
  }

  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final bodyTextTheme = GoogleFonts.ibmPlexSansTextTheme(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: riskModerate,
        surface: surface,
        error: riskSevere,
        onPrimary: Color(0xFF04131E),
        onSurface: textPrimary,
      ),
      textTheme: bodyTextTheme.copyWith(
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.4,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
      ),
    );
  }
}
