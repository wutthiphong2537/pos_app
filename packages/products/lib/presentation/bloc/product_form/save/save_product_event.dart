import 'package:equatable/equatable.dart';

import '../../../../domain/entities/product_entity.dart';

sealed class SaveProductEvent extends Equatable {
  const SaveProductEvent();

  @override
  List<Object?> get props => [];
}

final class SaveProductSubmitted extends SaveProductEvent {
  const SaveProductSubmitted(
    this.product, {
    this.pendingImagePath,
    this.removeImage = false,
  });

  final ProductEntity product;
  final String? pendingImagePath;
  final bool removeImage;

  @override
  List<Object?> get props => [product, pendingImagePath, removeImage];
}

final class DeactivateProductSubmitted extends SaveProductEvent {
  const DeactivateProductSubmitted(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}
