import '../coupons/coupon_engine.dart';

class CouponLookup {
  const CouponLookup({
    required this.coupon,
    required this.campaign,
    required this.customerUseCount,
  });

  final CouponRecord? coupon;
  final CouponCampaignRule? campaign;
  final int customerUseCount;
}

class CouponCampaignSummary {
  const CouponCampaignSummary({
    required this.rule,
    required this.unusedCount,
    required this.totalCount,
    required this.usedCount,
  });

  final CouponCampaignRule rule;
  final int unusedCount;
  final int totalCount;
  final int usedCount;
}

class PrintableCoupon {
  const PrintableCoupon({
    required this.code,
    required this.campaign,
    required this.status,
  });

  final String code;
  final CouponCampaignRule campaign;
  final String status;

  bool get canPrint => campaign.codeMode == 'shared' || status == 'unused';
}

/// Web setting `settings/receipt_coupon`: spend ≥ [minSpendSatang] → one coupon slip.
class ReceiptCouponOffer {
  const ReceiptCouponOffer({
    required this.campaign,
    required this.minSpendSatang,
    required this.membersOnly,
    required this.headerText,
  });

  final CouponCampaignRule campaign;
  final int minSpendSatang;
  final bool membersOnly;
  final String headerText;
}

abstract interface class CouponRepository {
  /// `null` when the feature is off or the campaign is missing locally.
  Future<ReceiptCouponOffer?> findReceiptCouponOffer();

  Future<CouponLookup> lookup({required String code, String? customerId});

  Future<List<CouponCampaignSummary>> listCampaigns();

  Future<List<PrintableCoupon>> listPrintable(String campaignId);

  Future<List<PrintableCoupon>> issueUniqueCoupons({
    required String campaignId,
    required int count,
  });

  /// Marks an unused issued code as void so it cannot be redeemed.
  Future<void> voidUnusedCoupon(String code);
}
