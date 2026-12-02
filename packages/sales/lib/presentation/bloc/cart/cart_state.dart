import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_customer_entity.dart';
import '../../../domain/entities/cart_item_entity.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

final class CartReady extends CartState {
  const CartReady({
    this.items = const [],
    this.feedbackMessage,
    this.customer,
  });

  final List<CartItemEntity> items;
  final String? feedbackMessage;
  final CartCustomerEntity? customer;

  double get totalAmount =>
      items.fold<double>(0, (sum, item) => sum + item.subtotal);

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  CartReady copyWith({
    List<CartItemEntity>? items,
    String? feedbackMessage,
    bool clearFeedback = false,
    CartCustomerEntity? customer,
    bool clearCustomer = false,
  }) {
    return CartReady(
      items: items ?? this.items,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      customer: clearCustomer ? null : (customer ?? this.customer),
    );
  }

  @override
  List<Object?> get props => [items, feedbackMessage, customer];
}
