// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_batch_dao.dart';

// ignore_for_file: type=lint
mixin _$ProductBatchDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $ProductsTable get products => attachedDatabase.products;
  $ProductBatchesTable get productBatches => attachedDatabase.productBatches;
  $StockMovementsTable get stockMovements => attachedDatabase.stockMovements;
  ProductBatchDaoManager get managers => ProductBatchDaoManager(this);
}

class ProductBatchDaoManager {
  final _$ProductBatchDaoMixin _db;
  ProductBatchDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(
        _db.attachedDatabase,
        _db.storageLocations,
      );
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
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
