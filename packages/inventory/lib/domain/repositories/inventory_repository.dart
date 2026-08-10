import '../entities/inventory_product_entity.dart';
import '../entities/stock_adjustment_type.dart';

abstract interface class InventoryRepository {
  Stream<List<InventoryProductEntity>> watchProducts();

  Future<void> adjustStock({
    required String productId,
    required StockAdjustmentType type,
    required int value,
    String? note,
  });
}
