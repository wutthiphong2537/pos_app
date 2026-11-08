import 'package:products/products.dart';

import 'inventory_product_entity.dart';

class StockAlertsSnapshot {
  const StockAlertsSnapshot({
    required this.lowStock,
    required this.expired,
    required this.nearExpiry,
  });

  factory StockAlertsSnapshot.fromProducts(
    List<InventoryProductEntity> products,
  ) {
    final lowStock = products.where((product) => product.isLowStock).toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));
    final expired = products
        .where((product) => product.expiryStatus == ProductExpiryStatus.expired)
        .toList()
      ..sort(_byNearestExpiry);
    final nearExpiry = products
        .where(
          (product) => product.expiryStatus == ProductExpiryStatus.nearExpiry,
        )
        .toList()
      ..sort(_byNearestExpiry);

    return StockAlertsSnapshot(
      lowStock: lowStock,
      expired: expired,
      nearExpiry: nearExpiry,
    );
  }

  final List<InventoryProductEntity> lowStock;
  final List<InventoryProductEntity> expired;
  final List<InventoryProductEntity> nearExpiry;

  List<InventoryProductEntity> get expiryAlerts => [...expired, ...nearExpiry];

  int get totalCount => lowStock.length + expiryAlerts.length;

  bool get isEmpty => totalCount == 0;

  static int _byNearestExpiry(
    InventoryProductEntity a,
    InventoryProductEntity b,
  ) {
    final aDate = a.nearestExpiryDate;
    final bDate = b.nearestExpiryDate;
    if (aDate == null && bDate == null) {
      return a.name.compareTo(b.name);
    }
    if (aDate == null) {
      return 1;
    }
    if (bDate == null) {
      return -1;
    }
    return aDate.compareTo(bDate);
  }
}
