import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../tables/product_batches.dart';
import '../tables/product_stock_by_location.dart';
import '../tables/storage_locations.dart';

part 'storage_location_dao.g.dart';

@DriftAccessor(
  tables: [StorageLocations, ProductStockByLocation, ProductBatches],
)
class StorageLocationDao extends DatabaseAccessor<AppDatabase>
    with _$StorageLocationDaoMixin {
  StorageLocationDao(super.db);

  static const _uuid = Uuid();
  static const defaultLocationCode = 'MAIN';

  Future<List<StorageLocation>> getAllActive() =>
      (select(storageLocations)
            ..where((row) => row.isActive.equals(true))
            ..orderBy([
              (row) => OrderingTerm.asc(row.sortOrder),
              (row) => OrderingTerm.asc(row.code),
            ]))
          .get();

  Future<List<StorageLocation>> getAll() =>
      (select(storageLocations)..orderBy([
            (row) => OrderingTerm.asc(row.sortOrder),
            (row) => OrderingTerm.asc(row.code),
          ]))
          .get();

  Stream<List<StorageLocation>> watchAllActive() =>
      (select(storageLocations)
            ..where((row) => row.isActive.equals(true))
            ..orderBy([
              (row) => OrderingTerm.asc(row.sortOrder),
              (row) => OrderingTerm.asc(row.code),
            ]))
          .watch();

  Stream<List<StorageLocation>> watchAll() =>
      (select(storageLocations)..orderBy([
            (row) => OrderingTerm.asc(row.sortOrder),
            (row) => OrderingTerm.asc(row.code),
          ]))
          .watch();

  Future<StorageLocation?> findById(String id) => (select(
    storageLocations,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<StorageLocation?> findByCode(String code) {
    final normalized = code.trim().toUpperCase();
    return (select(
      storageLocations,
    )..where((row) => row.code.upper().equals(normalized))).getSingleOrNull();
  }

  Future<StorageLocation?> findByCodeIgnoreCase(String code) {
    final normalized = code.trim().toUpperCase();
    return (select(
      storageLocations,
    )..where((row) => row.code.upper().equals(normalized))).getSingleOrNull();
  }

  Future<int> insertLocation(StorageLocationsCompanion location) =>
      into(storageLocations).insert(location);

  Future<bool> updateLocation(StorageLocation location) =>
      update(storageLocations).replace(location);

  Future<int> countStockRows(String locationId) async {
    final stockCountExp = productStockByLocation.id.count();
    final batchCountExp = productBatches.id.count();

    final stockQuery = selectOnly(productStockByLocation)
      ..addColumns([stockCountExp])
      ..where(
        productStockByLocation.locationId.equals(locationId) &
            productStockByLocation.quantity.isBiggerThanValue(0),
      );
    final stockRow = await stockQuery.getSingle();

    final batchQuery = selectOnly(productBatches)
      ..addColumns([batchCountExp])
      ..where(
        productBatches.locationId.equals(locationId) &
            productBatches.quantity.isBiggerThanValue(0),
      );
    final batchRow = await batchQuery.getSingle();

    return (stockRow.read(stockCountExp) ?? 0) +
        (batchRow.read(batchCountExp) ?? 0);
  }

  Future<int> deleteLocation(String id) =>
      (delete(storageLocations)..where((row) => row.id.equals(id))).go();

  Future<List<StorageLocation>> getAllForPull() =>
      select(storageLocations).get();

  Future<void> upsertFromRemote(StorageLocationsCompanion location) =>
      into(storageLocations).insertOnConflictUpdate(location);

  Future<void> markSynced(String locationId) async {
    await (update(
      storageLocations,
    )..where((row) => row.id.equals(locationId))).write(
      StorageLocationsCompanion(
        syncStatus: const Value('synced'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<String> ensureDefaultLocation() async {
    final existing = await findByCode(defaultLocationCode);
    if (existing != null) {
      return existing.id;
    }

    final now = DateTime.now();
    final id = _uuid.v4();
    await insertLocation(
      StorageLocationsCompanion.insert(
        id: id,
        code: defaultLocationCode,
        name: 'คลังหลัก',
        sortOrder: const Value(0),
        isActive: const Value(true),
        createdAt: now,
        updatedAt: now,
        syncStatus: const Value('synced'),
      ),
    );
    return id;
  }
}
