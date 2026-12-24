import 'package:drift/drift.dart';

/// Cache of Firestore `stores/{storeId}/promotions/{id}` (tablet pull-only).
class Promotions extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get startsAt => dateTime().nullable()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  TextColumn get kind => text()();
  TextColumn get customerGroup => text().nullable()();
  TextColumn get productId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get discountType => text()();
  IntColumn get amountSatang => integer().nullable()();
  IntColumn get percent => integer().nullable()();
  IntColumn get specialPriceSatang => integer().nullable()();
  IntColumn get minSpendSatang => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
