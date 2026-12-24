int bahtToSatang(double baht) => (baht * 100).round();

double satangToBaht(int satang) => satang / 100.0;

class PromoLineInput {
  const PromoLineInput({
    required this.productId,
    required this.quantity,
    required this.unitPriceSatang,
    this.categoryId,
  });

  final String productId;
  final String? categoryId;
  final int quantity;
  final int unitPriceSatang;

  int get lineSatang => unitPriceSatang * quantity;
}

class PromotionRule {
  const PromotionRule({
    required this.id,
    required this.name,
    required this.isActive,
    required this.kind,
    required this.discountType,
    this.startsAt,
    this.endsAt,
    this.customerGroup,
    this.productId,
    this.categoryId,
    this.amountSatang,
    this.percent,
    this.specialPriceSatang,
    this.minSpendSatang,
  });

  final String id;
  final String name;
  final bool isActive;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String kind;
  final String? customerGroup;
  final String? productId;
  final String? categoryId;
  final String discountType;
  final int? amountSatang;
  final int? percent;
  final int? specialPriceSatang;
  final int? minSpendSatang;
}

class AppliedPromotion {
  const AppliedPromotion({
    required this.id,
    required this.name,
    required this.kind,
    required this.discountSatang,
  });

  final String id;
  final String name;
  final String kind;
  final int discountSatang;

  double get discountBaht => satangToBaht(discountSatang);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'kind': kind,
    'discountSatang': discountSatang,
    'discountBaht': discountBaht,
  };
}

class PromoApplyResult {
  const PromoApplyResult({
    required this.subtotalSatang,
    required this.groupDiscountSatang,
    required this.billDiscountSatang,
    required this.applied,
  });

  static const empty = PromoApplyResult(
    subtotalSatang: 0,
    groupDiscountSatang: 0,
    billDiscountSatang: 0,
    applied: [],
  );

  final int subtotalSatang;
  final int groupDiscountSatang;
  final int billDiscountSatang;
  final List<AppliedPromotion> applied;

  int get promoDiscountSatang => groupDiscountSatang + billDiscountSatang;

  int get afterPromoSatang =>
      (subtotalSatang - promoDiscountSatang).clamp(0, subtotalSatang);

  double get subtotalBaht => satangToBaht(subtotalSatang);

  double get promoDiscountBaht => satangToBaht(promoDiscountSatang);

  double get afterPromoBaht => satangToBaht(afterPromoSatang);
}

bool _inWindow(PromotionRule rule, DateTime now) {
  if (!rule.isActive) return false;
  final startsAt = rule.startsAt;
  if (startsAt != null && now.isBefore(startsAt)) return false;
  final endsAt = rule.endsAt;
  if (endsAt != null && now.isAfter(endsAt)) return false;
  return true;
}

int _groupLineDiscount(PromotionRule rule, PromoLineInput line) {
  if (rule.kind != 'group_price') return 0;
  final productId = rule.productId;
  if (productId != null &&
      productId.isNotEmpty &&
      productId != line.productId) {
    return 0;
  }
  final categoryId = rule.categoryId;
  if (categoryId != null &&
      categoryId.isNotEmpty &&
      categoryId != line.categoryId) {
    return 0;
  }
  if ((productId == null || productId.isEmpty) &&
      (categoryId == null || categoryId.isEmpty)) {
    return 0;
  }

  final discount = switch (rule.discountType) {
    'percent' => ((line.lineSatang * (rule.percent ?? 0)) / 100).round(),
    'specialPrice' =>
      ((line.unitPriceSatang -
                  (rule.specialPriceSatang ?? line.unitPriceSatang))
              .clamp(0, line.unitPriceSatang)) *
          line.quantity,
    _ =>
      ((rule.amountSatang ?? 0).clamp(0, line.unitPriceSatang)) * line.quantity,
  };
  return discount.clamp(0, line.lineSatang);
}

int _billDiscount(PromotionRule rule, int afterGroupSatang) {
  if (rule.kind != 'bill_threshold') return 0;
  final minSpend = rule.minSpendSatang ?? 0;
  if (afterGroupSatang < minSpend || afterGroupSatang <= 0) return 0;
  final discount = switch (rule.discountType) {
    'percent' => ((afterGroupSatang * (rule.percent ?? 0)) / 100).round(),
    _ => rule.amountSatang ?? 0,
  };
  return discount.clamp(0, afterGroupSatang);
}

