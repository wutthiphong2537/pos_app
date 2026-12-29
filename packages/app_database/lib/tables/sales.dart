import 'package:drift/drift.dart';

class Sales extends Table {
  TextColumn get id => text()();
  RealColumn get totalAmount => real()();
  RealColumn get cashReceived => real().nullable()();
  RealColumn get changeAmount => real().nullable()();
  TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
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
  TextColumn get customerGroup => text().nullable()();
  RealColumn get promoDiscount => real().withDefault(const Constant(0))();
  TextColumn get appliedPromotionsJson =>
      text().withDefault(const Constant('[]'))();
  RealColumn get subtotalAmount => real().withDefault(const Constant(0))();
  RealColumn get lineManualDiscount => real().withDefault(const Constant(0))();
  RealColumn get billManualDiscount => real().withDefault(const Constant(0))();
  RealColumn get manualDiscount => real().withDefault(const Constant(0))();
  TextColumn get billManualDiscountReason => text().nullable()();
  TextColumn get manualDiscountApprovedByUid => text().nullable()();
  TextColumn get manualDiscountApprovedByName => text().nullable()();
  TextColumn get couponCode => text().nullable()();
  TextColumn get couponCampaignId => text().nullable()();
  TextColumn get couponName => text().nullable()();
  RealColumn get couponDiscount => real().withDefault(const Constant(0))();
  TextColumn get receiptCouponCode => text().nullable()();
  TextColumn get laundryJson => text().withDefault(const Constant('[]'))();
  TextColumn get status => text().withDefault(const Constant('completed'))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
