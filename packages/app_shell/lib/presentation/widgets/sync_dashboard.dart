import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';

/// DreamsPOS-style KPI strip for shop sync health (local overview, not Firebase Usage).
class SyncDashboard extends StatelessWidget {
  const SyncDashboard({
    super.key,
    required this.overview,
    required this.onSyncAll,
    required this.onSyncBucket,
  });

  final SyncOverview overview;
  final VoidCallback? onSyncAll;
  final void Function(SyncEntityBucket bucket) onSyncBucket;

  static const _kpiPending = Color(0xFFFE9F43);
  static const _kpiNetwork = Color(0xFF092C4C);
  static const _kpiStatus = Color(0xFF0E9384);
  static const _kpiLastSync = Color(0xFF155EEF);

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (overview.status) {
      SyncStatus.syncing => 'กำลังซิงค์',
      SyncStatus.error => 'ผิดพลาด',
      SyncStatus.pending => 'มีคิวค้าง',
      SyncStatus.synced => 'อัปเดตแล้ว',
      SyncStatus.idle => 'พร้อมซิงค์',
    };

    final lastSyncValue =
        overview.lastSyncedAt?.toThaiDateTimeRow() ?? 'ยังไม่เคย';
    final canSyncBucket = overview.isOnline &&
        overview.isFirebaseAvailable &&
        !overview.isSyncing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('ภาพรวมการซิงค์', style: AppTypography.headingH3),
            ),
            CommonButton(
              label: 'ซิงค์ทั้งหมด',
              expand: false,
              isLoading: overview.isSyncing && overview.syncingBucketId == null,
              onPressed: onSyncAll,
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            final cards = [
              _KpiCard(
                label: 'ค้างทั้งหมด',
                value: '${overview.totalPending}',
                background: _kpiPending,
                icon: Icons.cloud_upload_outlined,
              ),
              _KpiCard(
                label: 'เครือข่าย',
                value: overview.isOnline ? 'ออนไลน์' : 'ออฟไลน์',
                background: _kpiNetwork,
                icon: overview.isOnline
                    ? Icons.wifi
                    : Icons.wifi_off_outlined,
              ),
              _KpiCard(
                label: 'สถานะซิงค์',
                value: statusLabel,
                background: _kpiStatus,
                icon: _statusIcon(overview.status),
              ),
              _KpiCard(
                label: 'ซิงค์ล่าสุด',
                value: lastSyncValue,
                background: _kpiLastSync,
                icon: Icons.schedule_outlined,
              ),
            ];

            if (wide) {
              return Row(
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) SizedBox(width: AppSpacing.md.w),
                    Expanded(child: cards[i]),
                  ],
                ],
              );
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: cards[0]),
                    SizedBox(width: AppSpacing.md.w),
                    Expanded(child: cards[1]),
                  ],
                ),
                SizedBox(height: AppSpacing.md.h),
                Row(
                  children: [
                    Expanded(child: cards[2]),
                    SizedBox(width: AppSpacing.md.w),
                    Expanded(child: cards[3]),
                  ],
                ),
              ],
            );
          },
        ),
        SizedBox(height: AppSpacing.lg.h),
        Text('คิวตามประเภท', style: AppTypography.headingH4),
        SizedBox(height: AppSpacing.md.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 560
                    ? 2
                    : 1;
            return Wrap(
              spacing: AppSpacing.md.w,
              runSpacing: AppSpacing.md.h,
              children: [
                for (final bucket in overview.buckets)
                  SizedBox(
                    width: crossAxisCount == 1
                        ? constraints.maxWidth
                        : (constraints.maxWidth -
                                AppSpacing.md.w * (crossAxisCount - 1)) /
                            crossAxisCount,
                    child: _BucketMetricCard(
                      bucket: bucket,
                      isSyncing: overview.isSyncing &&
                          overview.syncingBucketId == bucket.id,
                      onSync: canSyncBucket
                          ? () => onSyncBucket(bucket)
                          : null,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  IconData _statusIcon(SyncStatus status) => switch (status) {
        SyncStatus.syncing => Icons.sync,
        SyncStatus.pending => Icons.hourglass_top_outlined,
        SyncStatus.error => Icons.error_outline,
        SyncStatus.synced => Icons.cloud_done_outlined,
        SyncStatus.idle => Icons.cloud_queue_outlined,
      };
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.background,
    required this.icon,
  });

  final String label;
  final String value;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md.w,
        vertical: AppSpacing.lg.h,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40ECECEC),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: background, size: 22.w),
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodyS.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: AppTypography.headingH3.copyWith(color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BucketMetricCard extends StatelessWidget {
  const _BucketMetricCard({
    required this.bucket,
    required this.isSyncing,
    this.onSync,
  });

  final SyncEntityBucket bucket;
  final bool isSyncing;
  final VoidCallback? onSync;

  static const _tints = <String, (Color, Color)>{
    'products': (Color(0xFFFFF6EE), Color(0xFFFE9F43)),
    'categories': (Color(0xFFEDEDFB), Color(0xFF7367F0)),
    'storageLocations': (Color(0xFFE9F5F4), Color(0xFF0E9384)),
    'sales': (Color(0xFFE9F8FB), Color(0xFF00CFE8)),
    'customers': (Color(0xFFFCEFEA), Color(0xFFE04F16)),
    'productImages': (Color(0xFFFFE2E5), Color(0xFFFF616D)),
  };

  @override
  Widget build(BuildContext context) {
    final tint =
        _tints[bucket.id] ?? (AppColors.selectedSurface, AppColors.primary);
    final icon = switch (bucket.id) {
      'products' => Icons.inventory_2_outlined,
      'categories' => Icons.category_outlined,
      'storageLocations' => Icons.place_outlined,
      'sales' => Icons.receipt_long_outlined,
      'customers' => Icons.people_outline,
      'productImages' => Icons.image_outlined,
      _ => Icons.cloud_outlined,
    };

    return Container(
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        border: Border.all(color: AppColors.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40ECECEC),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bucket.pendingCount}',
                      style: AppTypography.headingH3,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      bucket.label,
                      style: AppTypography.bodyS.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: tint.$1,
                  borderRadius: BorderRadius.circular(AppRadius.sm.r),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: tint.$2, size: 24.w),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  bucket.hasPending ? 'รอส่งขึ้นคลาวด์' : 'คิวว่าง',
                  style: AppTypography.captionM.copyWith(
                    color: bucket.hasPending
                        ? AppColors.warningDark
                        : AppColors.successDark,
                  ),
                ),
              ),
              SizedBox(
                height: 36.h,
                child: CommonButton(
                  label: 'ซิงค์',
                  expand: false,
                  variant: CommonButtonVariant.secondary,
                  isLoading: isSyncing,
                  onPressed: onSync,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
