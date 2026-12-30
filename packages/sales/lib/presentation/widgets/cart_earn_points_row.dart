import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

/// Preview of the points the member earns when this bill is paid.
class CartEarnPointsRow extends StatelessWidget {
  const CartEarnPointsRow({required this.points, super.key});

  final int points;

  @override
  Widget build(BuildContext context) {
    final palette = Pastel.of('orange');
    final earns = points > 0;
    final color = earns ? palette.accentDark : palette.muted;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Icon(
            Icons.stars_rounded,
            size: 16.sp,
            color: earns ? palette.accent : palette.muted,
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              'แต้มที่จะได้จากบิลนี้',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyS.copyWith(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          Text(
            earns ? '+$points แต้ม' : '0 แต้ม',
            style: AppTypography.actionM.copyWith(height: 1.4, color: color),
          ),
        ],
      ),
    );
  }
}
