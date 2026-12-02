import 'package:common/common.dart';

import 'entities/sync_log_entry.dart';
import 'entities/sync_overview.dart';

/// Background sync contract — Firebase implementation in data layer.
abstract interface class SyncService {
  Future<void> start();

  Future<void> stop();

  /// Push all outbox entries then pull remote master data.
  Future<void> syncAll();

  /// Push outbox for [entityTypes], then pull remote data for those types.
  Future<void> syncEntityTypes(List<String> entityTypes, {String? bucketId});

  /// Legacy alias for [syncAll].
  Future<void> syncNow();

  Stream<SyncStatus> get statusStream;

  SyncStatus get currentStatus;

  Stream<SyncOverview> get overviewStream;

  SyncOverview get currentOverview;

  /// ประวัติการซิงค์ล่าสุด (local) — ใหม่สุดก่อน
  Stream<List<SyncLogEntry>> watchRecentLogs({int limit = 40});

  Future<void> refreshOverview();
}
