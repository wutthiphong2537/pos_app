import 'package:equatable/equatable.dart';
import 'package:products/products.dart';

import '../../../domain/entities/cart_customer_entity.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

final class CartProductAdded extends CartEvent {
  const CartProductAdded(this.product);

  final ProductEntity product;

  @override
  List<Object?> get props => [product];
}

final class CartQuantityIncreased extends CartEvent {
  const CartQuantityIncreased(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class CartQuantityDecreased extends CartEvent {
  const CartQuantityDecreased(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class CartQuantitySet extends CartEvent {
  const CartQuantitySet({
    required this.productId,
    required this.quantity,
  });

  final String productId;
  final int quantity;

  @override
  List<Object?> get props => [productId, quantity];
}

final class CartFeedbackCleared extends CartEvent {
  const CartFeedbackCleared();
}

final class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

final class CartCleared extends CartEvent {
  const CartCleared();
}

final class CartCustomerSet extends CartEvent {
  const CartCustomerSet(this.customer);

  final CartCustomerEntity? customer;

  @override
  List<Object?> get props => [customer];
}
