import 'package:equatable/equatable.dart';

import '../../../domain/entities/inventory_product_entity.dart';

sealed class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

final class InventoryInitial extends InventoryState {
  const InventoryInitial();
}

final class InventoryReady extends InventoryState {
  const InventoryReady({
    required this.products,
    this.adjustingProductId,
    this.message,
  });

  final List<InventoryProductEntity> products;
  final String? adjustingProductId;
  final String? message;

  InventoryReady copyWith({
    List<InventoryProductEntity>? products,
    String? adjustingProductId,
    String? message,
    bool clearAdjusting = false,
    bool clearMessage = false,
  }) {
    return InventoryReady(
      products: products ?? this.products,
      adjustingProductId:
          clearAdjusting ? null : adjustingProductId ?? this.adjustingProductId,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [products, adjustingProductId, message];
}

final class InventoryFailure extends InventoryState {
  const InventoryFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
