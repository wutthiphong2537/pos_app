import 'package:common/common.dart';

import 'entities/sync_history_entry.dart';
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

  /// Push pending outbox rows for [entityTypes] without pulling master data.
  Future<void> pushPending(List<String> entityTypes);

  /// Legacy alias for [syncAll].
  Future<void> syncNow();

  Stream<SyncStatus> get statusStream;

  SyncStatus get currentStatus;

  Stream<SyncOverview> get overviewStream;

  SyncOverview get currentOverview;

  /// ประวัติการซิงค์ล่าสุด (local) — ใหม่สุดก่อน
  Stream<List<SyncLogEntry>> watchRecentLogs({int limit = 40});

  /// ประวัติรายการที่ซิงค์แยกตามประเภท (local เท่านั้น ไม่ซิงค์ขึ้น Firebase)
  Stream<List<SyncHistoryEntry>> watchHistoryByBucket(
    String bucketId, {
    int limit = 100,
  });

  /// Fires after remote shop settings are applied to local storage.
  Stream<void> get settingsChangedStream;

  /// Fires after remote customer docs are applied to local storage.
  Stream<void> get customersChangedStream;

  /// Fires after remote coupon campaigns/codes are applied to local storage.
  Stream<void> get couponsChangedStream;

  Future<void> refreshOverview();

  /// ออกคูปองย่อยรหัสไม่ซ้ำตอนพิมพ์ ต้องออนไลน์ เขียน Firestore แล้วใส่ Drift
  Future<List<String>> issueUniqueCoupons({
    required String campaignId,
    required int count,
  });
}
