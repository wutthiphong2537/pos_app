// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_dao.dart';

// ignore_for_file: type=lint
mixin _$SaleDaoMixin on DatabaseAccessor<AppDatabase> {
  $SalesTable get sales => attachedDatabase.sales;
  $CategoriesTable get categories => attachedDatabase.categories;
  $StorageLocationsTable get storageLocations =>
      attachedDatabase.storageLocations;
  $ProductsTable get products => attachedDatabase.products;
  $SaleItemsTable get saleItems => attachedDatabase.saleItems;
  $ProductBatchesTable get productBatches => attachedDatabase.productBatches;
  $ProductStockByLocationTable get productStockByLocation =>
      attachedDatabase.productStockByLocation;
  $StockMovementsTable get stockMovements => attachedDatabase.stockMovements;
  $SyncOutboxTable get syncOutbox => attachedDatabase.syncOutbox;
  SaleDaoManager get managers => SaleDaoManager(this);
}

class SaleDaoManager {
  final _$SaleDaoMixin _db;
  SaleDaoManager(this._db);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db.attachedDatabase, _db.sales);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(
        _db.attachedDatabase,
        _db.storageLocations,
      );
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db.attachedDatabase, _db.saleItems);
  $$ProductBatchesTableTableManager get productBatches =>
      $$ProductBatchesTableTableManager(
        _db.attachedDatabase,
        _db.productBatches,
      );
  $$ProductStockByLocationTableTableManager get productStockByLocation =>
      $$ProductStockByLocationTableTableManager(
        _db.attachedDatabase,
        _db.productStockByLocation,
      );
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(
        _db.attachedDatabase,
        _db.stockMovements,
      );
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db.attachedDatabase, _db.syncOutbox);
}
