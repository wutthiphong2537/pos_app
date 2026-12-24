import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/promotions.dart';

part 'promotion_dao.g.dart';

@DriftAccessor(tables: [Promotions])
class PromotionDao extends DatabaseAccessor<AppDatabase>
    with _$PromotionDaoMixin {
  PromotionDao(super.db);

  Future<List<Promotion>> getAll() => (select(
    promotions,
  )..orderBy([(row) => OrderingTerm.asc(row.name)])).get();

  Future<Promotion?> findById(String id) =>
      (select(promotions)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<void> upsert(PromotionsCompanion row) =>
      into(promotions).insertOnConflictUpdate(row);

  Future<void> deleteMissing(Set<String> remoteIds) async {
    final local = await getAll();
    for (final row in local) {
      if (!remoteIds.contains(row.id)) {
        await (delete(
          promotions,
        )..where((item) => item.id.equals(row.id))).go();
      }
    }
  }
}
