// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_location_dao.dart';

// ignore_for_file: type=lint
mixin _$StorageLocationDaoMixin on DatabaseAccessor<AppDatabase> {
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProductsTable get products => attachedDatabase.products;
  $ProductStockByLocationTable get productStockByLocation =>
      attachedDatabase.productStockByLocation;
  $ProductBatchesTable get productBatches => attachedDatabase.productBatches;
  StorageLocationDaoManager get managers => StorageLocationDaoManager(this);
}

class StorageLocationDaoManager {
  final _$StorageLocationDaoMixin _db;
  StorageLocationDaoManager(this._db);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(
        _db.attachedDatabase,
        _db.storageLocations,
      );
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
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
