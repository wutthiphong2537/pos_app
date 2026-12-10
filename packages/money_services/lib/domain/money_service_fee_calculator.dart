import 'entities/money_service_fee_rule.dart';

List<MoneyServiceFeeTier> sortMoneyServiceFeeTiers(
  List<MoneyServiceFeeTier> tiers,
) {
  final copy = [...tiers];
  copy.sort((a, b) {
    final aUp = a.upToPrincipalSatang;
    final bUp = b.upToPrincipalSatang;
    if (aUp == null) return 1;
    if (bUp == null) return -1;
    return aUp.compareTo(bUp);
  });
  return copy;
}

int calculateMoneyServiceFeeSatang(
  int principalSatang,
  MoneyServiceFeeRule rule,
) {
  if (principalSatang < 0) return 0;

  var fee = 0;
  switch (rule.feeType) {
    case MoneyServiceFeeType.percent:
      fee = ((principalSatang * rule.feePercent) / 100).round();
    case MoneyServiceFeeType.tiered:
      final tiers = sortMoneyServiceFeeTiers(rule.tiers);
      MoneyServiceFeeTier? match;
      for (final tier in tiers) {
        final upTo = tier.upToPrincipalSatang;
        if (upTo == null || principalSatang <= upTo) {
          match = tier;
          break;
        }
      }
      if (match == null) {
        fee = 0;
      } else {
        final per = match.perPrincipalSatang;
        if (match.upToPrincipalSatang == null && per != null && per > 0) {
          final units = (principalSatang + per - 1) ~/ per;
          fee = (units * match.feeSatang).clamp(0, 1 << 30);
        } else {
          fee = match.feeSatang.clamp(0, 1 << 30);
        }
      }
    case MoneyServiceFeeType.fixed:
      fee = rule.feeSatang.clamp(0, 1 << 30);
  }

  fee = fee.clamp(rule.minFeeSatang, 1 << 30);
  final maxFee = rule.maxFeeSatang;
  if (maxFee != null) {
    fee = fee.clamp(0, maxFee);
  }
  return fee;
}

int parsePrincipalBahtToSatang(String input) {
  final normalized = input.trim().replaceAll(',', '');
  if (normalized.isEmpty) return 0;
  final value = double.tryParse(normalized);
  if (value == null || value < 0) return 0;
  return (value * 100).round();
}

/// Clamps [discountSatang] to [0, baseFeeSatang] and returns the net fee.
int applyMoneyServiceFeeDiscount({
  required int baseFeeSatang,
  required int discountSatang,
}) {
  final base = baseFeeSatang.clamp(0, 1 << 30);
  final discount = discountSatang.clamp(0, base);
  return base - discount;
}
