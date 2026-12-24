import '../promotions/promotion_engine.dart';
import 'coupon_code.dart';

class CouponLineInput {
  const CouponLineInput({
    required this.productId,
    required this.lineSatang,
    this.categoryId,
  });

  final String productId;
  final String? categoryId;
  final int lineSatang;
}

class CouponCampaignRule {
  const CouponCampaignRule({
    required this.id,
    required this.name,
    required this.isActive,
    required this.codeMode,
    required this.audience,
    required this.scope,
    required this.discountType,
    this.startsAt,
    this.endsAt,
    this.sharedCode,
    this.customerGroup,
    this.assignedCustomerId,
    this.productId,
    this.categoryId,
    this.amountSatang,
    this.percent,
    this.maxDiscountSatang,
    this.minSpendSatang,
    this.maxUses,
    this.maxUsesPerCustomer,
  });

  final String id;
  final String name;
  final bool isActive;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String codeMode;
  final String? sharedCode;
  final String audience;
  final String? customerGroup;
  final String? assignedCustomerId;
  final String scope;
  final String? productId;
  final String? categoryId;
  final String discountType;
  final int? amountSatang;
  final int? percent;
  final int? maxDiscountSatang;
  final int? minSpendSatang;
  final int? maxUses;
  final int? maxUsesPerCustomer;

  bool get isUnique => codeMode == 'unique';
}

class CouponRecord {
  const CouponRecord({
    required this.code,
    required this.campaignId,
    required this.status,
    required this.usedCount,
    this.assignedCustomerId,
  });

  final String code;
  final String campaignId;
  final String status;
  final int usedCount;
  final String? assignedCustomerId;
}

class CouponApplyResult {
  const CouponApplyResult({
    required this.code,
    required this.campaignId,
    required this.name,
    required this.discountSatang,
  });

  static const empty = CouponApplyResult(
    code: '',
    campaignId: '',
    name: '',
    discountSatang: 0,
  );

  final String code;
  final String campaignId;
  final String name;
  final int discountSatang;

  bool get isApplied => code.isNotEmpty && discountSatang > 0;

  double get discountBaht => satangToBaht(discountSatang);
}

class CouponValidateInput {
  const CouponValidateInput({
    required this.code,
    required this.coupon,
    required this.campaign,
    required this.now,
    required this.afterPromoSatang,
    required this.lines,
    this.customerId,
    this.customerGroup,
    this.customerUseCount = 0,
  });

  final String code;
  final CouponRecord? coupon;
  final CouponCampaignRule? campaign;
  final DateTime now;
  final int afterPromoSatang;
  final List<CouponLineInput> lines;
  final String? customerId;
  final String? customerGroup;
  final int customerUseCount;
}

