import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: const Color(0xFF93000A),
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        inverseSurface: AppColors.inverseSurface,
        onInverseSurface: AppColors.inverseOnSurface,
        inversePrimary: AppColors.inversePrimary,
      ),
    );
    return base.copyWith(
      textTheme: _buildTextTheme(base.textTheme),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.quicksand(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.quicksand(fontSize: 40, fontWeight: FontWeight.w700, height: 1.2, color: AppColors.onSurface),
      headlineLarge: GoogleFonts.quicksand(fontSize: 32, fontWeight: FontWeight.w700, height: 1.25, color: AppColors.onSurface),
      headlineMedium: GoogleFonts.quicksand(fontSize: 24, fontWeight: FontWeight.w600, height: 1.33, color: AppColors.onSurface),
      headlineSmall: GoogleFonts.quicksand(fontSize: 20, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.onSurface),
      titleMedium: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.w600, height: 1.44, color: AppColors.onSurface),
      bodyLarge: GoogleFonts.nunitoSans(fontSize: 17, fontWeight: FontWeight.w400, height: 1.53, color: AppColors.onSurface),
      bodyMedium: GoogleFonts.nunitoSans(fontSize: 15, fontWeight: FontWeight.w400, height: 1.47, color: AppColors.onSurface),
      bodySmall: GoogleFonts.nunitoSans(fontSize: 13, fontWeight: FontWeight.w400, height: 1.38, color: AppColors.onSurface),
      labelLarge: GoogleFonts.nunitoSans(fontSize: 14, fontWeight: FontWeight.w700, height: 1.43, color: AppColors.onSurface),
      labelMedium: GoogleFonts.nunitoSans(fontSize: 12, fontWeight: FontWeight.w700, height: 1.33, color: AppColors.onSurface),
      labelSmall: GoogleFonts.nunitoSans(fontSize: 11, fontWeight: FontWeight.w600, height: 1.27, color: AppColors.onSurface),
    );
  }
}
