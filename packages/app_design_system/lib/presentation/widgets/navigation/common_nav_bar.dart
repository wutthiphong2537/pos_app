import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum CommonNavBarLeading { back, none, custom }

enum CommonNavBarTrailing { text, none, custom }

class CommonNavBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonNavBar({
    super.key,
    required this.title,
    this.leading = CommonNavBarLeading.back,
    this.leadingWidget,
    this.onLeadingPressed,
    this.trailing = CommonNavBarTrailing.none,
    this.trailingLabel,
    this.trailingWidget,
    this.onTrailingPressed,
    this.backgroundColor = AppColors.surface,
  });

  final String title;
  final CommonNavBarLeading leading;
  final Widget? leadingWidget;
  final VoidCallback? onLeadingPressed;
  final CommonNavBarTrailing trailing;
  final String? trailingLabel;
  final Widget? trailingWidget;
  final VoidCallback? onTrailingPressed;
  final Color backgroundColor;

  @override
  Size get preferredSize => Size.fromHeight(56.h);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                title,
                style: AppTypography.headingH4.copyWith(
                  color: AppColors.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              Positioned(
                left: AppSpacing.lg.w,
                child: _buildLeading(context),
              ),
              Positioned(
                right: AppSpacing.lg.w,
                child: _buildTrailing(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeading(BuildContext context) {
    return switch (leading) {
      CommonNavBarLeading.none => const SizedBox.shrink(),
      CommonNavBarLeading.custom => leadingWidget ?? const SizedBox.shrink(),
      CommonNavBarLeading.back => IconButton(
          onPressed: onLeadingPressed ?? () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20.sp,
            color: AppColors.primary,
          ),
          padding: EdgeInsets.zero,
          constraints: BoxConstraints(
            minWidth: 20.w,
            minHeight: 20.w,
          ),
        ),
    };
  }

  Widget _buildTrailing(BuildContext context) {
    return switch (trailing) {
      CommonNavBarTrailing.none => const SizedBox.shrink(),
      CommonNavBarTrailing.custom => trailingWidget ?? const SizedBox.shrink(),
      CommonNavBarTrailing.text => GestureDetector(
          onTap: onTrailingPressed,
          child: Text(
            trailingLabel ?? '',
            style: AppTypography.actionM.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
    };
  }
}
