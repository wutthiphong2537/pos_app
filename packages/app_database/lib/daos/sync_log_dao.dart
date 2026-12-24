import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/sync_history_items.dart';
import '../tables/sync_logs.dart';

part 'sync_log_dao.g.dart';

@DriftAccessor(tables: [SyncLogs, SyncHistoryItems])
class SyncLogDao extends DatabaseAccessor<AppDatabase> with _$SyncLogDaoMixin {
  SyncLogDao(super.db);

  static const defaultKeepCount = 100;
  static const defaultHistoryKeepCount = 500;

  Future<void> insertLog(SyncLogsCompanion entry) async {
    await into(syncLogs).insert(entry);
    await pruneOlderThan(keep: defaultKeepCount);
  }

  Future<void> insertHistoryItems(
    List<SyncHistoryItemsCompanion> entries,
  ) async {
    if (entries.isEmpty) return;
    final trimmed = entries.length > defaultHistoryKeepCount
        ? entries.sublist(entries.length - defaultHistoryKeepCount)
        : entries;
    await batch((b) {
      b.insertAll(syncHistoryItems, trimmed, mode: InsertMode.insertOrReplace);
    });
    await pruneHistoryOlderThan(keep: defaultHistoryKeepCount);
  }

  Stream<List<SyncHistoryItem>> watchHistoryByBucket(
    String bucketId, {
    int limit = 100,
  }) {
    return (select(syncHistoryItems)
          ..where((row) => row.bucketId.equals(bucketId))
          ..orderBy([(row) => OrderingTerm.desc(row.syncedAt)])
          ..limit(limit))
        .watch();
  }

  Future<void> pruneHistoryOlderThan({
    int keep = defaultHistoryKeepCount,
  }) async {
    final rows = await (select(
      syncHistoryItems,
    )..orderBy([(row) => OrderingTerm.desc(row.syncedAt)])).get();
    if (rows.length <= keep) return;
    final toDelete = rows.skip(keep).map((row) => row.id).toList();
    const chunkSize = 400;
    for (var i = 0; i < toDelete.length; i += chunkSize) {
      final chunk = toDelete.sublist(
        i,
        i + chunkSize > toDelete.length ? toDelete.length : i + chunkSize,
      );
      await (delete(syncHistoryItems)..where((row) => row.id.isIn(chunk))).go();
    }
  }

  Stream<List<SyncLog>> watchRecent({int limit = 40}) {
    return (select(syncLogs)
          ..orderBy([(row) => OrderingTerm.desc(row.finishedAt)])
          ..limit(limit))
        .watch();
  }

  Future<List<SyncLog>> listRecent({int limit = 40}) {
    return (select(syncLogs)
          ..orderBy([(row) => OrderingTerm.desc(row.finishedAt)])
          ..limit(limit))
        .get();
  }

  /// Keep the newest [keep] rows; delete the rest.
  Future<void> pruneOlderThan({int keep = defaultKeepCount}) async {
    final rows = await (select(
      syncLogs,
    )..orderBy([(row) => OrderingTerm.desc(row.finishedAt)])).get();
    if (rows.length <= keep) {
      return;
    }
    final toDelete = rows.skip(keep).map((row) => row.id).toList();
    await (delete(syncLogs)..where((row) => row.id.isIn(toDelete))).go();
  }
}
