import 'package:flutter_test/flutter_test.dart';
import 'package:sales/domain/manual_discount/manual_discount_engine.dart';

void main() {
  const rules = ManualDiscountRules.defaults;

  test('amount and percent clamp to line total', () {
    expect(
      computeManualDiscountSatang(
        kind: ManualDiscountKind.amount,
        value: 30,
        baseSatang: 2000,
      ),
      2000,
    );
    expect(
      computeManualDiscountSatang(
        kind: ManualDiscountKind.percent,
        value: 10,
        baseSatang: 5000,
      ),
      500,
    );
  });

  test('line then bill discounts never exceed after-promo total', () {
    final applied = applyManualDiscounts(
      lines: const [
        ManualDiscountLineInput(
          productId: 'a',
          lineBaht: 40,
          kind: ManualDiscountKind.amount,
          value: 10,
          reason: 'ลูกค้าประจำ',
        ),
      ],
      afterPromoBaht: 35,
      billKind: ManualDiscountKind.amount,
      billValue: 50,
      billReason: 'ปรับราคา',
    );
    expect(applied.lineDiscountBaht, 10);
    expect(applied.billDiscountBaht, 25);
    expect(applied.afterManualBaht(35), 0);
  });

  test('cashier limit flags over-cap line, bill, or total', () {
    final within = applyManualDiscounts(
      lines: const [
        ManualDiscountLineInput(
          productId: 'a',
          lineBaht: 100,
          kind: ManualDiscountKind.amount,
          value: 20,
        ),
      ],
      afterPromoBaht: 100,
    );
    expect(
      exceedsCashierManualDiscountLimit(rules: rules, applied: within),
      isFalse,
    );

    final overLine = applyManualDiscounts(
      lines: const [
        ManualDiscountLineInput(
          productId: 'a',
          lineBaht: 100,
          kind: ManualDiscountKind.amount,
          value: 21,
        ),
      ],
      afterPromoBaht: 100,
    );
    expect(
      exceedsCashierManualDiscountLimit(rules: rules, applied: overLine),
      isTrue,
    );
  });
}
