import 'package:drift/drift.dart';

import 'products.dart';
import 'sales.dart';

@TableIndex(name: 'idx_sale_items_sale_id', columns: {#saleId})
class SaleItems extends Table {
  TextColumn get id => text()();
  TextColumn get saleId => text().references(Sales, #id)();
  TextColumn get productId => text().nullable().references(Products, #id)();
  TextColumn get productName => text()();
  TextColumn get barcode => text().nullable()();
  RealColumn get unitPrice => real()();
  IntColumn get quantity => integer()();
  RealColumn get subtotal => real()();
  RealColumn get manualDiscount => real().withDefault(const Constant(0))();
  TextColumn get manualDiscountReason => text().nullable()();
  TextColumn get manualDiscountKind => text().nullable()();
  RealColumn get manualDiscountValue => real().withDefault(const Constant(0))();
  BoolColumn get isVatable => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
