import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum CommonTagStyle { defaultStyle, focus }

class CommonTag extends StatelessWidget {
  const CommonTag({
    super.key,
    required this.label,
    this.style = CommonTagStyle.defaultStyle,
    this.leading,
    this.trailing,
  });

  final String label;
  final CommonTagStyle style;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isFocus = style == CommonTagStyle.focus;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w,
        vertical: 6.h,
      ),
      decoration: BoxDecoration(
        color: isFocus ? AppColors.primary : AppColors.highlightLightest,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: AppSpacing.xs.w),
          ],
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs.w),
            child: Text(
              label.toUpperCase(),
              style: AppTypography.captionM.copyWith(
                color: isFocus ? AppColors.onPrimary : AppColors.primary,
                letterSpacing: 0.5.sp,
              ),
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: AppSpacing.xs.w),
            trailing!,
          ],
        ],
      ),
    );
  }
}
