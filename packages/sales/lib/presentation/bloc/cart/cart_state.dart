import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_item_entity.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

final class CartReady extends CartState {
  const CartReady({this.items = const [], this.feedbackMessage});

  final List<CartItemEntity> items;
  final String? feedbackMessage;

  double get totalAmount =>
      items.fold<double>(0, (sum, item) => sum + item.subtotal);

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  CartReady copyWith({
    List<CartItemEntity>? items,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return CartReady(
      items: items ?? this.items,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [items, feedbackMessage];
}
