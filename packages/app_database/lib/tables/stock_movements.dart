import 'package:drift/drift.dart';

import 'product_batches.dart';
import 'products.dart';
import 'storage_locations.dart';

@TableIndex(name: 'idx_stock_movements_product_id', columns: {#productId})
@TableIndex(
  name: 'idx_stock_movements_reference',
  columns: {#referenceType, #referenceId},
)
class StockMovements extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();
  IntColumn get quantityDelta => integer()();
  TextColumn get referenceType => text()();
  TextColumn get referenceId => text()();
  TextColumn get batchId =>
      text().nullable().references(ProductBatches, #id)();
  TextColumn get locationId =>
      text().nullable().references(StorageLocations, #id)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
