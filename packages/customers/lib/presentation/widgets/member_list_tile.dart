import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/customer_group.dart';
import '../../domain/entities/member_entity.dart';

class MemberListTile extends StatelessWidget {
  const MemberListTile({
    required this.member,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final MemberEntity member;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial = member.name.trim().isEmpty
        ? '?'
        : member.name.trim().characters.first;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w, vertical: 3.h),
      child: Material(
        color: selected ? AppColors.selectedSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm.w,
              vertical: AppSpacing.sm.h,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.outline,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18.r,
                  backgroundColor: selected
                      ? AppColors.primary
                      : AppColors.highlightLightest,
                  child: Text(
                    initial,
                    style: AppTypography.headingH4.copyWith(
                      color: selected ? AppColors.onPrimary : AppColors.primary,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyM.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.selectedOnSurface
                              : AppColors.onSurface,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '${member.code} · ${member.phone.isEmpty ? 'ไม่มีเบอร์' : member.phone}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyS,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.xs.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${member.pointsBalance}',
                      style: AppTypography.headingH4.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      member.isActive
                          ? customerGroupLabel(member.customerGroup)
                          : 'ปิดใช้',
                      style: AppTypography.captionM,
                    ),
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
