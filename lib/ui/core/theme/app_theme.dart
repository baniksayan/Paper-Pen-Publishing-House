import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';

/// Typography and Material 3 theme configuration for Paper Pen Publishing House.
abstract final class AppTheme {
  static const String displayFontFamily = 'PlayfairDisplay';
  static const String bodyFontFamily = 'PlusJakartaSans';

  /// Light warm editorial bookstore theme.
  static ThemeData get lightTheme => _buildTheme(highContrast: false);

  /// High-contrast light theme for users requesting increased contrast.
  static ThemeData get highContrastLightTheme => _buildTheme(highContrast: true);

  static ThemeData _buildTheme({required bool highContrast}) {
    final borderColor =
        highContrast ? AppColors.charcoal : AppColors.borderInteractive;
    final hairlineColor =
        highContrast ? AppColors.charcoalMuted : AppColors.borderSand;

    final colorScheme = ColorScheme.light(
      primary: AppColors.deepBurgundy,
      onPrimary: AppColors.paperWhite,
      secondary: AppColors.warmBrown,
      onSecondary: AppColors.paperWhite,
      secondaryContainer: AppColors.mutedSageSoft,
      onSecondaryContainer: AppColors.charcoal,
      tertiary: AppColors.mutedSage,
      onTertiary: AppColors.paperWhite,
      surface: AppColors.paperWhite,
      onSurface: AppColors.charcoal,
      onSurfaceVariant: AppColors.charcoalMuted,
      surfaceContainerHighest: AppColors.softCream,
      outline: borderColor,
      outlineVariant: hairlineColor,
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
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmIvory,
      fontFamily: bodyFontFamily,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: hairlineColor,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: AppColors.paperWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: hairlineColor),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.softCream,
        selectedColor: AppColors.deepBurgundy,
        secondarySelectedColor: AppColors.mutedSageSoft,
        checkmarkColor: AppColors.charcoal,
        side: BorderSide(color: hairlineColor),
        labelStyle: const TextStyle(
          fontFamily: bodyFontFamily,
          color: AppColors.charcoal,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: bodyFontFamily,
          color: AppColors.charcoal,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepBurgundy,
          foregroundColor: AppColors.paperWhite,
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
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
          side: BorderSide(
            color: highContrast ? AppColors.deepBurgundy : borderColor,
            width: 1.25,
          ),
          minimumSize: const Size(48, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepBurgundy,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle: const TextStyle(
            fontFamily: bodyFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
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
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: AppColors.deepBurgundy,
            width: 1.75,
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
