import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_radius.dart';
import 'app_typography.dart';
import 'common_theme.dart';

abstract final class DesignSystemTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      outline: AppColors.outline,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppFonts.inter,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      extensions: const [CommonTheme.light],
      textTheme: TextTheme(
        headlineSmall: AppTypography.displayTitle,
        titleMedium: AppTypography.headingH4,
        bodyLarge: AppTypography.bodyM,
        bodyMedium: AppTypography.bodyM,
        labelLarge: AppTypography.actionM,
        labelSmall: AppTypography.captionM,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}
