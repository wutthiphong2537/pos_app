import 'package:flutter_test/flutter_test.dart';
import 'package:sales/domain/promotions/promotion_engine.dart';

void main() {
  final now = DateTime(2026, 12, 16, 12);

  const snack = PromoLineInput(
    productId: 'snack',
    categoryId: 'snacks',
    quantity: 2,
    unitPriceSatang: 1000,
  );
  const rice = PromoLineInput(
    productId: 'rice',
    categoryId: 'grocery',
    quantity: 1,
    unitPriceSatang: 20000,
  );

  test('group price applies only with matching member group', () {
    const promo = PromotionRule(
      id: 'p1',
      name: 'นักเรียนขนมลด 1 บาท',
      isActive: true,
      kind: 'group_price',
      customerGroup: 'student',
      categoryId: 'snacks',
      discountType: 'amount',
      amountSatang: 100,
    );

    final walkIn = applyPromotions(
      lines: const [snack],
      promotions: const [promo],
      now: now,
    );
    expect(walkIn.promoDiscountSatang, 0);

    final student = applyPromotions(
      lines: const [snack],
      promotions: const [promo],
      now: now,
      memberGroup: 'student',
    );
    expect(student.groupDiscountSatang, 200);
    expect(student.afterPromoSatang, 1800);
  });

  test('picks the larger group deal per line then best bill promo', () {
    const cheap = PromotionRule(
      id: 'g1',
      name: 'ลด 5%',
      isActive: true,
      kind: 'group_price',
      customerGroup: 'farmer',
      productId: 'rice',
      discountType: 'percent',
      percent: 5,
    );
    const better = PromotionRule(
      id: 'g2',
      name: 'ราคาพิเศษ',
      isActive: true,
      kind: 'group_price',
      customerGroup: 'farmer',
      productId: 'rice',
      discountType: 'specialPrice',
      specialPriceSatang: 18000,
    );
    const billSmall = PromotionRule(
      id: 'b1',
      name: 'ครบ 200 ลด 10',
      isActive: true,
      kind: 'bill_threshold',
      discountType: 'amount',
      amountSatang: 1000,
      minSpendSatang: 20000,
    );
    const billBig = PromotionRule(
      id: 'b2',
      name: 'ครบ 200 ลด 20',
      isActive: true,
      kind: 'bill_threshold',
      discountType: 'amount',
      amountSatang: 2000,
      minSpendSatang: 20000,
    );

    final result = applyPromotions(
      lines: const [rice],
      promotions: const [cheap, better, billSmall, billBig],
      now: now,
      memberGroup: 'farmer',
    );
    expect(result.groupDiscountSatang, 2000);
    expect(result.billDiscountSatang, 2000);
    expect(result.afterPromoSatang, 16000);
  });

  test('bill threshold works without a member and skips inactive dates', () {
    const bill = PromotionRule(
      id: 'b1',
      name: 'ครบ 200 ลด 10',
      isActive: true,
      kind: 'bill_threshold',
      discountType: 'amount',
      amountSatang: 1000,
      minSpendSatang: 20000,
    );
    const expired = PromotionRule(
      id: 'b2',
      name: 'หมดอายุ',
      isActive: true,
      kind: 'bill_threshold',
      discountType: 'amount',
      amountSatang: 5000,
      minSpendSatang: 1000,
      endsAt: null,
    );

    final result = applyPromotions(
      lines: const [rice],
      promotions: [
        bill,
        PromotionRule(
          id: expired.id,
          name: expired.name,
          isActive: true,
          kind: expired.kind,
          discountType: expired.discountType,
          amountSatang: expired.amountSatang,
          minSpendSatang: expired.minSpendSatang,
          endsAt: DateTime(2026, 12, 1),
        ),
      ],
      now: now,
    );
    expect(result.billDiscountSatang, 1000);
    expect(result.afterPromoSatang, 19000);
  });
}
