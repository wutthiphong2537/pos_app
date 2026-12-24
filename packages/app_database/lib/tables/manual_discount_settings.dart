import 'package:drift/drift.dart';

/// Single-row cache of Firestore `stores/{storeId}/settings/manual_discount`.
class ManualDiscountSettings extends Table {
  TextColumn get id => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  BoolColumn get requireReason => boolean().withDefault(const Constant(true))();
  RealColumn get cashierMaxLine => real().withDefault(const Constant(20))();
  RealColumn get cashierMaxBill => real().withDefault(const Constant(50))();
  RealColumn get cashierMaxTotal => real().withDefault(const Constant(50))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
