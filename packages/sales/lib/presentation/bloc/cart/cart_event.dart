import 'package:equatable/equatable.dart';
import 'package:products/products.dart';

import '../../../domain/entities/cart_customer_entity.dart';
import '../../../domain/loyalty/loyalty_points.dart';
import '../../../domain/manual_discount/manual_discount_engine.dart';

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
  const CartQuantitySet({required this.productId, required this.quantity});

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

final class CartLaundryFreeSet extends CartEvent {
  const CartLaundryFreeSet({
    required this.cardProductId,
    required this.rewardCount,
  });

  final String cardProductId;
  final int rewardCount;

  @override
  List<Object?> get props => [cardProductId, rewardCount];
}

final class CartLaundryRefreshRequested extends CartEvent {
  const CartLaundryRefreshRequested();
}

final class CartCustomerSet extends CartEvent {
  const CartCustomerSet(this.customer);

  final CartCustomerEntity? customer;

  @override
  List<Object?> get props => [customer];
}

final class CartPromosRequested extends CartEvent {
  const CartPromosRequested();
}

final class CartCouponApplied extends CartEvent {
  const CartCouponApplied(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class CartCouponCleared extends CartEvent {
  const CartCouponCleared();
}

final class CartPointsSet extends CartEvent {
  const CartPointsSet({
    required this.points,
    required this.rules,
    this.customer,
  });

  final int points;
  final LoyaltyRules rules;

  /// Fresh copy of the selected member, used for the latest balance.
  final CartCustomerEntity? customer;

  @override
  List<Object?> get props => [points, rules, customer];
}

final class CartLoyaltyRulesChanged extends CartEvent {
  const CartLoyaltyRulesChanged(this.rules);

  final LoyaltyRules rules;

  @override
  List<Object?> get props => [rules];
}

final class CartLineDiscountSet extends CartEvent {
  const CartLineDiscountSet({
    required this.productId,
    required this.kind,
    required this.value,
    this.reason,
    this.approvedByUid,
    this.approvedByName,
  });

  final String productId;
  final ManualDiscountKind kind;
  final double value;
  final String? reason;
  final String? approvedByUid;
  final String? approvedByName;

  @override
  List<Object?> get props => [
    productId,
    kind,
    value,
    reason,
    approvedByUid,
    approvedByName,
  ];
}

final class CartBillDiscountSet extends CartEvent {
  const CartBillDiscountSet({
    required this.kind,
    required this.value,
    this.reason,
    this.approvedByUid,
    this.approvedByName,
  });

  final ManualDiscountKind kind;
  final double value;
  final String? reason;
  final String? approvedByUid;
  final String? approvedByName;

  @override
  List<Object?> get props => [
    kind,
    value,
    reason,
    approvedByUid,
    approvedByName,
  ];
}
