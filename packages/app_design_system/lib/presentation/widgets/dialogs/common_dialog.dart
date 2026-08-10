import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../buttons/common_button.dart';

class CommonDialog extends StatelessWidget {
  const CommonDialog({
    super.key,
    required this.title,
    this.message,
    this.actions = const [],
  });

  final String title;
  final String? message;
  final List<Widget> actions;

  static Future<bool?> showConfirm({
    required BuildContext context,
    required String title,
    String? message,
    required String cancelLabel,
    required String confirmLabel,
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => CommonDialog(
        title: title,
        message: message,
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
    VoidCallback? onOk,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => CommonDialog(
        title: title,
        message: message,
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
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.xl.w),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(AppSpacing.sm.w),
              child: Column(
                children: [
                  Text(
                    title,
                    style: AppTypography.headingH3,
                    textAlign: TextAlign.center,
                  ),
                  if (message != null) ...[
                    SizedBox(height: AppSpacing.sm.h),
                    Text(
                      message!,
                      style: AppTypography.bodyS,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 20.h),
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
    );
  }
}
