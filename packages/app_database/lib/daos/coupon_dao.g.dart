// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_dao.dart';

// ignore_for_file: type=lint
mixin _$CouponDaoMixin on DatabaseAccessor<AppDatabase> {
  $CouponCampaignsTable get couponCampaigns => attachedDatabase.couponCampaigns;
  $CouponsTable get coupons => attachedDatabase.coupons;
  $CouponRedemptionsTable get couponRedemptions =>
      attachedDatabase.couponRedemptions;
  $ReceiptCouponSettingsTable get receiptCouponSettings =>
      attachedDatabase.receiptCouponSettings;
  CouponDaoManager get managers => CouponDaoManager(this);
}

class CouponDaoManager {
  final _$CouponDaoMixin _db;
  CouponDaoManager(this._db);
  $$CouponCampaignsTableTableManager get couponCampaigns =>
      $$CouponCampaignsTableTableManager(
        _db.attachedDatabase,
        _db.couponCampaigns,
      );
  $$CouponsTableTableManager get coupons =>
      $$CouponsTableTableManager(_db.attachedDatabase, _db.coupons);
  $$CouponRedemptionsTableTableManager get couponRedemptions =>
      $$CouponRedemptionsTableTableManager(
        _db.attachedDatabase,
        _db.couponRedemptions,
      );
  $$ReceiptCouponSettingsTableTableManager get receiptCouponSettings =>
      $$ReceiptCouponSettingsTableTableManager(
        _db.attachedDatabase,
        _db.receiptCouponSettings,
      );
}
