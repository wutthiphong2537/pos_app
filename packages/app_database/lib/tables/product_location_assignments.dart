import 'package:drift/drift.dart';

import 'products.dart';
import 'storage_locations.dart';

@DataClassName('ProductLocationAssignment')
@TableIndex(
  name: 'idx_product_location_assignments_product',
  columns: {#productId},
)
@TableIndex(
  name: 'idx_product_location_assignments_unique',
  columns: {#productId, #locationId},
  unique: true,
)
class ProductLocationAssignments extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get locationId =>
      text().references(StorageLocations, #id)();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
