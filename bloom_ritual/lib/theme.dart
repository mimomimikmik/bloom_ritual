import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BloomColors {
  static const primary = Color(0xFFB8A9D9); // lavender
  static const primaryDark = Color(0xFF8B7AB8);
  static const primaryLight = Color(0xFFE6E0F5);
  static const accent = Color(0xFFFFB6C1); // pink pastel
  static const bg = Color(0xFFFAF8FF);
  static const bgCard = Color(0xFFFFFFFF);
  static const bgSoft = Color(0xFFF3EFFF);
  static const textDark = Color(0xFF4A4458);
  static const textMedium = Color(0xFF7A7189);
  static const textLight = Color(0xFFB0A8BD);
  static const success = Color(0xFF7DCEA0);

  // ⬇️ TAMBAHKAN DUA BARIS INI ⬇️
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFB8A9D9), Color(0xFFD4C5F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFFFB6C1), Color(0xFFFFD4DC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class BloomText {
  static TextStyle heading1 = GoogleFonts.quicksand(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: BloomColors.textDark,
  );
  static TextStyle heading2 = GoogleFonts.quicksand(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: BloomColors.textDark,
  );
  static TextStyle heading3 = GoogleFonts.quicksand(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: BloomColors.textDark,
  );
  static TextStyle body = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: BloomColors.textMedium,
  );
  static TextStyle bodyBold = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: BloomColors.textDark,
  );
  static TextStyle caption = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: BloomColors.textLight,
  );
}

ThemeData buildBloomTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: BloomColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BloomColors.primary,
      brightness: Brightness.light,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: BloomColors.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: BloomText.heading3,
      iconTheme: const IconThemeData(color: BloomColors.textDark),
    ),
  );
}
