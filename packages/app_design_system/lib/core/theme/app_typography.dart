import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'app_fonts.dart';

abstract final class AppTypography {
  static TextStyle get _base => TextStyle(
        fontFamily: AppFonts.prompt,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: AppColors.onSurface,
      );

  static TextStyle get headingH4 =>
      _base.copyWith(fontWeight: FontWeight.w700, height: 1);

  static TextStyle get headingH3 => TextStyle(
        fontFamily: AppFonts.prompt,
        fontSize: 16.sp,
        fontWeight: FontWeight.w800,
        height: 1,
        letterSpacing: 0.08.sp,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyM => _base;

  static TextStyle get bodyS => TextStyle(
        fontFamily: AppFonts.prompt,
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0.12.sp,
        color: AppColors.neutralDarkLight,
      );

  static TextStyle get actionM => TextStyle(
        fontFamily: AppFonts.prompt,
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        height: 1,
        color: AppColors.primary,
      );

  static TextStyle get captionM => TextStyle(
        fontFamily: AppFonts.prompt,
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
        height: 1,
        letterSpacing: 10.sp * 0.05,
        color: AppColors.onSurfaceVariant,
      );

  static TextStyle get displayTitle => TextStyle(
        fontFamily: AppFonts.prompt,
        fontSize: 24.sp,
        fontWeight: FontWeight.w900,
        color: AppColors.onSurface,
      );
}
