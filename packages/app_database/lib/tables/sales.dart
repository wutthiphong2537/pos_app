import 'package:drift/drift.dart';

class Sales extends Table {
  TextColumn get id => text()();
  RealColumn get totalAmount => real()();
  RealColumn get cashReceived => real().nullable()();
  RealColumn get changeAmount => real().nullable()();
  TextColumn get paymentMethod =>
      text().withDefault(const Constant('cash'))();
  RealColumn get vatRate => real().nullable()();
  RealColumn get vatableAmount => real().withDefault(const Constant(0))();
  RealColumn get vatAmount => real().withDefault(const Constant(0))();
  RealColumn get exemptAmount => real().withDefault(const Constant(0))();
  TextColumn get receiptNo => text().nullable()();
  IntColumn get receiptSeq => integer().nullable()();
  TextColumn get customerId => text().nullable()();
  TextColumn get customerCode => text().nullable()();
  TextColumn get customerName => text().nullable()();
  IntColumn get pointsRedeemed => integer().withDefault(const Constant(0))();
  IntColumn get pointsEarned => integer().withDefault(const Constant(0))();
  RealColumn get pointsDiscount => real().withDefault(const Constant(0))();
  IntColumn get earnBahtPerPoint => integer().nullable()();
  IntColumn get redeemBahtPerPoint => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('completed'))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
