import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/domain/entities/inventory_product_entity.dart';
import 'package:inventory/domain/entities/stock_alerts_snapshot.dart';
import 'package:products/products.dart';

InventoryProductEntity _product({
  required String id,
  required int stock,
  ProductExpiryStatus expiryStatus = ProductExpiryStatus.none,
  DateTime? nearestExpiryDate,
}) {
  return InventoryProductEntity(
    id: id,
    name: id,
    barcode: id,
    stock: stock,
    minStock: 5,
    tracksExpiry: expiryStatus != ProductExpiryStatus.none,
    nearestExpiryDate: nearestExpiryDate,
    expiryStatus: expiryStatus,
  );
}

void main() {
  test('groups low stock, expired, and near-expiry products', () {
    final now = DateTime(2026, 8, 14);
    final snapshot = StockAlertsSnapshot.fromProducts([
      _product(id: 'ok', stock: 20),
      _product(id: 'low', stock: 3),
      _product(id: 'empty', stock: 0),
      _product(
        id: 'expired',
        stock: 8,
        expiryStatus: ProductExpiryStatus.expired,
        nearestExpiryDate: now.subtract(const Duration(days: 1)),
      ),
      _product(
        id: 'near',
        stock: 8,
        expiryStatus: ProductExpiryStatus.nearExpiry,
        nearestExpiryDate: now.add(const Duration(days: 3)),
      ),
    ]);

    expect(snapshot.lowStock.map((p) => p.id), ['empty', 'low']);
    expect(snapshot.expired.map((p) => p.id), ['expired']);
    expect(snapshot.nearExpiry.map((p) => p.id), ['near']);
    expect(snapshot.expiryAlerts.map((p) => p.id), ['expired', 'near']);
    expect(snapshot.totalCount, 4);
  });
}
