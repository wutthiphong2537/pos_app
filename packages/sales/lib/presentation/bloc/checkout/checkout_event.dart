import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_item_entity.dart';
import '../../../domain/entities/payment_method.dart';

sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

final class CheckoutSubmitted extends CheckoutEvent {
  const CheckoutSubmitted({
    required this.items,
    required this.amountReceived,
    required this.paymentMethod,
  });

  final List<CartItemEntity> items;
  final double amountReceived;
  final PaymentMethod paymentMethod;

  @override
  List<Object?> get props => [items, amountReceived, paymentMethod];
}

final class CheckoutReset extends CheckoutEvent {
  const CheckoutReset();
}
