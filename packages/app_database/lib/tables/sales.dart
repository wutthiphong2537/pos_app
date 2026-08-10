import 'package:drift/drift.dart';

class Sales extends Table {
  TextColumn get id => text()();
  RealColumn get totalAmount => real()();
  RealColumn get cashReceived => real().nullable()();
  RealColumn get changeAmount => real().nullable()();
  TextColumn get status => text().withDefault(const Constant('completed'))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
