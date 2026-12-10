import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_radius.dart';
import 'app_typography.dart';
import 'common_theme.dart';

abstract final class DesignSystemTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.brand,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.primaryButton,
      onSecondary: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      outline: AppColors.outline,
      error: AppColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppFonts.prompt,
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
      dividerColor: AppColors.outline,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryButton,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.selectedSurface,
        selectedIconTheme: IconThemeData(color: AppColors.brand),
        unselectedIconTheme: IconThemeData(color: AppColors.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(color: AppColors.selectedOnSurface),
        unselectedLabelTextStyle: TextStyle(color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
