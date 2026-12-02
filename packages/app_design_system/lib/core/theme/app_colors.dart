import 'package:flutter/material.dart';

/// DreamsPOS-inspired palette (Figma community dashboard style).
/// Layout of existing screens stays the same — tokens drive look only.
abstract final class AppColors {
  // Brand / highlight scale
  /// Brand primary orange — accents, selected chrome, secondary CTAs.
  static const Color highlightDarkest = Color(0xFFFE9F43);

  /// Primary pay / confirm (teal Grand Total in DreamsPOS).
  static const Color highlightDark = Color(0xFF0E9384);
  static const Color highlightMedium = Color(0xFFFFB874);
  static const Color highlightLight = Color(0xFFFFD7B0);

  /// Selected wash (Primary 100).
  static const Color highlightLightest = Color(0xFFFFF6EE);

  // Neutral — Light
  static const Color neutralLightDarkest = Color(0xFFA6AAAF);
  static const Color neutralLightDark = Color(0xFFD0D4D9);
  static const Color neutralLightMedium = Color(0xFFE6EAED);

  /// Page background (Brand/Light).
  static const Color neutralLightLight = Color(0xFFF9FAFB);

  /// Cards / inputs (Brand/White).
  static const Color neutralLightLightest = Color(0xFFFFFFFF);

  // Neutral — Dark
  /// Headings / primary text (Grey 900).
  static const Color neutralDarkDarkest = Color(0xFF212B36);
  static const Color neutralDarkDark = Color(0xFF092C4C);
  static const Color neutralDarkMedium = Color(0xFF646B72);

  /// Body secondary (#5B6670).
  static const Color neutralDarkLight = Color(0xFF5B6670);
  static const Color neutralDarkLightest = Color(0xFFA6AAAF);

  // Status (system colors from Figma)
  static const Color successDark = Color(0xFF3EB780);
  static const Color successMedium = Color(0xFF5CC994);
  static const Color successLight = Color(0xFFE9F5F4);

  static const Color warningDark = Color(0xFFE04F16);
  static const Color warningMedium = Color(0xFFFE9F43);
  static const Color warningLight = Color(0xFFFFF6EE);

  static const Color errorDark = Color(0xFFFF0000);
  static const Color errorMedium = Color(0xFFFF616D);
  static const Color errorLight = Color(0xFFFFE2E5);

  // Extra system accents (optional UI chips)
  static const Color systemTeal = Color(0xFF0E9384);
  static const Color systemPurple = Color(0xFF6938EF);
  static const Color systemPink = Color(0xFFDD2590);
  static const Color systemInfo = Color(0xFF155EEF);
  static const Color systemCyan = Color(0xFF06AED4);

  // Semantic aliases
  static const Color brand = highlightDarkest;
  static const Color primaryButton = highlightDarkest;
  static const Color primary = brand;
  static const Color onPrimary = neutralLightLightest;
  static const Color background = neutralLightLight;
  static const Color surface = neutralLightLightest;
  static const Color onSurface = neutralDarkDarkest;
  static const Color onSurfaceVariant = neutralDarkLight;
  static const Color outline = neutralLightMedium;
  static const Color selectedSurface = highlightLightest;
  static const Color selectedOnSurface = brand;
  static const Color error = errorDark;
}
