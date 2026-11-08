// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_stock_by_location_dao.dart';

// ignore_for_file: type=lint
mixin _$ProductStockByLocationDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $ProductsTable get products => attachedDatabase.products;
  $ProductStockByLocationTable get productStockByLocation =>
      attachedDatabase.productStockByLocation;
  $ProductBatchesTable get productBatches => attachedDatabase.productBatches;
  $StockMovementsTable get stockMovements => attachedDatabase.stockMovements;
  ProductStockByLocationDaoManager get managers =>
      ProductStockByLocationDaoManager(this);
}

class ProductStockByLocationDaoManager {
  final _$ProductStockByLocationDaoMixin _db;
  ProductStockByLocationDaoManager(this._db);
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
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(
        _db.attachedDatabase,
        _db.stockMovements,
      );
}
