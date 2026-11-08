import 'package:drift/drift.dart';

import 'products.dart';
import 'sales.dart';

@TableIndex(name: 'idx_sale_items_sale_id', columns: {#saleId})
class SaleItems extends Table {
  TextColumn get id => text()();
  TextColumn get saleId => text().references(Sales, #id)();
  TextColumn get productId =>
      text().nullable().references(Products, #id)();
  TextColumn get productName => text()();
  TextColumn get barcode => text().nullable()();
  RealColumn get unitPrice => real()();
  IntColumn get quantity => integer()();
  RealColumn get subtotal => real()();
  BoolColumn get isVatable => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
