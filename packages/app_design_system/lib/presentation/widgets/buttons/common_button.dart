import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum CommonButtonVariant { primary, secondary, tertiary }

class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = CommonButtonVariant.primary,
    this.leading,
    this.trailing,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final CommonButtonVariant variant;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final height = 48.h;
    final enabled = onPressed != null && !isLoading;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: AppSpacing.lg.w,
            height: AppSpacing.lg.w,
            child: CircularProgressIndicator(
              strokeWidth: 2.w,
              color: _foregroundColor,
            ),
          )
        else ...[
          if (leading != null) ...[
            leading!,
            SizedBox(width: AppSpacing.sm.w),
          ],
          Text(label, style: _textStyle),
          if (trailing != null) ...[
            SizedBox(width: AppSpacing.sm.w),
            trailing!,
          ],
        ],
      ],
    );

    return SizedBox(
      width: expand ? double.infinity : null,
      height: height,
      child: switch (variant) {
        CommonButtonVariant.primary => FilledButton(
            onPressed: enabled ? onPressed : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryButton,
              foregroundColor: AppColors.onPrimary,
              disabledBackgroundColor: AppColors.highlightLight,
              elevation: 0,
              shadowColor: Colors.transparent,
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md.w,
                vertical: 12.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg.r),
              ),
            ),
            child: child,
          ),
        CommonButtonVariant.secondary => OutlinedButton(
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.brand,
              backgroundColor: AppColors.selectedSurface,
              side: BorderSide(color: AppColors.brand, width: 1.5.w),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md.w,
                vertical: 12.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg.r),
              ),
            ),
            child: child,
          ),
        CommonButtonVariant.tertiary => TextButton(
            onPressed: enabled ? onPressed : null,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.brand,
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md.w,
                vertical: 12.h,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md.r),
              ),
            ),
            child: child,
          ),
      },
    );
  }

  Color get _foregroundColor => switch (variant) {
        CommonButtonVariant.primary => AppColors.onPrimary,
        CommonButtonVariant.secondary || CommonButtonVariant.tertiary =>
          AppColors.brand,
      };

  TextStyle get _textStyle => AppTypography.actionM.copyWith(
        color: _foregroundColor,
        fontSize: 12.sp,
      );
}
