import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/coupons/coupon_print.dart';
import '../../domain/repositories/coupon_repository.dart';

class CouponCampaignTile extends StatelessWidget {
  const CouponCampaignTile({
    super.key,
    required this.summary,
    required this.selected,
    this.onTap,
  });

  final CouponCampaignSummary summary;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rule = summary.rule;
    final isShared = rule.codeMode == 'shared';
    final radius = BorderRadius.circular(AppRadius.md.r);

    return Material(
      color: selected ? AppColors.selectedSurface : AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.sm.w + 4.w),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.outline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              CouponIconAvatar(size: 36.w),
              SizedBox(width: AppSpacing.sm.w + 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.actionM.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      describeCouponDeal(rule),
                      style: AppTypography.bodyS.copyWith(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isShared
                          ? 'รหัสร่วม · ใช้แล้ว ${summary.usedCount} ครั้ง'
                          : 'รหัสไม่ซ้ำ · เหลือ ${summary.unusedCount}/${summary.totalCount}',
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CouponIconAvatar extends StatelessWidget {
  const CouponIconAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.highlightLightest,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        border: Border.all(color: AppColors.highlightLight),
      ),
      child: Icon(
        Icons.confirmation_number_outlined,
        size: size * 0.55,
        color: AppColors.brand,
      ),
    );
  }
}
