import 'package:drift/drift.dart';

/// Cache of Firestore `stores/{storeId}/coupons/{code}`.
class Coupons extends Table {
  TextColumn get code => text()();
  TextColumn get campaignId => text()();
  TextColumn get status => text().withDefault(const Constant('unused'))();
  TextColumn get assignedCustomerId => text().nullable()();
  TextColumn get usedSaleId => text().nullable()();
  DateTimeColumn get usedAt => dateTime().nullable()();
  IntColumn get usedCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {code};
}
