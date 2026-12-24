import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/repositories/coupon_repository.dart';

class CouponCodeCard extends StatelessWidget {
  const CouponCodeCard({super.key, required this.coupon, this.onPrint});

  final PrintableCoupon coupon;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    final isShared = coupon.campaign.codeMode == 'shared';

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md.w,
        AppSpacing.sm.h + 2.h,
        AppSpacing.sm.w,
        AppSpacing.sm.h + 2.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: AppColors.highlightLight, width: 1.5),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  coupon.code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headingH4.copyWith(
                    color: AppColors.brand,
                    fontFamily: 'monospace',
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                CommonStatusBadge(
                  label: isShared ? 'พิมพ์ซ้ำได้' : 'ยังไม่ใช้',
                  color: AppColors.successDark,
                  compact: true,
                ),
              ],
            ),
          ),
          CommonIconButton(
            icon: Icons.print_outlined,
            tooltip: 'พิมพ์ ${coupon.code}',
            onPressed: onPrint,
          ),
        ],
      ),
    );
  }
}
