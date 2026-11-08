import 'package:injectable/injectable.dart';

import '../entities/inventory_product_entity.dart';
import '../entities/stock_adjustment_type.dart';
import '../repositories/inventory_repository.dart';

@injectable
class WatchInventoryProductsUseCase {
  WatchInventoryProductsUseCase(this._repository);

  final InventoryRepository _repository;

  Stream<List<InventoryProductEntity>> call() => _repository.watchProducts();
}

class AdjustStockParams {
  const AdjustStockParams({
    required this.productId,
    required this.type,
    required this.value,
    this.note,
    this.expiryDate,
    this.locationId,
  });

  final String productId;
  final StockAdjustmentType type;
  final int value;
  final String? note;
  final DateTime? expiryDate;
  final String? locationId;
}

@injectable
class AdjustStockUseCase {
  AdjustStockUseCase(this._repository);

  final InventoryRepository _repository;

  Future<void> call(AdjustStockParams params) => _repository.adjustStock(
        productId: params.productId,
        type: params.type,
        value: params.value,
        note: params.note,
        expiryDate: params.expiryDate,
        locationId: params.locationId,
      );
}
