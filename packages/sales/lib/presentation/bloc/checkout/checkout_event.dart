import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_item_entity.dart';

sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

final class CheckoutSubmitted extends CheckoutEvent {
  const CheckoutSubmitted({
    required this.items,
    required this.cashReceived,
  });

  final List<CartItemEntity> items;
  final double cashReceived;

  @override
  List<Object?> get props => [items, cashReceived];
}

final class CheckoutReset extends CheckoutEvent {
  const CheckoutReset();
}