String? validateCoupon(CouponValidateInput input) {
  final code = normalizeCouponCode(input.code);
  if (!isValidCouponCode(code)) {
    return 'รหัสคูปองไม่ถูกต้อง';
  }
  final customerId = input.customerId;
  if (customerId == null || customerId.isEmpty) {
    return 'ใช้คูปองได้เมื่อเลือกสมาชิกแล้วเท่านั้น';
  }
  final coupon = input.coupon;
  if (coupon == null) {
    return 'ไม่พบคูปอง $code';
  }
  final campaign = input.campaign;
  if (campaign == null) {
    return 'ไม่พบแคมเปญคูปอง';
  }
  if (!campaign.isActive) {
    return 'คูปองนี้ปิดใช้งานแล้ว';
  }
  final startsAt = campaign.startsAt;
  if (startsAt != null && input.now.isBefore(startsAt)) {
    return 'คูปองยังไม่ถึงวันเริ่มใช้';
  }
  final endsAt = campaign.endsAt;
  if (endsAt != null && input.now.isAfter(endsAt)) {
    return 'คูปองหมดอายุแล้ว';
  }
  if (coupon.status == 'void') {
    return 'คูปองนี้ถูกยกเลิกแล้ว';
  }
  if (campaign.isUnique && coupon.status == 'used') {
    return 'คูปองนี้ถูกใช้แล้ว';
  }
  final assigned = coupon.assignedCustomerId ?? campaign.assignedCustomerId;
  if (assigned != null && assigned.isNotEmpty && assigned != customerId) {
    return 'คูปองนี้ผูกกับสมาชิกคนอื่น';
  }
  if (campaign.audience == 'member') {
    final target = campaign.assignedCustomerId;
    if (target != null && target.isNotEmpty && target != customerId) {
      return 'คูปองนี้ใช้ได้เฉพาะสมาชิกที่กำหนด';
    }
  }
  if (campaign.audience == 'group') {
    final group = campaign.customerGroup;
    if (group != null &&
        group.isNotEmpty &&
        group != (input.customerGroup ?? 'general')) {
      return 'คูปองนี้ใช้ได้เฉพาะกลุ่มสมาชิกที่กำหนด';
    }
  }
  final minSpend = campaign.minSpendSatang ?? 0;
  if (minSpend > 0 && input.afterPromoSatang < minSpend) {
    return 'ยอดหลังโปรยังไม่ถึงขั้นต่ำของคูปอง';
  }
  if (!_hasMatchingLines(campaign, input.lines)) {
    return campaign.scope == 'product'
        ? 'ตะกร้าไม่มีสินค้าที่คูปองลดได้'
        : 'ตะกร้าไม่มีสินค้าในหมวดที่คูปองลดได้';
  }
  if (!campaign.isUnique) {
    final maxUses = campaign.maxUses;
    if (maxUses != null && maxUses > 0 && coupon.usedCount >= maxUses) {
      return 'คูปองนี้ใช้ครบโควตาแล้ว';
    }
    final perCustomer = campaign.maxUsesPerCustomer;
    if (perCustomer != null &&
        perCustomer > 0 &&
        input.customerUseCount >= perCustomer) {
      return 'สมาชิกนี้ใช้คูปองครบจำนวนแล้ว';
    }
  }
  if (calculateCouponDiscountSatang(
        campaign: campaign,
        afterPromoSatang: input.afterPromoSatang,
        lines: input.lines,
      ) <=
      0) {
    return 'คูปองนี้ลดยอดไม่ได้';
  }
  return null;
}

int calculateCouponDiscountSatang({
  required CouponCampaignRule campaign,
  required int afterPromoSatang,
  required List<CouponLineInput> lines,
}) {
  if (afterPromoSatang <= 0) return 0;
  final base = _discountBaseSatang(campaign, lines, afterPromoSatang);
  if (base <= 0) return 0;
  var discount = switch (campaign.discountType) {
    'percent' => ((base * (campaign.percent ?? 0)) / 100).round(),
    _ => campaign.amountSatang ?? 0,
  };
  final cap = campaign.maxDiscountSatang;
  if (campaign.discountType == 'percent' && cap != null && cap > 0) {
    discount = discount.clamp(0, cap);
  }
  return discount.clamp(0, afterPromoSatang);
}

CouponApplyResult applyCoupon({required CouponValidateInput input}) {
  final error = validateCoupon(input);
  if (error != null) {
    return CouponApplyResult.empty;
  }
  final campaign = input.campaign!;
  return CouponApplyResult(
    code: normalizeCouponCode(input.code),
    campaignId: campaign.id,
    name: campaign.name,
    discountSatang: calculateCouponDiscountSatang(
      campaign: campaign,
      afterPromoSatang: input.afterPromoSatang,
      lines: input.lines,
    ),
  );
}

bool _hasMatchingLines(
  CouponCampaignRule campaign,
  List<CouponLineInput> lines,
) {
  if (campaign.scope == 'bill') return lines.isNotEmpty;
  return lines.any((line) => _lineMatches(campaign, line));
}

int _discountBaseSatang(
  CouponCampaignRule campaign,
  List<CouponLineInput> lines,
  int afterPromoSatang,
) {
  if (campaign.scope == 'bill') return afterPromoSatang;
  final matching = lines
      .where((line) => _lineMatches(campaign, line))
      .fold<int>(0, (sum, line) => sum + line.lineSatang);
  return matching.clamp(0, afterPromoSatang);
}

bool _lineMatches(CouponCampaignRule campaign, CouponLineInput line) {
  if (campaign.scope == 'product') {
    return campaign.productId != null && campaign.productId == line.productId;
  }
  if (campaign.scope == 'category') {
    return campaign.categoryId != null &&
        campaign.categoryId == line.categoryId;
  }
  return true;
}
