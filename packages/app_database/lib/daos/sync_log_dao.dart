import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/sync_logs.dart';

part 'sync_log_dao.g.dart';

@DriftAccessor(tables: [SyncLogs])
class SyncLogDao extends DatabaseAccessor<AppDatabase>
    with _$SyncLogDaoMixin {
  SyncLogDao(super.db);

  static const defaultKeepCount = 100;

  Future<void> insertLog(SyncLogsCompanion entry) async {
    await into(syncLogs).insert(entry);
    await pruneOlderThan(keep: defaultKeepCount);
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
    final rows = await (select(syncLogs)
          ..orderBy([(row) => OrderingTerm.desc(row.finishedAt)]))
        .get();
    if (rows.length <= keep) {
      return;
    }
    final toDelete = rows.skip(keep).map((row) => row.id).toList();
    await (delete(syncLogs)..where((row) => row.id.isIn(toDelete))).go();
  }
}
