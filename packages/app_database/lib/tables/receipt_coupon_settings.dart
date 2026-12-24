import 'package:drift/drift.dart';

/// Single-row cache of Firestore `stores/{storeId}/settings/receipt_coupon`
/// (web writes, tablet pull-only).
class ReceiptCouponSettings extends Table {
  TextColumn get id => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  TextColumn get campaignId => text().nullable()();
  RealColumn get minSpend => real().withDefault(const Constant(300))();
  TextColumn get audience => text().withDefault(const Constant('members'))();
  TextColumn get headerText => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
