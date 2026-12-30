import 'package:customers/domain/entities/member_point_ledger_entity.dart';
import 'package:customers/domain/entities/member_sale_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('summarizeMemberPurchases counts paid bills and skips voided', () {
    final summary = summarizeMemberPurchases([
      MemberSaleEntity(
        id: 'sale-1',
        totalAmount: 120,
        status: 'completed',
        createdAt: DateTime(2026, 12, 30, 10),
        paymentMethod: 'cash',
        items: const [],
        couponDiscount: 10,
        promoDiscount: 5,
        pointsDiscount: 20,
      ),
      MemberSaleEntity(
        id: 'sale-2',
        totalAmount: 80,
        status: 'voided',
        createdAt: DateTime(2026, 12, 29, 10),
        paymentMethod: 'cash',
        items: const [],
      ),
    ]);

    expect(summary.paidCount, 1);
    expect(summary.voidedCount, 1);
    expect(summary.spentAmount, 120);
    expect(summary.couponBillCount, 1);
    expect(summary.promoBillCount, 1);
    expect(summary.pointsRedeemedAmount, 20);
    expect(summary.lastPaidAt, DateTime(2026, 12, 30, 10));
  });

  test('summarizeMemberPoints splits earn redeem and adjust', () {
    final summary = summarizeMemberPoints(const [
      MemberPointLedgerEntity(
        id: '1',
        delta: 4,
        reason: 'sale_earn',
        source: 'tablet',
      ),
      MemberPointLedgerEntity(
        id: '2',
        delta: -2,
        reason: 'sale_redeem',
        source: 'tablet',
      ),
      MemberPointLedgerEntity(
        id: '3',
        delta: 10,
        reason: 'opening',
        source: 'web',
      ),
    ]);

    expect(summary.earned, 4);
    expect(summary.redeemed, 2);
    expect(summary.adjusted, 10);
  });
}
