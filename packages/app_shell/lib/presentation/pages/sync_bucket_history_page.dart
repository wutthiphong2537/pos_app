import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

enum _DirectionFilter { all, push, pull }

class SyncBucketHistoryPage extends StatefulWidget {
  const SyncBucketHistoryPage({super.key, required this.bucket});

  final SyncEntityBucket bucket;

  static Future<void> open(
    BuildContext context, {
    required SyncEntityBucket bucket,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SyncBucketHistoryPage(bucket: bucket),
      ),
    );
  }

  @override
  State<SyncBucketHistoryPage> createState() => _SyncBucketHistoryPageState();
}

class _SyncBucketHistoryPageState extends State<SyncBucketHistoryPage> {
  late final SyncService _syncService;
  _DirectionFilter _filter = _DirectionFilter.all;

  @override
  void initState() {
    super.initState();
    _syncService = GetIt.I<SyncService>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          'รายการซิงค์ · ${widget.bucket.label}',
          style: AppTypography.headingH3,
        ),
        actions: [
          StreamBuilder<SyncOverview>(
            stream: _syncService.overviewStream,
            initialData: _syncService.currentOverview,
            builder: (context, snapshot) {
              final overview = snapshot.data ?? _syncService.currentOverview;
              final isSyncing =
                  overview.isSyncing &&
                  overview.syncingBucketId == widget.bucket.id;
              final canSync =
                  overview.isOnline &&
                  overview.isFirebaseAvailable &&
                  !overview.isSyncing;
              return Padding(
                padding: EdgeInsets.only(right: AppSpacing.md.w),
                child: Center(
                  child: CommonButton(
                    label: 'ซิงค์',
                    expand: false,
                    variant: CommonButtonVariant.secondary,
                    isLoading: isSyncing,
                    onPressed: canSync
                        ? () => unawaited(
                            _syncService.syncEntityTypes(
                              widget.bucket.entityTypes,
                              bucketId: widget.bucket.id,
                            ),
                          )
                        : null,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<SyncHistoryEntry>>(
          stream: _syncService.watchHistoryByBucket(widget.bucket.id),
          builder: (context, snapshot) {
            final allItems = snapshot.data ?? const <SyncHistoryEntry>[];
            final pushCount = allItems.where((e) => e.isPush).length;
            final pullCount = allItems.length - pushCount;
            final items = switch (_filter) {
              _DirectionFilter.all => allItems,
              _DirectionFilter.push =>
                allItems.where((e) => e.isPush).toList(growable: false),
              _DirectionFilter.pull =>
                allItems.where((e) => !e.isPush).toList(growable: false),
            };

            return ListView(
              padding: EdgeInsets.all(AppSpacing.xl.w),
              children: [
                Text(
                  'เก็บประวัติไว้เฉพาะในเครื่องนี้ ไม่ซิงค์ขึ้น Firebase',
                  style: AppTypography.bodyS.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: AppSpacing.md.h),
                Wrap(
                  spacing: AppSpacing.sm.w,
                  runSpacing: AppSpacing.sm.h,
                  children: [
                    _FilterChip(
                      label: 'ทั้งหมด (${allItems.length})',
                      selected: _filter == _DirectionFilter.all,
                      onTap: () =>
                          setState(() => _filter = _DirectionFilter.all),
                    ),
                    _FilterChip(
                      label: 'ส่งขึ้น ($pushCount)',
                      selected: _filter == _DirectionFilter.push,
                      onTap: () =>
                          setState(() => _filter = _DirectionFilter.push),
                    ),
                    _FilterChip(
                      label: 'ดึงลง ($pullCount)',
                      selected: _filter == _DirectionFilter.pull,
                      onTap: () =>
                          setState(() => _filter = _DirectionFilter.pull),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md.h),
                if (items.isEmpty)
                  CommonCard(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
                      child: Text(
                        'ยังไม่มีประวัติการซิงค์สำหรับ "${widget.bucket.label}"',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyM.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final item in items)
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm.h),
                      child: _HistoryItemCard(item: item),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.badge.r);
    return Material(
      color: selected ? AppColors.brand : AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md.w,
            vertical: AppSpacing.xs.h + 4.h,
          ),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppColors.brand : AppColors.outline,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodyS.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurface,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryItemCard extends StatelessWidget {
  const _HistoryItemCard({required this.item});

  final SyncHistoryEntry item;

  @override
  Widget build(BuildContext context) {
    final badgeColor = !item.isSuccess
        ? AppColors.error
        : item.isPush
        ? AppColors.brand
        : AppColors.successDark;

    return CommonCard(
      showShadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
            child: Icon(
              !item.isSuccess
                  ? Icons.error_outline
                  : item.isPush
                  ? Icons.cloud_upload_outlined
                  : Icons.cloud_download_outlined,
              size: 18.sp,
              color: badgeColor,
            ),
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
                        item.title,
                        style: AppTypography.headingH4,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm.w),
                    CommonStatusBadge(
                      label: item.isSuccess ? item.directionLabel : 'ล้มเหลว',
                      color: badgeColor,
                      compact: true,
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  [
                    SyncLogEntry.labelForEntityType(item.entityType),
                    if (item.subtitle != null && item.subtitle!.isNotEmpty)
                      item.subtitle!,
                  ].join(' · '),
                  style: AppTypography.bodyS.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                if (item.errorMessage != null &&
                    item.errorMessage!.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    item.errorMessage!,
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md.w),
          Text(
            item.syncedAt.toThaiDateTimeRow(),
            style: AppTypography.captionM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
