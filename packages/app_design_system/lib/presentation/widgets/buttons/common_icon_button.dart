import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';

enum CommonIconButtonVariant { primary, secondary, tertiary }

enum CommonIconButtonSize { s, m }

class CommonIconButton extends StatelessWidget {
  const CommonIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = CommonIconButtonVariant.secondary,
    this.size = CommonIconButtonSize.m,
    this.tooltip,
    this.foregroundColor,
    this.borderWidth = 1.5,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final CommonIconButtonVariant variant;
  final CommonIconButtonSize size;
  final String? tooltip;
  final Color? foregroundColor;
  final double borderWidth;

  double get _box => switch (size) {
        CommonIconButtonSize.s => 26.w,
        CommonIconButtonSize.m => 36.w,
      };

  double get _iconSize => switch (size) {
        CommonIconButtonSize.s => 14.sp,
        CommonIconButtonSize.m => 18.sp,
      };

  Color get _fg =>
      foregroundColor ??
      switch (variant) {
        CommonIconButtonVariant.primary => AppColors.onPrimary,
        CommonIconButtonVariant.secondary ||
        CommonIconButtonVariant.tertiary =>
          AppColors.brand,
      };

  @override
  Widget build(BuildContext context) {
    final button = switch (variant) {
      CommonIconButtonVariant.primary => FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primaryButton,
            foregroundColor: _fg,
            disabledBackgroundColor: AppColors.highlightLight,
            elevation: 0,
            shadowColor: Colors.transparent,
            padding: EdgeInsets.zero,
            minimumSize: Size(_box, _box),
            maximumSize: Size(_box, _box),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
          ),
          child: Icon(icon, size: _iconSize, color: _fg),
        ),
      CommonIconButtonVariant.secondary => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: _fg,
            backgroundColor: AppColors.selectedSurface,
            side: BorderSide(color: AppColors.brand, width: borderWidth.w),
            padding: EdgeInsets.zero,
            minimumSize: Size(_box, _box),
            maximumSize: Size(_box, _box),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
          ),
          child: Icon(icon, size: _iconSize, color: _fg),
        ),
      CommonIconButtonVariant.tertiary => TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: _fg,
            padding: EdgeInsets.zero,
            minimumSize: Size(_box, _box),
            maximumSize: Size(_box, _box),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
          ),
          child: Icon(icon, size: _iconSize, color: _fg),
        ),
    };

    final sized = SizedBox(width: _box, height: _box, child: button);
    if (tooltip == null || tooltip!.isEmpty) {
      return sized;
    }
    return Tooltip(message: tooltip!, child: sized);
  }
}
