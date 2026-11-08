import 'package:equatable/equatable.dart';

import '../../../domain/entities/inventory_product_entity.dart';

sealed class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => [];
}

final class InventoryStarted extends InventoryEvent {
  const InventoryStarted();
}

final class InventoryProductsReceived extends InventoryEvent {
  const InventoryProductsReceived(this.products);

  final List<InventoryProductEntity> products;

  @override
  List<Object?> get props => [products];
}

final class InventoryStreamFailed extends InventoryEvent {
  const InventoryStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class InventoryStockAdjustRequested extends InventoryEvent {
  const InventoryStockAdjustRequested({
    required this.productId,
    required this.type,
    required this.value,
    this.note,
    this.expiryDate,
    this.locationId,
  });

  final String productId;
  final String type;
  final int value;
  final String? note;
  final DateTime? expiryDate;
  final String? locationId;

  @override
  List<Object?> get props =>
      [productId, type, value, note, expiryDate, locationId];
}
