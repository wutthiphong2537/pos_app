import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../buttons/common_button.dart';
import '../tags/common_tag.dart';

class CommonVerticalCard extends StatelessWidget {
  const CommonVerticalCard({
    super.key,
    this.image,
    this.tag,
    this.title,
    this.subtitle,
    this.description,
    this.buttonLabel,
    this.onButtonPressed,
    this.showButton = true,
    this.width,
  });

  final Widget? image;
  final String? tag;
  final String? title;
  final String? subtitle;
  final String? description;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final bool showButton;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 200.w,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.neutralLightLight,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 120.h,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                image ??
                    ColoredBox(
                      color: AppColors.highlightLightest,
                      child: Icon(
                        Icons.image_outlined,
                        size: 32.sp,
                        color: AppColors.highlightLight,
                      ),
                    ),
                if (tag != null)
                  Positioned(
                    top: 10.h,
                    right: 10.w,
                    child: CommonTag(
                      label: tag!,
                      style: CommonTagStyle.focus,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.md.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null || subtitle != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          style: AppTypography.headingH4.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      if (subtitle != null) ...[
                        SizedBox(height: AppSpacing.xs.h),
                        Text(
                          subtitle!,
                          style: AppTypography.bodyS,
                        ),
                      ],
                    ],
                  ),
                if (description != null) ...[
                  SizedBox(height: AppSpacing.md.h),
                  Text(
                    description!,
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.neutralDarkMedium,
                    ),
                  ),
                ],
                if (showButton) ...[
                  SizedBox(height: AppSpacing.md.h),
                  CommonButton(
                    label: buttonLabel ?? 'Button',
                    variant: CommonButtonVariant.secondary,
                    onPressed: onButtonPressed,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
