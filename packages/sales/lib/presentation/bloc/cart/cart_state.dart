import 'package:equatable/equatable.dart';

import '../../../domain/coupons/coupon_engine.dart';
import '../../../domain/entities/cart_customer_entity.dart';
import '../../../domain/entities/cart_item_entity.dart';
import '../../../domain/laundry/laundry_math.dart';
import '../../../domain/loyalty/loyalty_points.dart';
import '../../../domain/manual_discount/manual_discount_engine.dart';
import '../../../domain/promotions/promotion_engine.dart';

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
    this.promoResult = PromoApplyResult.empty,
    this.couponResult = CouponApplyResult.empty,
    this.manualDiscountRules = ManualDiscountRules.defaults,
    this.manualDiscountResult = ManualDiscountApplyResult.empty,
    this.billManualDiscountKind = ManualDiscountKind.none,
    this.billManualDiscountValue = 0,
    this.billManualDiscountReason,
    this.manualDiscountApprovedByUid,
    this.manualDiscountApprovedByName,
    this.laundryCards = const [],
    this.laundryEnabledProductIds = const {},
    this.pointsToRedeem = 0,
    this.loyaltyRules = LoyaltyRules.defaults,
  });

  final List<CartItemEntity> items;
  final String? feedbackMessage;
  final CartCustomerEntity? customer;
  final PromoApplyResult promoResult;
  final CouponApplyResult couponResult;
  final ManualDiscountRules manualDiscountRules;
  final ManualDiscountApplyResult manualDiscountResult;
  final ManualDiscountKind billManualDiscountKind;
  final double billManualDiscountValue;
  final String? billManualDiscountReason;
  final String? manualDiscountApprovedByUid;
  final String? manualDiscountApprovedByName;
  final List<LaundryCardView> laundryCards;
  final Set<String> laundryEnabledProductIds;

  /// Points the cashier chose; [redeem] caps them to the current bill.
  final int pointsToRedeem;
  final LoyaltyRules loyaltyRules;

  double get listSubtotal =>
      items.fold<double>(0, (sum, item) => sum + item.subtotal);

  double get promoDiscount => promoResult.promoDiscountBaht;

  double get afterPromoAmount =>
      promoResult.afterPromoBaht == 0 && items.isEmpty
      ? 0
      : (listSubtotal - promoDiscount).clamp(0, listSubtotal);

  double get couponDiscount => couponResult.discountBaht;

  double get afterCouponAmount =>
      (afterPromoAmount - couponDiscount).clamp(0, afterPromoAmount);

  double get manualDiscount => manualDiscountResult.totalBaht;

  double get totalAmount =>
      manualDiscountResult.afterManualBaht(afterCouponAmount);

  RedeemResult get redeem => calculateRedeemDiscount(
    pointsRedeemed: pointsToRedeem,
    pointsBalance: customer?.pointsBalance ?? 0,
    subtotalBaht: totalAmount,
    rules: loyaltyRules,
  );

  double get payableAmount => totalAmount - redeem.discountBaht;

  /// Whether this bill takes part in point earning.
  bool get canEarnPoints =>
      customer != null &&
      items.isNotEmpty &&
      loyaltyRules.earnEnabled &&
      loyaltyRules.earnBahtPerPoint > 0;

  /// Points the member will earn when this bill is paid.
  int get pointsToEarn {
    if (!canEarnPoints) return 0;
    final lineDiscountByProduct = {
      for (final line in manualDiscountResult.lines)
        line.productId: line.discountBaht,
    };
    return calculateBillEarnedPoints(
      lines: [
        for (final item in items)
          EarnLine(
            subtotal: item.subtotal,
            lineDiscount: lineDiscountByProduct[item.productId] ?? 0,
            earnsPoints: item.earnsPoints,
          ),
      ],
      payable: payableAmount,
      rules: loyaltyRules,
    );
  }

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  bool get exceedsManualDiscountLimit => exceedsCashierManualDiscountLimit(
    rules: manualDiscountRules,
    applied: manualDiscountResult,
  );

  ManualDiscountCheckout get checkoutManualDiscount => ManualDiscountCheckout(
    billKind: billManualDiscountKind,
    billValue: billManualDiscountValue,
    billReason: billManualDiscountReason,
    approvedByUid: manualDiscountApprovedByUid,
    approvedByName: manualDiscountApprovedByName,
  );

  CartReady copyWith({
    List<CartItemEntity>? items,
    String? feedbackMessage,
    bool clearFeedback = false,
    CartCustomerEntity? customer,
    bool clearCustomer = false,
    PromoApplyResult? promoResult,
    CouponApplyResult? couponResult,
    bool clearCoupon = false,
    ManualDiscountRules? manualDiscountRules,
    ManualDiscountApplyResult? manualDiscountResult,
    ManualDiscountKind? billManualDiscountKind,
    double? billManualDiscountValue,
    String? billManualDiscountReason,
    bool clearBillManualDiscount = false,
    String? manualDiscountApprovedByUid,
    String? manualDiscountApprovedByName,
    bool clearManualDiscountApproval = false,
    List<LaundryCardView>? laundryCards,
    Set<String>? laundryEnabledProductIds,
    int? pointsToRedeem,
    LoyaltyRules? loyaltyRules,
  }) {
    return CartReady(
      items: items ?? this.items,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      customer: clearCustomer ? null : (customer ?? this.customer),
      promoResult: promoResult ?? this.promoResult,
      couponResult: clearCoupon
          ? CouponApplyResult.empty
          : (couponResult ?? this.couponResult),
      manualDiscountRules: manualDiscountRules ?? this.manualDiscountRules,
      manualDiscountResult: manualDiscountResult ?? this.manualDiscountResult,
      billManualDiscountKind: clearBillManualDiscount
          ? ManualDiscountKind.none
          : (billManualDiscountKind ?? this.billManualDiscountKind),
      billManualDiscountValue: clearBillManualDiscount
          ? 0
          : (billManualDiscountValue ?? this.billManualDiscountValue),
      billManualDiscountReason: clearBillManualDiscount
          ? null
          : (billManualDiscountReason ?? this.billManualDiscountReason),
      manualDiscountApprovedByUid: clearManualDiscountApproval
          ? null
          : (manualDiscountApprovedByUid ?? this.manualDiscountApprovedByUid),
      manualDiscountApprovedByName: clearManualDiscountApproval
          ? null
          : (manualDiscountApprovedByName ?? this.manualDiscountApprovedByName),
      laundryCards: laundryCards ?? this.laundryCards,
      laundryEnabledProductIds:
          laundryEnabledProductIds ?? this.laundryEnabledProductIds,
      pointsToRedeem: clearCustomer
          ? 0
          : (pointsToRedeem ?? this.pointsToRedeem),
      loyaltyRules: loyaltyRules ?? this.loyaltyRules,
    );
  }

  @override
  List<Object?> get props => [
    items,
    feedbackMessage,
    customer,
    promoResult.promoDiscountSatang,
    promoResult.applied.length,
    couponResult.code,
    couponResult.discountSatang,
    manualDiscountResult.totalBaht,
    billManualDiscountKind,
    billManualDiscountValue,
    billManualDiscountReason,
    manualDiscountApprovedByUid,
    manualDiscountRules.enabled,
    laundryCards,
    laundryEnabledProductIds,
    pointsToRedeem,
    loyaltyRules.earnEnabled,
    loyaltyRules.earnBahtPerPoint,
    loyaltyRules.redeemEnabled,
    loyaltyRules.redeemBahtPerPoint,
  ];
}
