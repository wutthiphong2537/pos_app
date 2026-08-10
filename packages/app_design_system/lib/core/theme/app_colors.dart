import 'package:flutter/material.dart';

/// Figma Mobile Apps Prototyping Kit — color tokens (§3.1 REQUIREMENTS).
abstract final class AppColors {
  // Highlight — Primary brand
  static const Color highlightDarkest = Color(0xFF006FFD);
  static const Color highlightDark = Color(0xFF2897FF);
  static const Color highlightMedium = Color(0xFF6FBAFF);
  static const Color highlightLight = Color(0xFFB4DBFF);
  static const Color highlightLightest = Color(0xFFEAF2FF);

  // Neutral — Light
  static const Color neutralLightDarkest = Color(0xFFC5C6CC);
  static const Color neutralLightDark = Color(0xFFD4D6DD);
  static const Color neutralLightMedium = Color(0xFFE8E9F1);
  static const Color neutralLightLight = Color(0xFFF8F9FE);
  static const Color neutralLightLightest = Color(0xFFFFFFFF);

  // Neutral — Dark
  static const Color neutralDarkDarkest = Color(0xFF1F2024);
  static const Color neutralDarkDark = Color(0xFF2F3036);
  static const Color neutralDarkMedium = Color(0xFF494A50);
  static const Color neutralDarkLight = Color(0xFF71727A);
  static const Color neutralDarkLightest = Color(0xFF8F9098);

  // Success
  static const Color successDark = Color(0xFF298267);
  static const Color successMedium = Color(0xFF3AC0A0);
  static const Color successLight = Color(0xFFE7F4E8);

  // Warning
  static const Color warningDark = Color(0xFFE86339);
  static const Color warningMedium = Color(0xFFFFB37C);
  static const Color warningLight = Color(0xFFFFF4E4);

  // Error
  static const Color errorDark = Color(0xFFED3241);
  static const Color errorMedium = Color(0xFFFF616D);
  static const Color errorLight = Color(0xFFFFE2E5);

  // Semantic aliases
  static const Color primary = highlightDarkest;
  static const Color onPrimary = neutralLightLightest;
  static const Color background = neutralLightLight;
  static const Color surface = neutralLightLightest;
  static const Color onSurface = neutralDarkDarkest;
  static const Color onSurfaceVariant = neutralDarkLight;
  static const Color outline = neutralLightDarkest;
  static const Color error = errorDark;
}
