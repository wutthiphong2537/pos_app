import 'package:drift/drift.dart';

/// Local coupon redeem/restore history, pushed to Firestore.
class CouponRedemptions extends Table {
  TextColumn get id => text()();
  TextColumn get campaignId => text()();
  TextColumn get code => text()();
  TextColumn get customerId => text()();
  TextColumn get saleId => text()();
  IntColumn get discountSatang => integer()();
  TextColumn get kind => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
