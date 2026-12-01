import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../widgets/cloud_account_card.dart';

class SyncPage extends StatefulWidget {
  const SyncPage({super.key});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  late final SyncService _syncService;

  @override
  void initState() {
    super.initState();
    _syncService = GetIt.I<SyncService>();
    unawaited(_syncService.refreshOverview());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('ซิงค์ข้อมูล', style: AppTypography.headingH3),
      ),
      body: StreamBuilder<SyncOverview>(
        stream: _syncService.overviewStream,
        initialData: _syncService.currentOverview,
        builder: (context, snapshot) {
          final overview = snapshot.data ?? _syncService.currentOverview;
          return SafeArea(
            child: ListView(
              padding: EdgeInsets.all(AppSpacing.xl.w),
              children: [
                CloudAccountCard(
                  onSignedIn: () => unawaited(_syncService.syncAll()),
                ),
                SizedBox(height: AppSpacing.md.h),
                _SummaryHeader(
                  overview: overview,
                  onSyncAll: overview.isSyncing || !overview.isOnline
                      ? null
                      : () => unawaited(_syncService.syncAll()),
                ),
                if (overview.lastErrorMessage != null || !overview.isOnline) ...[
                  SizedBox(height: AppSpacing.md.h),
                  _HintCard(
                    message: overview.lastErrorMessage ??
                        'ออฟไลน์ — ขายได้ตามปกติ ข้อมูลจะส่งเมื่อมีเน็ต',
                    isError: overview.status == SyncStatus.error,
                  ),
                ],
                SizedBox(height: AppSpacing.lg.h),
                Text(
                  'รายการตามประเภท',
                  style: AppTypography.headingH4,
                ),
                SizedBox(height: AppSpacing.md.h),
                ...overview.buckets.map(
                  (bucket) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md.h),
                    child: _SyncBucketCard(
                      bucket: bucket,
                      overview: overview,
                      onSync: () => unawaited(
                        _syncService.syncEntityTypes(
                          bucket.entityTypes,
                          bucketId: bucket.id,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.lg.h),
                Text('ประวัติการซิงค์', style: AppTypography.headingH4),
                SizedBox(height: AppSpacing.md.h),
                StreamBuilder<List<SyncLogEntry>>(
                  stream: _syncService.watchRecentLogs(),
                  builder: (context, logSnapshot) {
                    final logs = logSnapshot.data ?? const <SyncLogEntry>[];
                    if (logs.isEmpty) {
                      return CommonCard(
                        child: Text(
                          'ยังไม่มีประวัติ — กดซิงค์แล้วจะบันทึกที่นี่',
                          style: AppTypography.bodyM.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final log in logs)
                          Padding(
                            padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                            child: _SyncLogCard(log: log),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.overview,
    required this.onSyncAll,
  });

  final SyncOverview overview;
  final VoidCallback? onSyncAll;

  @override
  Widget build(BuildContext context) {
    final title = switch (overview.status) {
      SyncStatus.syncing => 'กำลังซิงค์…',
      SyncStatus.error => 'ซิงค์ไม่สำเร็จ',
      SyncStatus.pending => 'มีข้อมูลรอส่ง',
      SyncStatus.synced => 'อัปเดตคลาวด์แล้ว',
      SyncStatus.idle => 'พร้อมซิงค์',
    };

    final subtitle = !overview.isOnline
        ? 'ไม่มีอินเทอร์เน็ต — ขาย/ใช้งาน local ได้ตามปกติ กดซิงค์เมื่อมีเน็ต'
        : overview.totalPending > 0
            ? 'ค้างทั้งหมด ${overview.totalPending} รายการ — กดซิงค์เมื่อพร้อม (ไม่ซิงค์อัตโนมัติ)'
            : overview.lastSyncedAt != null
                ? 'ซิงค์ล่าสุด ${overview.lastSyncedAt!.toThaiDateTimeRow()}'
                : 'ยังไม่เคยซิงค์ในรอบนี้ — กดซิงค์ทั้งหมดเมื่อต้องการอัปเดตคลาวด์';

    return CommonCard(
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: _statusColor(overview).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _statusIcon(overview),
              color: _statusColor(overview),
              size: 28.w,
            ),
          ),
          SizedBox(width: AppSpacing.lg.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.headingH3),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  subtitle,
                  style: AppTypography.bodyM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  overview.isOnline ? 'ออนไลน์' : 'ออฟไลน์',
                  style: AppTypography.captionM.copyWith(
                    color: overview.isOnline
                        ? AppColors.successDark
                        : AppColors.warningDark,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md.w),
          CommonButton(
            label: 'ซิงค์ทั้งหมด',
            expand: false,
            isLoading: overview.isSyncing && overview.syncingBucketId == null,
            onPressed: onSyncAll,
          ),
        ],
      ),
    );
  }

  Color _statusColor(SyncOverview overview) => switch (overview.status) {
        SyncStatus.error => AppColors.error,
        SyncStatus.pending => AppColors.warningDark,
        SyncStatus.syncing => AppColors.primary,
        SyncStatus.synced => AppColors.successDark,
        SyncStatus.idle => AppColors.onSurfaceVariant,
      };

  IconData _statusIcon(SyncOverview overview) => switch (overview.status) {
        SyncStatus.syncing => Icons.sync,
        SyncStatus.pending => Icons.cloud_upload_outlined,
        SyncStatus.error => Icons.cloud_off_outlined,
        SyncStatus.synced => Icons.cloud_done_outlined,
        SyncStatus.idle => Icons.cloud_queue_outlined,
      };
}

class _HintCard extends StatelessWidget {
  const _HintCard({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md.w),
      decoration: BoxDecoration(
        color: isError ? AppColors.errorLight : AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            color: isError ? AppColors.error : AppColors.warningDark,
            size: 20.w,
          ),
          SizedBox(width: AppSpacing.sm.w),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncBucketCard extends StatelessWidget {
  const _SyncBucketCard({
    required this.bucket,
    required this.overview,
    required this.onSync,
  });

  final SyncEntityBucket bucket;
  final SyncOverview overview;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final isThisSyncing =
        overview.isSyncing && overview.syncingBucketId == bucket.id;
    final canSync = overview.isOnline &&
        overview.isFirebaseAvailable &&
        !overview.isSyncing;

    return CommonCard(
      child: Row(
        children: [
          Icon(_iconFor(bucket.id), color: AppColors.primary, size: 28.w),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bucket.label, style: AppTypography.headingH4),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  bucket.hasPending
                      ? 'ค้าง ${bucket.pendingCount} รายการ'
                      : 'ไม่มีรายการค้าง',
                  style: AppTypography.bodyM.copyWith(
                    color: bucket.hasPending
                        ? AppColors.warningDark
                        : AppColors.successDark,
                  ),
                ),
              ],
            ),
          ),
          CommonButton(
            label: 'ซิงค์',
            expand: false,
            variant: CommonButtonVariant.secondary,
            isLoading: isThisSyncing,
            onPressed: canSync ? onSync : null,
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String id) => switch (id) {
        'products' => Icons.inventory_2_outlined,
        'categories' => Icons.category_outlined,
        'storageLocations' => Icons.place_outlined,
        'sales' => Icons.receipt_long_outlined,
        'productImages' => Icons.image_outlined,
        _ => Icons.cloud_outlined,
      };
}

class _SyncLogCard extends StatelessWidget {
  const _SyncLogCard({required this.log});

  final SyncLogEntry log;

  @override
  Widget build(BuildContext context) {
    final color = log.isSuccess ? AppColors.successDark : AppColors.error;
    return CommonCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            log.isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: color,
            size: 22.w,
          ),
          SizedBox(width: AppSpacing.md.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        log.triggerLabel,
                        style: AppTypography.headingH4,
                      ),
                    ),
                    Text(
                      log.finishedAt.toThaiDateTimeRow(),
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  log.summaryText,
                  style: AppTypography.bodyM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                if (log.errorMessage != null) ...[
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    log.errorMessage!,
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
