import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VatCalculator.fromInclusiveLines', () {
    test('extracts 7% VAT from an all-VAT bill', () {
      final result = VatCalculator.fromInclusiveLines(
        const [
          VatLine(amount: 100, isVatable: true),
          VatLine(amount: 7, isVatable: true),
        ],
        vatRate: 7,
      );

      expect(result.vatableAmount, 107);
      expect(result.vatAmount, 7);
      expect(result.netOfVat, 100);
      expect(result.exemptAmount, 0);
      expect(result.total, 107);
    });

    test('splits a mixed bill into vatable and exempt totals', () {
      final result = VatCalculator.fromInclusiveLines(
        const [
          VatLine(amount: 53.5, isVatable: true),
          VatLine(amount: 20, isVatable: false),
        ],
        vatRate: 7,
      );

      expect(result.vatableAmount, 53.5);
      expect(result.vatAmount, 3.5);
      expect(result.netOfVat, 50);
      expect(result.exemptAmount, 20);
      expect(result.total, 73.5);
    });

    test('returns zero VAT for an all non-VAT bill', () {
      final result = VatCalculator.fromInclusiveLines(
        const [VatLine(amount: 45, isVatable: false)],
        vatRate: 7,
      );

      expect(result.vatableAmount, 0);
      expect(result.vatAmount, 0);
      expect(result.exemptAmount, 45);
    });

    test('rounds VAT once per bill to 2 decimals', () {
      final result = VatCalculator.fromInclusiveLines(
        const [
          VatLine(amount: 10, isVatable: true),
          VatLine(amount: 10, isVatable: true),
          VatLine(amount: 10, isVatable: true),
        ],
        vatRate: 7,
      );

      // 30 * 7 / 107 = 1.9626... -> 1.96 (per-line rounding would give 1.95)
      expect(result.vatAmount, 1.96);
      expect(result.netOfVat, 28.04);
    });

    test('returns zero VAT when rate is zero', () {
      final result = VatCalculator.fromInclusiveLines(
        const [VatLine(amount: 99, isVatable: true)],
        vatRate: 0,
      );

      expect(result.vatAmount, 0);
      expect(result.vatableAmount, 99);
    });
  });
}
