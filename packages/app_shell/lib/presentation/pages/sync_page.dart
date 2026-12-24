import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../widgets/sync_dashboard.dart';
import 'sync_bucket_history_page.dart';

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
                SyncDashboard(
                  overview: overview,
                  onSyncAll: overview.isSyncing || !overview.isOnline
                      ? null
                      : () => unawaited(_syncService.syncAll()),
                  onSyncBucket: (bucket) => unawaited(
                    _syncService.syncEntityTypes(
                      bucket.entityTypes,
                      bucketId: bucket.id,
                    ),
                  ),
                  onTapBucket: (bucket) => unawaited(
                    SyncBucketHistoryPage.open(context, bucket: bucket),
                  ),
                ),
                if (overview.lastErrorMessage != null ||
                    !overview.isOnline) ...[
                  SizedBox(height: AppSpacing.md.h),
                  _HintCard(
                    message:
                        overview.lastErrorMessage ??
                        'ออฟไลน์ — ขายได้ตามปกติ ข้อมูลจะส่งเมื่อมีเน็ต',
                    isError: overview.status == SyncStatus.error,
                  ),
                ],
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

class _HintCard extends StatelessWidget {
  const _HintCard({required this.message, required this.isError});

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
              style: AppTypography.bodyM.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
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
