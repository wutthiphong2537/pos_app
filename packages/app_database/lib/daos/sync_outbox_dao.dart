import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/sync_outbox.dart';

part 'sync_outbox_dao.g.dart';

@DriftAccessor(tables: [SyncOutbox])
class SyncOutboxDao extends DatabaseAccessor<AppDatabase>
    with _$SyncOutboxDaoMixin {
  SyncOutboxDao(super.db);

  Future<List<SyncOutboxData>> getPending({
    int limit = 50,
    List<String>? entityTypes,
  }) {
    final query = select(syncOutbox)
      ..orderBy([(row) => OrderingTerm.asc(row.createdAt)])
      ..limit(limit);

    if (entityTypes != null && entityTypes.isNotEmpty) {
      query.where((row) => row.entityType.isIn(entityTypes));
    }

    return query.get();
  }

  Future<int> countPending({List<String>? entityTypes}) async {
    final countExp = syncOutbox.id.count();
    final query = selectOnly(syncOutbox)..addColumns([countExp]);
    if (entityTypes != null && entityTypes.isNotEmpty) {
      query.where(syncOutbox.entityType.isIn(entityTypes));
    }
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<bool> hasEntry({
    required String entityType,
    required String entityId,
  }) async {
    final row =
        await (select(syncOutbox)
              ..where(
                (r) =>
                    r.entityType.equals(entityType) &
                    r.entityId.equals(entityId),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<Map<String, int>> countGroupedByEntityType() async {
    final rows = await select(syncOutbox).get();
    final counts = <String, int>{};
    for (final row in rows) {
      counts.update(row.entityType, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  Future<void> deleteById(String id) async {
    await (delete(syncOutbox)..where((row) => row.id.equals(id))).go();
  }

  Future<void> recordFailure(String id, String error) async {
    final row = await (select(
      syncOutbox,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return;
    }

    await (update(syncOutbox)..where((r) => r.id.equals(id))).write(
      SyncOutboxCompanion(
        retryCount: Value(row.retryCount + 1),
        lastError: Value(error),
      ),
    );
  }

  Future<void> enqueueUpsert({
    required String id,
    required String entityType,
    required String entityId,
    required String payload,
  }) async {
    final now = DateTime.now();
    await transaction(() async {
      await (delete(syncOutbox)..where(
            (row) =>
                row.entityType.equals(entityType) &
                row.entityId.equals(entityId),
          ))
          .go();
      await into(syncOutbox).insert(
        SyncOutboxCompanion.insert(
          id: id,
          entityType: entityType,
          entityId: entityId,
          payload: payload,
          createdAt: now,
        ),
      );
    });
  }
}
