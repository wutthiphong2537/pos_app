import 'package:flutter_test/flutter_test.dart';
import 'package:products/domain/utils/suggest_next_product_sku.dart';

void main() {
  group('suggestNextProductSku', () {
    final be2569 = DateTime(2026, 12, 24);

    test('increments global sequence and uses current Buddhist year', () {
      final sku = suggestNextProductSku(
        ['PD66001653', '8850999123456', 'PD69004128'],
        now: be2569,
      );
      expect(sku, 'PD69004129');
    });

    test('starts at 1 when no PD SKU exists', () {
      final sku = suggestNextProductSku(
        ['8850999123456', ''],
        now: be2569,
      );
      expect(sku, 'PD69000001');
    });
  });
}