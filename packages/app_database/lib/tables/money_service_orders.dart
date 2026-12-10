import 'package:drift/drift.dart';

class MoneyServiceOrders extends Table {
  TextColumn get id => text()();
  TextColumn get orderNo => text()();
  IntColumn get orderSeq => integer()();
  TextColumn get type => text()();
  IntColumn get principalSatang => integer()();
  IntColumn get feeSatang => integer()();
  /// Amount subtracted from the rule-based fee (satang). Final fee is [feeSatang].
  IntColumn get feeDiscountSatang =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalSatang => integer()();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
  TextColumn get phone => text().nullable()();
  TextColumn get carrierId => text().nullable()();
  TextColumn get carrierName => text().nullable()();
  TextColumn get bankName => text().nullable()();
  TextColumn get bankAccountNumber => text().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('confirmed'))();
  TextColumn get cashierUid => text().nullable()();
  TextColumn get cashierName => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}