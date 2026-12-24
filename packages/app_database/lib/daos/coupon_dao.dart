import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/coupon_campaigns.dart';
import '../tables/coupon_redemptions.dart';
import '../tables/coupons.dart';
import '../tables/receipt_coupon_settings.dart';

part 'coupon_dao.g.dart';

@DriftAccessor(
  tables: [CouponCampaigns, Coupons, CouponRedemptions, ReceiptCouponSettings],
)
class CouponDao extends DatabaseAccessor<AppDatabase> with _$CouponDaoMixin {
  CouponDao(super.db);

  static const receiptCouponSettingsRowId = 'receipt_coupon';

  Future<ReceiptCouponSetting?> getReceiptCouponSettings() =>
      (select(receiptCouponSettings)
            ..where((row) => row.id.equals(receiptCouponSettingsRowId)))
          .getSingleOrNull();

  Future<void> upsertReceiptCouponSettings(
    ReceiptCouponSettingsCompanion row,
  ) => into(receiptCouponSettings).insertOnConflictUpdate(row);

  Future<List<CouponCampaign>> listCampaigns() => (select(
    couponCampaigns,
  )..orderBy([(row) => OrderingTerm.asc(row.name)])).get();

  Future<CouponCampaign?> findCampaign(String id) => (select(
    couponCampaigns,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<void> upsertCampaign(CouponCampaignsCompanion row) =>
      into(couponCampaigns).insertOnConflictUpdate(row);

  Future<void> deleteMissingCampaigns(Set<String> remoteIds) async {
    final local = await listCampaigns();
    for (final row in local) {
      if (!remoteIds.contains(row.id)) {
        await (delete(
          couponCampaigns,
        )..where((item) => item.id.equals(row.id))).go();
      }
    }
  }

  Future<List<Coupon>> listCoupons() => select(coupons).get();

  Future<List<Coupon>> listCouponsForCampaign(String campaignId) => (select(
    coupons,
  )..where((row) => row.campaignId.equals(campaignId))).get();

  Future<Coupon?> findCoupon(String code) => (select(
    coupons,
  )..where((row) => row.code.equals(code))).getSingleOrNull();

  Future<void> upsertCoupon(CouponsCompanion row) =>
      into(coupons).insertOnConflictUpdate(row);

  Future<void> deleteMissingCoupons(Set<String> remoteCodes) async {
    final local = await listCoupons();
    for (final row in local) {
      if (!remoteCodes.contains(row.code) && row.syncStatus == 'synced') {
        await (delete(
          coupons,
        )..where((item) => item.code.equals(row.code))).go();
      }
    }
  }

  Future<void> markUsed({
    required String code,
    required String saleId,
    required DateTime usedAt,
    required bool unique,
  }) async {
    final current = await findCoupon(code);
    if (current == null) return;
    await (update(coupons)..where((row) => row.code.equals(code))).write(
      CouponsCompanion(
        status: Value(unique ? 'used' : current.status),
        usedSaleId: Value(saleId),
        usedAt: Value(usedAt),
        usedCount: Value(current.usedCount + 1),
        updatedAt: Value(usedAt),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> voidUnused({
    required String code,
    required DateTime voidedAt,
  }) async {
    final current = await findCoupon(code);
    if (current == null) return;
    if (current.status == 'used' || current.status == 'void') return;
    await (update(coupons)..where((row) => row.code.equals(code))).write(
      CouponsCompanion(
        status: const Value('void'),
        updatedAt: Value(voidedAt),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> restoreUse({
    required String code,
    required DateTime restoredAt,
    required bool unique,
  }) async {
    final current = await findCoupon(code);
    if (current == null) return;
    final nextCount = (current.usedCount - 1).clamp(0, 1 << 30);
    await (update(coupons)..where((row) => row.code.equals(code))).write(
      CouponsCompanion(
        status: Value(unique ? 'unused' : current.status),
        usedSaleId: const Value(null),
        usedAt: const Value(null),
        usedCount: Value(nextCount),
        updatedAt: Value(restoredAt),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> insertRedemption(CouponRedemptionsCompanion row) =>
      into(couponRedemptions).insertOnConflictUpdate(row);

  Future<void> markCouponSynced(String code) =>
      (update(coupons)..where((row) => row.code.equals(code))).write(
        const CouponsCompanion(syncStatus: Value('synced')),
      );

  Future<void> markRedemptionSynced(String id) =>
      (update(couponRedemptions)..where((row) => row.id.equals(id))).write(
        const CouponRedemptionsCompanion(syncStatus: Value('synced')),
      );

  Future<bool> hasRestoreForSale(String saleId) async {
    final rows = await redemptionsForSale(saleId);
    return rows.any((row) => row.kind == 'restore');
  }

  Future<CouponRedemption?> findRedemption(String id) => (select(
    couponRedemptions,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<CouponRedemption>> redemptionsForSale(String saleId) => (select(
    couponRedemptions,
  )..where((row) => row.saleId.equals(saleId))).get();

  Future<int> customerUseCount({
    required String code,
    required String customerId,
  }) async {
    final rows =
        await (select(couponRedemptions)..where(
              (row) =>
                  row.code.equals(code) & row.customerId.equals(customerId),
            ))
            .get();
    var count = 0;
    for (final row in rows) {
      if (row.kind == 'redeem') count += 1;
      if (row.kind == 'restore') count -= 1;
    }
    return count < 0 ? 0 : count;
  }
}
