import 'package:flutter/material.dart';

import 'app_colors.dart';

class CommonTheme extends ThemeExtension<CommonTheme> {
  const CommonTheme({
    required this.primary,
    required this.onSurfaceVariant,
    required this.outline,
  });

  final Color primary;
  final Color onSurfaceVariant;
  final Color outline;

  static const light = CommonTheme(
    primary: AppColors.primary,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
  );

  @override
  CommonTheme copyWith({
    Color? primary,
    Color? onSurfaceVariant,
    Color? outline,
  }) {
    return CommonTheme(
      primary: primary ?? this.primary,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
    );
  }

  @override
  CommonTheme lerp(ThemeExtension<CommonTheme>? other, double t) {
    if (other is! CommonTheme) {
      return this;
    }

    return CommonTheme(
      primary: Color.lerp(primary, other.primary, t)!,
      onSurfaceVariant: Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
    );
  }
}

extension CommonThemeX on BuildContext {
  CommonTheme get commonTheme =>
      Theme.of(this).extension<CommonTheme>() ?? CommonTheme.light;
}
