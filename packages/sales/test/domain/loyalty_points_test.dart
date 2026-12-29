import 'package:sales/domain/loyalty/loyalty_points.dart';
import 'package:test/test.dart';

void main() {
  test('earns floor of net / earnBahtPerPoint', () {
    expect(
      calculateEarnedPoints(
        netBahtAfterDiscount: 99,
        rules: LoyaltyRules.defaults,
      ),
      3,
    );
    expect(
      calculateEarnedPoints(
        netBahtAfterDiscount: 100,
        rules: LoyaltyRules.defaults,
      ),
      4,
    );
  });

  test('redeem caps by balance and subtotal', () {
    final result = calculateRedeemDiscount(
      pointsRedeemed: 50,
      pointsBalance: 30,
      subtotalBaht: 20,
      rules: LoyaltyRules.defaults,
    );
    expect(result.points, 20);
    expect(result.discountBaht, 20);
  });

  test('disabled rules yield zero', () {
    const off = LoyaltyRules(
      earnEnabled: false,
      earnBahtPerPoint: 25,
      redeemEnabled: false,
      redeemBahtPerPoint: 1,
    );
    expect(calculateEarnedPoints(netBahtAfterDiscount: 100, rules: off), 0);
    expect(
      calculateRedeemDiscount(
        pointsRedeemed: 10,
        pointsBalance: 10,
        subtotalBaht: 100,
        rules: off,
      ).points,
      0,
    );
  });

  test('earn base keeps excluded products out of payable', () {
    expect(
      eligibleEarnBaseBaht(
        payable: 150,
        eligibleLineNet: 150,
        totalLineNet: 150,
      ),
      150,
    );
    expect(
      eligibleEarnBaseBaht(
        payable: 150,
        eligibleLineNet: 30,
        totalLineNet: 150,
      ),
      30,
    );
    expect(
      eligibleEarnBaseBaht(
        payable: 135,
        eligibleLineNet: 30,
        totalLineNet: 150,
      ),
      27,
    );
    expect(
      eligibleEarnBaseBaht(
        payable: 120,
        eligibleLineNet: 0,
        totalLineNet: 120,
      ),
      0,
    );
  });
}
