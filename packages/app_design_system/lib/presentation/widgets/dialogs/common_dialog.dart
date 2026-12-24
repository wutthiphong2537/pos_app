import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../buttons/common_button.dart';

class CommonDialog extends StatelessWidget {
  const CommonDialog({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.actions = const [],
  });

  final String title;
  final String? message;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final List<Widget> actions;

  static Future<bool?> showConfirm({
    required BuildContext context,
    required String title,
    String? message,
    required String cancelLabel,
    required String confirmLabel,
    IconData? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: const Color(0x99092C4C),
      builder: (context) => CommonDialog(
        title: title,
        message: message,
        icon: icon ?? Icons.help_outline_rounded,
        iconColor: iconColor,
        iconBackgroundColor: iconBackgroundColor,
        actions: [
          CommonButton(
            label: cancelLabel,
            variant: CommonButtonVariant.secondary,
            expand: true,
            onPressed: () {
              onCancel?.call();
              Navigator.of(context).pop(false);
            },
          ),
          CommonButton(
            label: confirmLabel,
            expand: true,
            onPressed: () {
              onConfirm?.call();
              Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    );
  }

  static Future<void> showWarning({
    required BuildContext context,
    required String title,
    String? message,
    required String okLabel,
    IconData? icon,
    VoidCallback? onOk,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: const Color(0x99092C4C),
      builder: (context) => CommonDialog(
        title: title,
        message: message,
        icon: icon ?? Icons.info_outline_rounded,
        actions: [
          CommonButton(
            label: okLabel,
            expand: true,
            onPressed: () {
              onOk?.call();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedIconColor = iconColor ?? AppColors.primary;
    final resolvedIconBackground =
        iconBackgroundColor ?? AppColors.selectedSurface;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl.w,
        vertical: AppSpacing.lg.h,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 400.w),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl.r),
            boxShadow: AppShadows.cardHover,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg.w,
              AppSpacing.lg.h,
              AppSpacing.lg.w,
              AppSpacing.lg.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Container(
                    width: 64.w,
                    height: 64.w,
                    decoration: BoxDecoration(
                      color: resolvedIconBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 30.sp, color: resolvedIconColor),
                  ),
                  SizedBox(height: AppSpacing.md.h),
                ],
                Text(
                  title,
                  style: AppTypography.headingH3.copyWith(fontSize: 20.sp),
                  textAlign: TextAlign.center,
                ),
                if (message != null) ...[
                  SizedBox(height: AppSpacing.sm.h),
                  Text(
                    message!,
                    style: AppTypography.bodyM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                SizedBox(height: AppSpacing.lg.h),
                Row(
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) SizedBox(width: AppSpacing.sm.w),
                      Expanded(child: actions[i]),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
