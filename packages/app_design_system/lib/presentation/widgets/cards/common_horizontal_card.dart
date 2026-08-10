import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../buttons/common_button.dart';

enum CommonHorizontalCardVisual { image, avatar, icon, none }

enum CommonHorizontalCardControl { button, icon, none }

class CommonHorizontalCard extends StatelessWidget {
  const CommonHorizontalCard({
    super.key,
    this.visual = CommonHorizontalCardVisual.image,
    this.control = CommonHorizontalCardControl.button,
    this.leading,
    this.title,
    this.subtitle,
    this.buttonLabel,
    this.onButtonPressed,
    this.onTrailingPressed,
    this.trailingIcon,
    this.height,
    this.width,
    this.onTap,
  });

  final CommonHorizontalCardVisual visual;
  final CommonHorizontalCardControl control;
  final Widget? leading;
  final String? title;
  final String? subtitle;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final VoidCallback? onTrailingPressed;
  final IconData? trailingIcon;
  final double? height;
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: width ?? 300.w,
      height: height ?? 72.h,
      padding: EdgeInsets.all(AppSpacing.sm.w),
      decoration: BoxDecoration(
        color: AppColors.neutralLightLight,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Row(
        children: [
          if (visual != CommonHorizontalCardVisual.none) ...[
            _LeadingVisual(
              visual: visual,
              child: leading,
            ),
            SizedBox(width: AppSpacing.sm.w),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: AppTypography.headingH4.copyWith(
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (subtitle != null) ...[
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    subtitle!,
                    style: AppTypography.bodyS,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (control != CommonHorizontalCardControl.none) ...[
            SizedBox(width: AppSpacing.sm.w),
            _TrailingControl(
              control: control,
              buttonLabel: buttonLabel,
              onButtonPressed: onButtonPressed,
              onTrailingPressed: onTrailingPressed,
              trailingIcon: trailingIcon,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return card;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: card,
    );
  }
}

class _LeadingVisual extends StatelessWidget {
  const _LeadingVisual({
    required this.visual,
    this.child,
  });

  final CommonHorizontalCardVisual visual;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (child != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: SizedBox(
          width: 56.w,
          height: 56.w,
          child: child,
        ),
      );
    }

    return Container(
      width: 56.w,
      height: 56.w,
      decoration: BoxDecoration(
        color: AppColors.highlightLightest,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      alignment: Alignment.center,
      child: switch (visual) {
        CommonHorizontalCardVisual.image => Icon(
            Icons.image_outlined,
            size: 24.sp,
            color: AppColors.highlightLight,
          ),
        CommonHorizontalCardVisual.avatar => Icon(
            Icons.person_outline,
            size: 24.sp,
            color: AppColors.highlightLight,
          ),
        CommonHorizontalCardVisual.icon => Icon(
            Icons.widgets_outlined,
            size: 24.sp,
            color: AppColors.primary,
          ),
        CommonHorizontalCardVisual.none => const SizedBox.shrink(),
      },
    );
  }
}

class _TrailingControl extends StatelessWidget {
  const _TrailingControl({
    required this.control,
    this.buttonLabel,
    this.onButtonPressed,
    this.onTrailingPressed,
    this.trailingIcon,
  });

  final CommonHorizontalCardControl control;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final VoidCallback? onTrailingPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return switch (control) {
      CommonHorizontalCardControl.button => SizedBox(
          width: 88.w,
          height: 40.h,
          child: CommonButton(
            label: buttonLabel ?? 'Button',
            variant: CommonButtonVariant.secondary,
            expand: true,
            onPressed: onButtonPressed,
          ),
        ),
      CommonHorizontalCardControl.icon => IconButton(
          onPressed: onTrailingPressed,
          icon: Icon(
            trailingIcon ?? Icons.chevron_right,
            size: 20.sp,
            color: AppColors.primary,
          ),
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(
            minWidth: 24.w,
            minHeight: 24.w,
          ),
        ),
      CommonHorizontalCardControl.none => const SizedBox.shrink(),
    };
  }
}
