import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ═══════════════════════════════════════════════════════════
/// PALET WARNA TEMA
/// ═══════════════════════════════════════════════════════════
class BloomColorTheme {
  final String name;
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color accent;
  final Color bg;
  final Color bgCard;
  final Color bgSoft;
  final Color textDark;
  final Color textMedium;
  final Color textLight;
  final Color success;

  const BloomColorTheme({
    required this.name,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.accent,
    required this.bg,
    required this.bgCard,
    required this.bgSoft,
    required this.textDark,
    required this.textMedium,
    required this.textLight,
    required this.success,
  });

  // ═══ Gradient getters ═══
  LinearGradient get primaryGradient => LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get accentGradient => LinearGradient(
    colors: [accent, accent.withOpacity(0.6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get successGradient => const LinearGradient(
    colors: [Color(0xFF7DCEA0), Color(0xFFA8E6CF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ═══ Preset Tema ═══
  static const lavender = BloomColorTheme(
    name: 'Lavender',
    primary: Color(0xFFB8A9D9),
    primaryDark: Color(0xFF8B7AB8),
    primaryLight: Color(0xFFE6E0F5),
    accent: Color(0xFFFFB6C1),
    bg: Color(0xFFFAF8FF),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFF3EFFF),
    textDark: Color(0xFF4A4458),
    textMedium: Color(0xFF7A7189),
    textLight: Color(0xFFB0A8BD),
    success: Color(0xFF7DCEA0),
  );

  static const peach = BloomColorTheme(
    name: 'Peach',
    primary: Color(0xFFFFB38E),
    primaryDark: Color(0xFFE58A62),
    primaryLight: Color(0xFFFFE5D9),
    accent: Color(0xFF90C9B5),
    bg: Color(0xFFFFFAF8),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFFFF0EB),
    textDark: Color(0xFF5A4A42),
    textMedium: Color(0xFF8C7A72),
    textLight: Color(0xFFC4B5AD),
    success: Color(0xFF7DCEA0),
  );

  static const mint = BloomColorTheme(
    name: 'Mint',
    primary: Color(0xFF90C9B5),
    primaryDark: Color(0xFF62A38D),
    primaryLight: Color(0xFFD9F0E9),
    accent: Color(0xFFFFB6C1),
    bg: Color(0xFFF8FFFC),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFEBF7F2),
    textDark: Color(0xFF425A54),
    textMedium: Color(0xFF728C83),
    textLight: Color(0xFFADC4BC),
    success: Color(0xFF7DCEA0),
  );

  static const sunset = BloomColorTheme(
    name: 'Sunset',
    primary: Color(0xFFF7A8B8),
    primaryDark: Color(0xFFD97A8E),
    primaryLight: Color(0xFFFFE0E6),
    accent: Color(0xFFFFD18E),
    bg: Color(0xFFFFF9FA),
    bgCard: Color(0xFFFFFFFF),
    bgSoft: Color(0xFFFFEFF3),
    textDark: Color(0xFF5A4550),
    textMedium: Color(0xFF8C7680),
    textLight: Color(0xFFC4B0B8),
    success: Color(0xFF7DCEA0),
  );

  static const List<BloomColorTheme> allThemes = [
    lavender,
    peach,
    mint,
    sunset,
  ];

  static BloomColorTheme fromName(String? name) {
    return allThemes.firstWhere((t) => t.name == name, orElse: () => lavender);
  }
}

/// ═══════════════════════════════════════════════════════════
/// EKSTENSI BUILD CONTEXT UNTUK AKSES TEMA CEPAT
/// ═══════════════════════════════════════════════════════════
extension BloomThemeContext on BuildContext {
  BloomColorTheme get bloomTheme =>
      Theme.of(this).extension<BloomThemeExtension>()?.theme ??
      BloomColorTheme.lavender;

  BloomTextStyles get bloomText =>
      Theme.of(this).extension<BloomTextExtension>()?.text ??
      BloomTextStyles.fromTheme(BloomColorTheme.lavender);
}

/// ═══════════════════════════════════════════════════════════
/// THEME EXTENSION UNTUK MENYIMPAN CUSTOM THEME DI ThemeData
/// ═══════════════════════════════════════════════════════════
class BloomThemeExtension extends ThemeExtension<BloomThemeExtension> {
  final BloomColorTheme theme;
  const BloomThemeExtension({required this.theme});

  @override
  BloomThemeExtension copyWith({BloomColorTheme? theme}) {
    return BloomThemeExtension(theme: theme ?? this.theme);
  }

  @override
  BloomThemeExtension lerp(
    ThemeExtension<BloomThemeExtension>? other,
    double t,
  ) {
    if (other is! BloomThemeExtension) return this;
    return this;
  }
}

class BloomTextExtension extends ThemeExtension<BloomTextExtension> {
  final BloomTextStyles text;
  const BloomTextExtension({required this.text});

  @override
  BloomTextExtension copyWith({BloomTextStyles? text}) {
    return BloomTextExtension(text: text ?? this.text);
  }

  @override
  BloomTextExtension lerp(ThemeExtension<BloomTextExtension>? other, double t) {
    if (other is! BloomTextExtension) return this;
    return this;
  }
}

/// ═══════════════════════════════════════════════════════════
/// TEXT STYLES DINAMIS (Mengikuti warna tema)
/// ═══════════════════════════════════════════════════════════
class BloomTextStyles {
  final TextStyle heading1;
  final TextStyle heading2;
  final TextStyle heading3;
  final TextStyle body;
  final TextStyle bodyBold;
  final TextStyle caption;

  const BloomTextStyles({
    required this.heading1,
    required this.heading2,
    required this.heading3,
    required this.body,
    required this.bodyBold,
    required this.caption,
  });

  factory BloomTextStyles.fromTheme(BloomColorTheme theme) {
    return BloomTextStyles(
      heading1: GoogleFonts.quicksand(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: theme.textDark,
      ),
      heading2: GoogleFonts.quicksand(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: theme.textDark,
      ),
      heading3: GoogleFonts.quicksand(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: theme.textDark,
      ),
      body: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: theme.textMedium,
      ),
      bodyBold: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: theme.textDark,
      ),
      caption: GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: theme.textLight,
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════
/// BUILDER TEMA UTAMA
/// ═══════════════════════════════════════════════════════════
ThemeData buildBloomTheme(BloomColorTheme bloom) {
  final textStyles = BloomTextStyles.fromTheme(bloom);

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bloom.bg,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: bloom.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: bloom.primary,
          secondary: bloom.accent,
          surface: bloom.bgCard,
          onSurface: bloom.textDark,
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: bloom.bg,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textStyles.heading3,
      iconTheme: IconThemeData(color: bloom.textDark),
    ),
    // Daftarkan extension agar bisa diakses lewat context.bloomTheme
    extensions: <ThemeExtension<dynamic>>[
      BloomThemeExtension(theme: bloom),
      BloomTextExtension(text: textStyles),
    ],
  );
}

/// ═══════════════════════════════════════════════════════════
/// BACKWARD COMPATIBILITY (Optional)
/// ═══════════════════════════════════════════════════════════
/// Jika Anda masih ingin pakai `BloomColors.primary` (tidak dinamis),
/// tetap bisa — tapi disarankan migrasi ke `context.bloomTheme.primary`.
class BloomColors {
  static const primary = Color(0xFFB8A9D9);
  static const primaryDark = Color(0xFF8B7AB8);
  static const primaryLight = Color(0xFFE6E0F5);
  static const accent = Color(0xFFFFB6C1);
  static const bg = Color(0xFFFAF8FF);
  static const bgCard = Color(0xFFFFFFFF);
  static const bgSoft = Color(0xFFF3EFFF);
  static const textDark = Color(0xFF4A4458);
  static const textMedium = Color(0xFF7A7189);
  static const textLight = Color(0xFFB0A8BD);
  static const success = Color(0xFF7DCEA0);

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
  static TextStyle get heading1 => GoogleFonts.quicksand(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: BloomColors.textDark,
  );
  static TextStyle get heading2 => GoogleFonts.quicksand(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: BloomColors.textDark,
  );
  static TextStyle get heading3 => GoogleFonts.quicksand(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: BloomColors.textDark,
  );
  static TextStyle get body => GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: BloomColors.textMedium,
  );
  static TextStyle get bodyBold => GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: BloomColors.textDark,
  );
  static TextStyle get caption => GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: BloomColors.textLight,
  );
}
