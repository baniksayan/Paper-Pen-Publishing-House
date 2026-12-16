import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';

/// Typography and Material 3 theme configuration for Paper Pen Publishing House.
abstract final class AppTheme {
  static const String displayFontFamily = 'PlayfairDisplay';
  static const String bodyFontFamily = 'PlusJakartaSans';

  /// Light warm editorial bookstore theme.
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: AppColors.deepBurgundy,
      onPrimary: AppColors.paperWhite,
      secondary: AppColors.warmBrown,
      onSecondary: AppColors.paperWhite,
      tertiary: AppColors.mutedSage,
      surface: AppColors.paperWhite,
      onSurface: AppColors.charcoal,
      surfaceContainerHighest: AppColors.softCream,
      outline: AppColors.borderSand,
    );

    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.6,
        color: AppColors.charcoal,
      ),
      displayMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 38,
        fontWeight: FontWeight.w700,
        height: 1.16,
        letterSpacing: -0.4,
        color: AppColors.charcoal,
      ),
      headlineLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.3,
        color: AppColors.charcoal,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.24,
        color: AppColors.charcoal,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AppColors.charcoal,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.charcoal,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.65,
        color: AppColors.charcoal,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: AppColors.charcoalMuted,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.charcoalMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: AppColors.charcoal,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.charcoalMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmIvory,
      fontFamily: bodyFontFamily,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSand,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.paperWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderSand),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepBurgundy,
          foregroundColor: AppColors.paperWhite,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFontFamily,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepBurgundy,
          side: const BorderSide(color: AppColors.deepBurgundy, width: 1.25),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFontFamily,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paperWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderSand),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderSand),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.deepBurgundy,
            width: 1.5,
          ),
        ),
        hintStyle: const TextStyle(
          fontFamily: bodyFontFamily,
          color: AppColors.charcoalMuted,
          fontSize: 14,
        ),
      ),
    );
  }
}