PromoApplyResult applyPromotions({
  required List<PromoLineInput> lines,
  required List<PromotionRule> promotions,
  required DateTime now,
  String? memberGroup,
}) {
  final subtotalSatang = lines.fold<int>(
    0,
    (sum, line) => sum + line.lineSatang,
  );
  if (lines.isEmpty || subtotalSatang <= 0) {
    return PromoApplyResult.empty;
  }

  final active = promotions.where((rule) => _inWindow(rule, now)).toList();
  final groupTotals = <String, AppliedPromotion>{};
  var groupDiscountSatang = 0;

  if (memberGroup != null) {
    for (final line in lines) {
      PromotionRule? best;
      var bestDiscount = 0;
      for (final rule in active) {
        if (rule.kind != 'group_price') continue;
        if (rule.customerGroup != memberGroup) continue;
        final discount = _groupLineDiscount(rule, line);
        if (discount > bestDiscount) {
          best = rule;
          bestDiscount = discount;
        }
      }
      if (best == null || bestDiscount <= 0) continue;
      groupDiscountSatang += bestDiscount;
      final existing = groupTotals[best.id];
      groupTotals[best.id] = AppliedPromotion(
        id: best.id,
        name: best.name,
        kind: best.kind,
        discountSatang: (existing?.discountSatang ?? 0) + bestDiscount,
      );
    }
  }

  final afterGroup = (subtotalSatang - groupDiscountSatang).clamp(
    0,
    subtotalSatang,
  );
  PromotionRule? bestBill;
  var billDiscountSatang = 0;
  for (final rule in active) {
    if (rule.kind != 'bill_threshold') continue;
    final discount = _billDiscount(rule, afterGroup);
    if (discount > billDiscountSatang) {
      bestBill = rule;
      billDiscountSatang = discount;
    }
  }

  return PromoApplyResult(
    subtotalSatang: subtotalSatang,
    groupDiscountSatang: groupDiscountSatang,
    billDiscountSatang: billDiscountSatang,
    applied: [
      ...groupTotals.values,
      if (bestBill != null && billDiscountSatang > 0)
        AppliedPromotion(
          id: bestBill.id,
          name: bestBill.name,
          kind: bestBill.kind,
          discountSatang: billDiscountSatang,
        ),
    ],
  );
}

/// Remaining satang on each line after group-price then bill-threshold promos.
List<int> afterPromoLineSatangs({
  required List<PromoLineInput> lines,
  required List<PromotionRule> promotions,
  required DateTime now,
  String? memberGroup,
}) {
  if (lines.isEmpty) return const [];
  final active = promotions.where((rule) => _inWindow(rule, now)).toList();
  final afterGroup = <int>[];
  for (final line in lines) {
    var bestDiscount = 0;
    if (memberGroup != null) {
      for (final rule in active) {
        if (rule.kind != 'group_price') continue;
        if (rule.customerGroup != memberGroup) continue;
        final discount = _groupLineDiscount(rule, line);
        if (discount > bestDiscount) {
          bestDiscount = discount;
        }
      }
    }
    afterGroup.add((line.lineSatang - bestDiscount).clamp(0, line.lineSatang));
  }

  final afterGroupTotal = afterGroup.fold<int>(0, (sum, value) => sum + value);
  var billDiscountSatang = 0;
  for (final rule in active) {
    if (rule.kind != 'bill_threshold') continue;
    final discount = _billDiscount(rule, afterGroupTotal);
    if (discount > billDiscountSatang) {
      billDiscountSatang = discount;
    }
  }
  if (billDiscountSatang <= 0 || afterGroupTotal <= 0) {
    return afterGroup;
  }

  var remaining = billDiscountSatang;
  final afterPromo = <int>[];
  for (var i = 0; i < afterGroup.length; i++) {
    final share = i == afterGroup.length - 1
        ? remaining
        : ((afterGroup[i] * billDiscountSatang) / afterGroupTotal)
              .round()
              .clamp(0, remaining);
    remaining -= share;
    afterPromo.add((afterGroup[i] - share).clamp(0, afterGroup[i]));
  }
  return afterPromo;
}
