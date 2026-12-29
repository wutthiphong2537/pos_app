import 'package:drift/drift.dart';

/// Pull-only cache of Firestore `laundry/default/members/{id}/cards/{productId}`.
class LaundryCards extends Table {
  TextColumn get customerId => text()();
  TextColumn get productId => text()();
  TextColumn get name => text()();
  IntColumn get balance => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {customerId, productId};
}
