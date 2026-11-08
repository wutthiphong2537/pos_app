import 'package:drift/drift.dart';

import 'products.dart';
import 'storage_locations.dart';

@DataClassName('ProductLocationStock')
@TableIndex(
  name: 'idx_product_stock_by_location_product',
  columns: {#productId},
)
@TableIndex(
  name: 'idx_product_stock_by_location_unique',
  columns: {#productId, #locationId},
  unique: true,
)
class ProductStockByLocation extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get locationId =>
      text().references(StorageLocations, #id)();
  IntColumn get quantity => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
