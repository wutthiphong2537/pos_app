import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/coupons/coupon_print.dart';
import '../../domain/repositories/coupon_repository.dart';
import 'coupon_campaign_tile.dart';

class CouponCampaignOverview extends StatelessWidget {
  const CouponCampaignOverview({super.key, required this.summary});

  final CouponCampaignSummary summary;

  @override
  Widget build(BuildContext context) {
    final rule = summary.rule;
    final isShared = rule.codeMode == 'shared';
    final endsAt = rule.endsAt;
    final usedRatio = summary.totalCount == 0
        ? 0.0
        : (summary.totalCount - summary.unusedCount) / summary.totalCount;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md.w + 4.w),
      decoration: BoxDecoration(
        color: AppColors.highlightLightest,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: AppColors.highlightLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CouponIconAvatar(size: 44.w),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.name,
                      style: AppTypography.headingH3.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs.h),
                    Wrap(
                      spacing: AppSpacing.xs.w,
                      runSpacing: AppSpacing.xs.h,
                      children: [
                        _InfoChip(label: describeCouponDeal(rule), focus: true),
                        _InfoChip(
                          label: isShared
                              ? 'รหัสร่วม ใช้ซ้ำได้'
                              : 'รหัสไม่ซ้ำ ใช้ครั้งเดียว',
                        ),
                        _InfoChip(label: describeCouponScope(rule)),
                        if (endsAt != null)
                          _InfoChip(
                            label:
                                'หมดอายุ ${endsAt.day.toString().padLeft(2, '0')}/'
                                '${endsAt.month.toString().padLeft(2, '0')}/${endsAt.year}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md.h),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: isShared ? 'รหัสทั้งหมด' : 'คูปองย่อยทั้งหมด',
                  value: summary.totalCount,
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _StatTile(
                  label: 'ยังไม่ใช้',
                  value: summary.unusedCount,
                  color: AppColors.successDark,
                ),
              ),
              SizedBox(width: AppSpacing.sm.w),
              Expanded(
                child: _StatTile(
                  label: isShared ? 'ใช้ไปแล้ว (ครั้ง)' : 'ใช้แล้ว',
                  value: summary.usedCount,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (!isShared && summary.totalCount > 0) ...[
            SizedBox(height: AppSpacing.sm.h + 4.h),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm.r),
                    child: LinearProgressIndicator(
                      value: usedRatio,
                      minHeight: 6.h,
                      color: AppColors.brand,
                      backgroundColor: AppColors.highlightLight,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                Text(
                  'ใช้ไป ${(usedRatio * 100).round()}%',
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, this.focus = false});

  final String label;
  final bool focus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: focus ? AppColors.brand : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.badge.r),
        border: Border.all(
          color: focus ? AppColors.brand : AppColors.highlightLight,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.captionM.copyWith(
          color: focus ? AppColors.onPrimary : AppColors.onSurface,
          fontWeight: focus ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.color = AppColors.onSurface,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm.w + 4.w,
        vertical: AppSpacing.sm.h + 2.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.captionM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          Text('$value', style: AppTypography.headingH3.copyWith(color: color)),
        ],
      ),
    );
  }
}
