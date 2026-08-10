import 'package:drift/drift.dart';

import 'categories.dart';

@TableIndex(name: 'idx_products_barcode', columns: {#barcode}, unique: true)
@TableIndex(name: 'idx_products_sku', columns: {#sku}, unique: true)
@TableIndex(name: 'idx_products_category_id', columns: {#categoryId})
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get barcode => text().nullable()();
  TextColumn get sku => text().nullable()();
  TextColumn get name => text()();
  TextColumn get categoryId =>
      text().nullable().references(Categories, #id)();
  TextColumn get unit => text().withDefault(const Constant('ชิ้น'))();
  RealColumn get price => real()();
  RealColumn get cost => real().nullable()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isQuickKey => boolean().withDefault(const Constant(false))();
  TextColumn get imageLocalPath => text().nullable()();
  TextColumn get imageStoragePath => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  DateTimeColumn get imageUpdatedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
