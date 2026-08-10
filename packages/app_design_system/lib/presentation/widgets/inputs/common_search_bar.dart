import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/common_theme.dart';

class CommonSearchBar extends StatelessWidget {
  const CommonSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final commonTheme = context.commonTheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      enabled: enabled,
      autofocus: autofocus,
      style: AppTypography.bodyM,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTypography.bodyM.copyWith(
          color: commonTheme.onSurfaceVariant,
        ),
        prefixIcon: Icon(
          Icons.search,
          size: 16.sp,
          color: AppColors.neutralDarkDark,
        ),
        prefixIconConstraints: BoxConstraints(
          minWidth: 16.w,
          minHeight: 16.w,
        ),
        filled: true,
        fillColor: AppColors.neutralLightLight,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md.w,
          vertical: 12.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill.r),
          borderSide: BorderSide(color: commonTheme.primary, width: 1.5.w),
        ),
      ),
    );
  }
}
