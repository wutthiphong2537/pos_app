import 'package:drift/drift.dart';

import 'products.dart';
import 'storage_locations.dart';

@DataClassName('ProductBatch')
@TableIndex(name: 'idx_product_batches_product_id', columns: {#productId})
@TableIndex(name: 'idx_product_batches_expiry_date', columns: {#expiryDate})
class ProductBatches extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(Products, #id)();
  IntColumn get quantity => integer().withDefault(const Constant(0))();
  DateTimeColumn get expiryDate => dateTime()();
  DateTimeColumn get receivedAt => dateTime()();
  TextColumn get lotCode => text().nullable()();
  TextColumn get locationId =>
      text().nullable().references(StorageLocations, #id)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
