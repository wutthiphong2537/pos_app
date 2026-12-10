import 'package:drift/drift.dart';

/// Single-row cache of Firestore `stores/{storeId}/settings/money_services`.
class MoneyServiceSettings extends Table {
  TextColumn get id => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}