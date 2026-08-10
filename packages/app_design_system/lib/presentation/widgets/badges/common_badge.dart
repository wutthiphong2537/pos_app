import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';

enum CommonBadgeType { number, icon, empty }

class CommonBadge extends StatelessWidget {
  const CommonBadge({
    super.key,
    this.type = CommonBadgeType.number,
    this.count,
    this.icon,
  });

  const CommonBadge.number({super.key, required this.count})
      : type = CommonBadgeType.number,
        icon = null;

  const CommonBadge.icon({super.key, required this.icon})
      : type = CommonBadgeType.icon,
        count = null;

  const CommonBadge.empty({super.key})
      : type = CommonBadgeType.empty,
        count = null,
        icon = null;

  final CommonBadgeType type;
  final int? count;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      CommonBadgeType.number => _NumberBadge(count: count ?? 0),
      CommonBadgeType.icon => _IconBadge(icon: icon),
      CommonBadgeType.empty => const _EmptyBadge(),
    };
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';

    return Container(
      width: 24.w,
      height: 24.w,
      padding: EdgeInsets.all(6.w),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTypography.captionM.copyWith(
          color: AppColors.onPrimary,
          letterSpacing: 0.5.sp,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({this.icon});

  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16.w,
      height: 16.w,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.badge.r),
      ),
      alignment: Alignment.center,
      child: icon ??
          Icon(
            Icons.circle,
            size: 8.sp,
            color: AppColors.onPrimary,
          ),
    );
  }
}

class _EmptyBadge extends StatelessWidget {
  const _EmptyBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16.w,
      height: 16.w,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}
