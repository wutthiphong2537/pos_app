import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../core/router/app_shell_navigator.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final syncService = GetIt.instance<SyncService>();

    return StreamBuilder<SyncOverview>(
      stream: syncService.overviewStream,
      initialData: syncService.currentOverview,
      builder: (context, snapshot) {
        final overview = snapshot.data ?? syncService.currentOverview;
        final pending = overview.totalPending;

        return Tooltip(
          message: _tooltip(overview),
          child: IconButton(
            onPressed: () => context.goToSync(),
            icon: Badge(
              isLabelVisible: pending > 0,
              label: Text(
                pending > 99 ? '99+' : '$pending',
                style: TextStyle(fontSize: 9.sp, color: AppColors.onPrimary),
              ),
              backgroundColor: AppColors.warningDark,
              child: Icon(
                _iconFor(overview.status),
                size: 18.w,
                color: _colorFor(overview.status),
              ),
            ),
          ),
        );
      },
    );
  }

  String _tooltip(SyncOverview overview) {
    if (!overview.isOnline) {
      return 'ออฟไลน์ — เปิดหน้าซิงค์';
    }
    if (overview.totalPending > 0) {
      return 'ค้าง ${overview.totalPending} รายการ — เปิดหน้าซิงค์แล้วกดซิงค์';
    }
    return 'ซิงค์ข้อมูล (กดเมื่อต้องการ)';
  }

  IconData _iconFor(SyncStatus status) => switch (status) {
        SyncStatus.syncing => Icons.sync,
        SyncStatus.pending => Icons.cloud_upload_outlined,
        SyncStatus.error => Icons.cloud_off_outlined,
        SyncStatus.synced => Icons.cloud_done_outlined,
        SyncStatus.idle => Icons.cloud_queue_outlined,
      };

  Color _colorFor(SyncStatus status) => switch (status) {
        SyncStatus.error => AppColors.error,
        SyncStatus.pending => AppColors.warningDark,
        SyncStatus.syncing => AppColors.primary,
        SyncStatus.synced => AppColors.successDark,
        SyncStatus.idle => AppColors.onSurfaceVariant,
      };
}
