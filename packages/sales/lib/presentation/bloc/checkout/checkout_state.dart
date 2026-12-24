import 'package:equatable/equatable.dart';

import '../../../domain/entities/cart_item_entity.dart';

sealed class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

final class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

final class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

final class CheckoutSuccess extends CheckoutState {
  const CheckoutSuccess(
    this.sale, {
    this.autoPrint = false,
    this.hasCustomer = false,
  });

  final CompletedSaleEntity sale;
  final bool autoPrint;
  final bool hasCustomer;

  @override
  List<Object?> get props => [sale, autoPrint, hasCustomer];
}

final class CheckoutFailure extends CheckoutState {
  const CheckoutFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
