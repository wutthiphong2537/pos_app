import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_customer_entity.dart';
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
    this.customer,
    this.pointsToRedeem = 0,
    this.manualDiscount = const ManualDiscountCheckout(),
    this.couponCode,
  });

  final List<CartItemEntity> items;
  final double amountReceived;
  final PaymentMethod paymentMethod;
  final CartCustomerEntity? customer;
  final int pointsToRedeem;
  final ManualDiscountCheckout manualDiscount;
  final String? couponCode;

  @override
  List<Object?> get props => [
    items,
    amountReceived,
    paymentMethod,
    customer,
    pointsToRedeem,
    manualDiscount.billKind,
    manualDiscount.billValue,
    manualDiscount.approvedByUid,
    couponCode,
  ];
}

final class CheckoutReset extends CheckoutEvent {
  const CheckoutReset();
}
