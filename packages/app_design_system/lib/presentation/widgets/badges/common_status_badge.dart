import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Compact colored label chip (e.g. stock “หมด”, cart quantity).
class CommonStatusBadge extends StatelessWidget {
  const CommonStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.compact = false,
  });

  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: compact ? 28.w : 20.w),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm.w : AppSpacing.xs.w,
        vertical: 2.h,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
      child: Text(
        label,
        style: AppTypography.captionM.copyWith(
          color: AppColors.onPrimary,
          fontSize: 10.sp,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Compact colored icon chip; optional [onTap] for actions (e.g. remove).
class CommonStatusIconBadge extends StatelessWidget {
  const CommonStatusIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.sm.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        child: SizedBox(
          width: 22.w,
          height: 22.w,
          child: Icon(icon, size: 14.sp, color: AppColors.onPrimary),
        ),
      ),
    );
  }
}
