// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_count_dao.dart';

// ignore_for_file: type=lint
mixin _$LocationCountDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $ProductsTable get products => attachedDatabase.products;
  $ProductStockByLocationTable get productStockByLocation =>
      attachedDatabase.productStockByLocation;
  $ProductBatchesTable get productBatches => attachedDatabase.productBatches;
  LocationCountDaoManager get managers => LocationCountDaoManager(this);
}

class LocationCountDaoManager {
  final _$LocationCountDaoMixin _db;
  LocationCountDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(
        _db.attachedDatabase,
        _db.storageLocations,
      );
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$ProductStockByLocationTableTableManager get productStockByLocation =>
      $$ProductStockByLocationTableTableManager(
        _db.attachedDatabase,
        _db.productStockByLocation,
      );
  $$ProductBatchesTableTableManager get productBatches =>
      $$ProductBatchesTableTableManager(
        _db.attachedDatabase,
        _db.productBatches,
      );
}
