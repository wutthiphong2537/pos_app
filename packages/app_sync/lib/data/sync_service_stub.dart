import 'dart:async';

import 'package:common/common.dart';

import '../domain/entities/sync_history_entry.dart';
import '../domain/entities/sync_log_entry.dart';
import '../domain/entities/sync_overview.dart';
import '../domain/sync_service.dart';

class SyncServiceStub implements SyncService {
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<SyncOverview> _overviewController =
      StreamController<SyncOverview>.broadcast();

  SyncOverview _overview = SyncOverview.initial();

  @override
  SyncStatus get currentStatus => _overview.status;

  @override
  Stream<SyncStatus> get statusStream => _statusController.stream;

  @override
  SyncOverview get currentOverview => _overview;

  @override
  Stream<SyncOverview> get overviewStream => _overviewController.stream;

  @override
  Stream<List<SyncLogEntry>> watchRecentLogs({int limit = 40}) =>
      Stream.value(const []);

  @override
  Stream<List<SyncHistoryEntry>> watchHistoryByBucket(
    String bucketId, {
    int limit = 100,
  }) => Stream.value(const []);

  @override
  Stream<void> get settingsChangedStream => const Stream.empty();

  @override
  Stream<void> get customersChangedStream => const Stream.empty();

  @override
  Stream<void> get couponsChangedStream => const Stream.empty();

  @override
  Future<void> start() async {
    _publish(_overview.copyWith(status: SyncStatus.idle));
  }

  @override
  Future<void> stop() async {
    _publish(_overview.copyWith(status: SyncStatus.idle));
  }

  @override
  Future<void> syncNow() => syncAll();

  @override
  Future<void> syncAll() async {
    _publish(
      _overview.copyWith(
        status: SyncStatus.synced,
        lastSyncedAt: DateTime.now(),
        clearError: true,
        clearSyncingBucket: true,
      ),
    );
  }

  @override
  Future<void> pushPending(List<String> entityTypes) =>
      syncEntityTypes(entityTypes);

  @override
  Future<void> syncEntityTypes(
    List<String> entityTypes, {
    String? bucketId,
  }) async {
    _publish(
      _overview.copyWith(
        status: SyncStatus.synced,
        lastSyncedAt: DateTime.now(),
        clearError: true,
        clearSyncingBucket: true,
      ),
    );
  }

  @override
  Future<void> refreshOverview() async {
    _publish(_overview);
  }

  @override
  Future<List<String>> issueUniqueCoupons({
    required String campaignId,
    required int count,
  }) async {
    throw Exception('ต้องเชื่อมต่ออินเทอร์เน็ตเพื่อออกคูปองย่อย');
  }

  void _publish(SyncOverview overview) {
    _overview = overview;
    _statusController.add(overview.status);
    _overviewController.add(overview);
  }
}
