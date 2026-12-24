import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../domain/coupons/coupon_code.dart';
import '../../domain/coupons/coupon_engine.dart';
import '../../domain/repositories/coupon_repository.dart';

@LazySingleton(as: CouponRepository)
class CouponRepositoryImpl implements CouponRepository {
  CouponRepositoryImpl(this._couponDao, this._syncOutboxDao, this._syncService);

  final db.CouponDao _couponDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final SyncService _syncService;
  final Uuid _uuid = const Uuid();

  @override
  Future<CouponLookup> lookup({
    required String code,
    String? customerId,
  }) async {
    final normalized = normalizeCouponCode(code);
    final couponRow = await _couponDao.findCoupon(normalized);
    final campaignRow = couponRow == null
        ? null
        : await _couponDao.findCampaign(couponRow.campaignId);
    final useCount = customerId == null || customerId.isEmpty
        ? 0
        : await _couponDao.customerUseCount(
            code: normalized,
            customerId: customerId,
          );
    return CouponLookup(
      coupon: couponRow == null
          ? null
          : CouponRecord(
              code: couponRow.code,
              campaignId: couponRow.campaignId,
              status: couponRow.status,
              usedCount: couponRow.usedCount,
              assignedCustomerId: couponRow.assignedCustomerId,
            ),
      campaign: campaignRow == null ? null : _toRule(campaignRow),
      customerUseCount: useCount,
    );
  }

  @override
  Future<ReceiptCouponOffer?> findReceiptCouponOffer() async {
    final settings = await _couponDao.getReceiptCouponSettings();
    final campaignId = settings?.campaignId;
    if (settings == null || !settings.enabled || campaignId == null) {
      return null;
    }
    final campaign = await _couponDao.findCampaign(campaignId);
    if (campaign == null) return null;
    return ReceiptCouponOffer(
      campaign: _toRule(campaign),
      minSpendSatang: (settings.minSpend * 100).round(),
      membersOnly: settings.audience != 'all',
      headerText: settings.headerText,
    );
  }

  @override
  Future<List<CouponCampaignSummary>> listCampaigns() async {
    final campaigns = await _couponDao.listCampaigns();
    final summaries = <CouponCampaignSummary>[];
    for (final campaign in campaigns) {
      final coupons = await _couponDao.listCouponsForCampaign(campaign.id);
      final unused = coupons.where((row) => row.status == 'unused').length;
      final usedCount = coupons.fold<int>(0, (sum, row) => sum + row.usedCount);
      summaries.add(
        CouponCampaignSummary(
          rule: _toRule(campaign),
          unusedCount: unused,
          totalCount: coupons.length,
          usedCount: usedCount,
        ),
      );
    }
    return summaries;
  }

  @override
  Future<List<PrintableCoupon>> listPrintable(String campaignId) async {
    final campaign = await _couponDao.findCampaign(campaignId);
    if (campaign == null) return const [];
    final rule = _toRule(campaign);
    final coupons = await _couponDao.listCouponsForCampaign(campaignId);
    return [
      for (final row in coupons)
        if (rule.codeMode == 'shared' || row.status == 'unused')
          PrintableCoupon(code: row.code, campaign: rule, status: row.status),
    ];
  }

  @override
  Future<List<PrintableCoupon>> issueUniqueCoupons({
    required String campaignId,
    required int count,
  }) async {
    final issued = await _syncService.issueUniqueCoupons(
      campaignId: campaignId,
      count: count,
    );
    final printable = await listPrintable(campaignId);
    final issuedSet = issued.toSet();
    return [
      for (final coupon in printable)
        if (issuedSet.contains(coupon.code)) coupon,
    ];
  }

  @override
  Future<void> voidUnusedCoupon(String code) async {
    await _couponDao.voidUnused(code: code, voidedAt: DateTime.now());
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'coupon',
      entityId: code,
      payload: jsonEncode({'code': code}),
    );
    await _syncService.pushPending(const ['coupon']);
  }

  CouponCampaignRule _toRule(db.CouponCampaign row) {
    return CouponCampaignRule(
      id: row.id,
      name: row.name,
      isActive: row.isActive,
      startsAt: row.startsAt,
      endsAt: row.endsAt,
      codeMode: row.codeMode,
      sharedCode: row.sharedCode,
      audience: row.audience,
      customerGroup: row.customerGroup,
      assignedCustomerId: row.assignedCustomerId,
      scope: row.scope,
      productId: row.productId,
      categoryId: row.categoryId,
      discountType: row.discountType,
      amountSatang: row.amountSatang,
      percent: row.percent,
      maxDiscountSatang: row.maxDiscountSatang,
      minSpendSatang: row.minSpendSatang,
      maxUses: row.maxUses,
      maxUsesPerCustomer: row.maxUsesPerCustomer,
    );
  }
}
