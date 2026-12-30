class LoyaltyRules {
  const LoyaltyRules({
    required this.earnEnabled,
    required this.earnBahtPerPoint,
    required this.redeemEnabled,
    required this.redeemBahtPerPoint,
  });

  final bool earnEnabled;
  final int earnBahtPerPoint;
  final bool redeemEnabled;
  final int redeemBahtPerPoint;

  static const defaults = LoyaltyRules(
    earnEnabled: true,
    earnBahtPerPoint: 25,
    redeemEnabled: true,
    redeemBahtPerPoint: 1,
  );
}

class RedeemResult {
  const RedeemResult({required this.points, required this.discountBaht});

  final int points;
  final double discountBaht;
}

int calculateEarnedPoints({
  required double netBahtAfterDiscount,
  required LoyaltyRules rules,
}) {
  if (!rules.earnEnabled || rules.earnBahtPerPoint <= 0) return 0;
  if (netBahtAfterDiscount <= 0) return 0;
  return netBahtAfterDiscount.floor() ~/ rules.earnBahtPerPoint;
}

/// Bill discounts apply to the whole ticket, so excluded products keep their
/// share of [payable] out of the earn base.
double eligibleEarnBaseBaht({
  required double payable,
  required double eligibleLineNet,
  required double totalLineNet,
}) {
  if (payable <= 0 || eligibleLineNet <= 0 || totalLineNet <= 0) return 0;
  if (eligibleLineNet >= totalLineNet) return payable;
  return payable * (eligibleLineNet / totalLineNet);
}

RedeemResult calculateRedeemDiscount({
  required int pointsRedeemed,
  required int pointsBalance,
  required double subtotalBaht,
  required LoyaltyRules rules,
}) {
  if (!rules.redeemEnabled ||
      rules.redeemBahtPerPoint <= 0 ||
      pointsBalance <= 0 ||
      subtotalBaht <= 0) {
    return const RedeemResult(points: 0, discountBaht: 0);
  }
  final maxBySubtotal = subtotalBaht.floor() ~/ rules.redeemBahtPerPoint;
  final points = pointsRedeemed.clamp(0, pointsBalance).clamp(0, maxBySubtotal);
  return RedeemResult(
    points: points,
    discountBaht: (points * rules.redeemBahtPerPoint).toDouble(),
  );
}

/// Most points usable on a bill of [subtotalBaht].
int maxRedeemablePoints({
  required int pointsBalance,
  required double subtotalBaht,
  required LoyaltyRules rules,
}) => calculateRedeemDiscount(
  pointsRedeemed: pointsBalance,
  pointsBalance: pointsBalance,
  subtotalBaht: subtotalBaht,
  rules: rules,
).points;

/// Reverse checkout delta (`earned − redeemed`) using snapshot on the sale row.
int calculateVoidPointsDelta({
  required int pointsEarned,
  required int pointsRedeemed,
}) => pointsRedeemed - pointsEarned;
