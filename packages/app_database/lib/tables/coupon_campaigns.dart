import 'package:drift/drift.dart';

/// Cache of Firestore `stores/{storeId}/coupon_campaigns/{id}` (tablet pull-only).
class CouponCampaigns extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get startsAt => dateTime().nullable()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  TextColumn get codeMode => text()();
  TextColumn get sharedCode => text().nullable()();
  TextColumn get audience => text()();
  TextColumn get customerGroup => text().nullable()();
  TextColumn get assignedCustomerId => text().nullable()();
  TextColumn get scope => text()();
  TextColumn get productId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get discountType => text()();
  IntColumn get amountSatang => integer().nullable()();
  IntColumn get percent => integer().nullable()();
  IntColumn get maxDiscountSatang => integer().nullable()();
  IntColumn get minSpendSatang => integer().nullable()();
  IntColumn get maxUses => integer().nullable()();
  IntColumn get maxUsesPerCustomer => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
