import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:products/domain/usecases/get_product_usecase.dart';

import '../../../domain/coupons/coupon_code.dart';
import '../../../domain/coupons/coupon_engine.dart';
import '../../../domain/customer_group.dart';
import '../../../domain/entities/cart_item_entity.dart';
import '../../../domain/laundry/laundry_math.dart';
import '../../../domain/manual_discount/manual_discount_engine.dart';
import '../../../domain/promotions/promotion_engine.dart';
import '../../../domain/repositories/coupon_repository.dart';
import '../../../domain/repositories/customer_repository.dart';
import '../../../domain/repositories/laundry_repository.dart';
import '../../../domain/repositories/manual_discount_repository.dart';
import '../../../domain/repositories/promotion_repository.dart';
import 'cart_event.dart';
import 'cart_state.dart';

@injectable
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(
    this._promotionRepository,
    this._manualDiscountRepository,
    this._couponRepository,
    this._laundryRepository,
    this._getProductUseCase,
    this._customerRepository,
  ) : super(const CartReady()) {
    on<CartProductAdded>(_onProductAdded);
    on<CartQuantityIncreased>(_onQuantityIncreased);
    on<CartQuantityDecreased>(_onQuantityDecreased);
    on<CartQuantitySet>(_onQuantitySet);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartCleared>(_onCleared);
    on<CartFeedbackCleared>(_onFeedbackCleared);
    on<CartCustomerSet>(_onCustomerSet);
    on<CartPromosRequested>(_onPromosRequested);
    on<CartCouponApplied>(_onCouponApplied);
    on<CartCouponCleared>(_onCouponCleared);
    on<CartLineDiscountSet>(_onLineDiscountSet);
    on<CartBillDiscountSet>(_onBillDiscountSet);
    on<CartLaundryFreeSet>(_onLaundryFreeSet);
    on<CartLaundryRefreshRequested>(_onLaundryRefreshRequested);
    on<CartPointsSet>(_onPointsSet);
    on<CartLoyaltyRulesChanged>(_onLoyaltyRulesChanged);
  }

  final PromotionRepository _promotionRepository;
  final ManualDiscountRepository _manualDiscountRepository;
  final CouponRepository _couponRepository;
  final LaundryRepository _laundryRepository;
  final GetProductUseCase _getProductUseCase;
  final CustomerRepository _customerRepository;

  Future<CartReady> _priced(CartReady state) async {
    final rules = await _promotionRepository.listRules();
    final discountRules = await _manualDiscountRepository.getRules();
    final result = applyPromotions(
      lines: [
        for (final item in state.items)
          PromoLineInput(
            productId: item.productId,
            categoryId: item.categoryId,
            quantity: item.paidQuantity,
            unitPriceSatang: bahtToSatang(item.unitPrice),
          ),
      ],
      promotions: rules,
      now: DateTime.now(),
      memberGroup: state.customer == null
          ? null
          : parseCustomerGroup(state.customer!.customerGroup),
    );
    var next = state.copyWith(
      promoResult: result,
      manualDiscountRules: discountRules,
      loyaltyRules: state.customer == null
          ? null
          : await _customerRepository.getLoyaltyRules(),
    );
    if (!discountRules.enabled) {
      next = next.copyWith(
        items: [
          for (final item in next.items)
            item.copyWith(clearManualDiscount: true),
        ],
        clearBillManualDiscount: true,
        clearManualDiscountApproval: true,
      );
    }
    final afterPromo = (next.listSubtotal - result.promoDiscountBaht).clamp(
      0,
      next.listSubtotal,
    );
    next = await _revalidateCoupon(next, afterPromo.toDouble(), rules: rules);
    final afterCoupon = next.afterCouponAmount;
    final manual = applyManualDiscounts(
      lines: [
        for (final item in next.items)
          ManualDiscountLineInput(
            productId: item.productId,
            lineBaht: item.subtotal,
            kind: item.manualDiscountKind,
            value: item.manualDiscountValue,
            reason: item.manualDiscountReason,
          ),
      ],
      afterPromoBaht: afterCoupon,
      billKind: next.billManualDiscountKind,
      billValue: next.billManualDiscountValue,
      billReason: next.billManualDiscountReason,
    );
    if (exceedsCashierManualDiscountLimit(
      rules: discountRules,
      applied: manual,
    )) {
      final cleared = next.copyWith(
        items: [
          for (final item in next.items)
            item.copyWith(clearManualDiscount: true),
        ],
        clearBillManualDiscount: true,
        clearManualDiscountApproval: true,
        feedbackMessage: 'ส่วนลดเกินวงเงินที่ตั้งไว้ ระบบล้างส่วนลดแล้ว',
      );
      return _priced(cleared);
    }
    return next.copyWith(
      manualDiscountResult: manual,
      clearManualDiscountApproval: true,
    );
  }

  Future<void> _emitPriced(CartReady next, Emitter<CartState> emit) async {
    emit(_capPoints(await _priced(next)));
  }

  CartReady _capPoints(CartReady state) =>
      state.copyWith(pointsToRedeem: state.redeem.points);

  void _onPointsSet(CartPointsSet event, Emitter<CartState> emit) {
    final current = state as CartReady;
    final fresh = event.customer;
    if (fresh != null && fresh.id != current.customer?.id) return;
    emit(
      _capPoints(
        current.copyWith(
          customer: fresh,
          pointsToRedeem: event.points,
          loyaltyRules: event.rules,
          clearFeedback: true,
        ),
      ),
    );
  }

  void _onLoyaltyRulesChanged(
    CartLoyaltyRulesChanged event,
    Emitter<CartState> emit,
  ) {
    final current = state as CartReady;
    emit(_capPoints(current.copyWith(loyaltyRules: event.rules)));
  }

  Future<void> _onProductAdded(
    CartProductAdded event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final product = event.product;

    final index = current.items.indexWhere(
      (item) => item.productId == product.id,
    );
    final CartItemEntity updated;
    if (index >= 0) {
      final existing = current.items[index];
      updated = existing.copyWith(
        quantity: existing.quantity + 1,
        earnsPoints: product.earnsPoints,
      );
    } else {
      updated = CartItemEntity(
        productId: product.id,
        productName: product.name,
        barcode: product.barcode,
        unit: product.unit,
        categoryId: product.categoryId,
        unitPrice: product.price,
        quantity: 1,
        availableStock: product.stock,
        imageLocalPath: product.imageLocalPath,
        imageUrl: product.imageUrl,
        earnsPoints: product.earnsPoints,
      );
    }

    await _emitPriced(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
      emit,
    );
  }

  Future<void> _onQuantityIncreased(
    CartQuantityIncreased event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final index = current.items.indexWhere(
      (item) => item.productId == event.productId,
    );
    if (index < 0) {
      return;
    }

    final updated = current.items[index].copyWith(
      quantity: current.items[index].quantity + 1,
    );
    await _emitPriced(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
      emit,
    );
  }

  Future<void> _onQuantityDecreased(
    CartQuantityDecreased event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final index = current.items.indexWhere(
      (item) => item.productId == event.productId,
    );
    if (index < 0) {
      return;
    }

    final item = current.items[index];
    if (item.quantity <= item.laundryFreeQuantity) {
      emit(
        current.copyWith(
          feedbackMessage:
              'ลดจำนวนของรางวัลไม่ได้ เปลี่ยนสมาชิกเพื่อยกเลิกสิทธิ์',
        ),
      );
      return;
    }
    if (item.quantity <= 1) {
      await _emitPriced(
        current.copyWith(
          items: current.items
              .where((entry) => entry.productId != event.productId)
              .toList(),
          clearFeedback: true,
        ),
        emit,
      );
      return;
    }

    final updated = item.copyWith(quantity: item.quantity - 1);
    await _emitPriced(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
      emit,
    );
  }

  Future<void> _onQuantitySet(
    CartQuantitySet event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final index = current.items.indexWhere(
      (item) => item.productId == event.productId,
    );
    if (index < 0) {
      return;
    }

    final item = current.items[index];
    if (event.quantity < item.laundryFreeQuantity) {
      emit(
        current.copyWith(
          feedbackMessage:
              'ลดจำนวนของรางวัลไม่ได้ เปลี่ยนสมาชิกเพื่อยกเลิกสิทธิ์',
        ),
      );
      return;
    }
    if (event.quantity <= 0) {
      await _emitPriced(
        current.copyWith(
          items: current.items
              .where((entry) => entry.productId != event.productId)
              .toList(),
          clearFeedback: true,
        ),
        emit,
      );
      return;
    }

    final updated = item.copyWith(quantity: event.quantity);
    await _emitPriced(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
      emit,
    );
  }

  /// Newest / last-touched line stays at the top of the cart list.
  List<CartItemEntity> _withItemMovedToTop(
    List<CartItemEntity> current,
    CartItemEntity updated,
  ) {
    return [
      updated,
      ...current.where((item) => item.productId != updated.productId),
    ];
  }

  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final removing = current.items
        .where((item) => item.productId == event.productId)
        .firstOrNull;
    if (removing != null && removing.laundryFreeQuantity > 0) {
      emit(
        current.copyWith(
          feedbackMessage: 'ลบของรางวัลไม่ได้ เปลี่ยนสมาชิกเพื่อยกเลิกสิทธิ์',
        ),
      );
      return;
    }
    final items = current.items
        .where((item) => item.productId != event.productId)
        .toList();
    await _emitPriced(
      current.copyWith(items: items, clearFeedback: true),
      emit,
    );
  }

  void _onCleared(CartCleared event, Emitter<CartState> emit) {
    emit(const CartReady());
  }

  void _onFeedbackCleared(CartFeedbackCleared event, Emitter<CartState> emit) {
    final current = state as CartReady;
    if (current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedback: true));
    }
  }

  Future<void> _onCustomerSet(
    CartCustomerSet event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final clearedItems = _withoutLaundryRewards(current.items);
    if (event.customer == null) {
      await _emitPriced(
        current.copyWith(
          items: clearedItems,
          clearCustomer: true,
          laundryCards: const [],
          clearFeedback: true,
        ),
        emit,
      );
      return;
    }
    await _laundryRepository.refreshCustomer(event.customer!.id);
    final cards = await _laundryRepository.cardsForCustomer(event.customer!.id);
    final enabled = await _laundryRepository.enabledProductIds();
    // Live sync re-sends the same member; keep their chosen points and rewards.
    final sameMember = event.customer!.id == current.customer?.id;
    await _emitPriced(
      current.copyWith(
        items: sameMember
            ? _capLaundryRewards(current.items, cards)
            : clearedItems,
        customer: event.customer,
        pointsToRedeem: sameMember ? current.pointsToRedeem : 0,
        laundryCards: cards,
        laundryEnabledProductIds: enabled,
        clearFeedback: true,
      ),
      emit,
    );
  }

  /// Drops laundry stamp-card free units; lines that were only rewards go away.
  List<CartItemEntity> _withoutLaundryRewards(List<CartItemEntity> items) {
    return [
      for (final item in items)
        if (item.paidQuantity > 0)
          item.copyWith(
            quantity: item.paidQuantity,
            laundryFreeQuantity: 0,
            clearLaundryCard: true,
          ),
    ];
  }

  /// Keeps applied rewards for the same member, capped to what each refreshed
  /// card still allows (rewards * rewardQuantity).
  List<CartItemEntity> _capLaundryRewards(
    List<CartItemEntity> items,
    List<LaundryCardView> cards,
  ) {
    final next = <CartItemEntity>[];
    for (final item in items) {
      if (item.laundryFreeQuantity <= 0) {
        next.add(item);
        continue;
      }
      final card = cards
          .where((entry) => entry.productId == item.laundryCardProductId)
          .firstOrNull;
      final allowed = card == null || card.rewards <= 0
          ? 0
          : card.rewards * (card.rewardQuantity < 1 ? 1 : card.rewardQuantity);
      if (item.laundryFreeQuantity <= allowed) {
        next.add(item);
        continue;
      }
      final freeUnits = allowed;
      final quantity = item.paidQuantity + freeUnits;
      if (quantity <= 0) continue;
      next.add(
        item.copyWith(
          quantity: quantity,
          laundryFreeQuantity: freeUnits,
          clearLaundryCard: freeUnits == 0,
        ),
      );
    }
    return next;
  }

  Future<void> _onLaundryRefreshRequested(
    CartLaundryRefreshRequested event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final customer = current.customer;
    if (customer == null) return;
    await _laundryRepository.refreshCustomer(customer.id);
    final cards = await _laundryRepository.cardsForCustomer(customer.id);
    final enabled = await _laundryRepository.enabledProductIds();
    emit(
      current.copyWith(laundryCards: cards, laundryEnabledProductIds: enabled),
    );
  }

  Future<void> _onLaundryFreeSet(
    CartLaundryFreeSet event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    if (current.customer == null) {
      emit(current.copyWith(feedbackMessage: 'ใช้สิทธิ์ได้เมื่อเลือกสมาชิก'));
      return;
    }
    final card = current.laundryCards
        .where((entry) => entry.productId == event.cardProductId)
        .firstOrNull;
    if (card == null || card.rewards <= 0 && event.rewardCount > 0) {
      emit(current.copyWith(feedbackMessage: 'ยังไม่มีสิทธิ์ของบัตรนี้'));
      return;
    }
    final nextRewards = event.rewardCount.clamp(0, card.rewards);
    final freeUnits = nextRewards * card.rewardQuantity;
    final product = await _getProductUseCase(card.rewardProductId);
    if (product == null) {
      emit(current.copyWith(feedbackMessage: 'ไม่พบสินค้าหรือบริการของรางวัล'));
      return;
    }
    final items = [...current.items];
    final index = items.indexWhere(
      (item) => item.productId == card.rewardProductId,
    );
    if (index < 0) {
      if (freeUnits == 0) return;
      items.insert(
        0,
        CartItemEntity(
          productId: product.id,
          productName: product.name,
          barcode: product.barcode,
          unit: product.unit,
          categoryId: product.categoryId,
          unitPrice: product.price,
          quantity: freeUnits,
          availableStock: product.stock,
          imageLocalPath: product.imageLocalPath,
          imageUrl: product.imageUrl,
          earnsPoints: product.earnsPoints,
          laundryFreeQuantity: freeUnits,
          laundryCardProductId: card.productId,
          laundryRewardQuantity: card.rewardQuantity,
        ),
      );
    } else {
      final existing = items[index];
      final paid = existing.paidQuantity;
      final nextQuantity = paid + freeUnits;
      if (nextQuantity == 0) {
        items.removeAt(index);
      } else {
        items[index] = existing.copyWith(
          quantity: nextQuantity,
          laundryFreeQuantity: freeUnits,
          laundryCardProductId: freeUnits == 0 ? null : card.productId,
          laundryRewardQuantity: card.rewardQuantity,
          clearLaundryCard: freeUnits == 0,
        );
      }
    }
    await _emitPriced(
      current.copyWith(items: items, clearFeedback: true),
      emit,
    );
  }

  Future<void> _onPromosRequested(
    CartPromosRequested event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    await _emitPriced(current, emit);
  }

  Future<void> _onCouponApplied(
    CartCouponApplied event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    if (current.customer == null) {
      emit(
        current.copyWith(
          feedbackMessage: 'ใช้คูปองได้เมื่อเลือกสมาชิกแล้วเท่านั้น',
        ),
      );
      return;
    }
    final scanned = parseCouponScan(event.code);
    final code = normalizeCouponCode(scanned ?? event.code);
    await _emitPriced(
      current.copyWith(
        couponResult: CouponApplyResult(
          code: code,
          campaignId: '',
          name: '',
          discountSatang: 0,
        ),
        clearFeedback: true,
      ),
      emit,
    );
  }

  Future<void> _onCouponCleared(
    CartCouponCleared event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    await _emitPriced(
      current.copyWith(clearCoupon: true, clearFeedback: true),
      emit,
    );
  }

  Future<CartReady> _revalidateCoupon(
    CartReady state,
    double afterPromo, {
    required List<PromotionRule> rules,
  }) async {
    if (state.couponResult.code.isEmpty) {
      return state.copyWith(clearCoupon: true);
    }
    if (state.customer == null) {
      return state.copyWith(
        clearCoupon: true,
        feedbackMessage: 'ใช้คูปองได้เมื่อเลือกสมาชิกแล้วเท่านั้น',
      );
    }
    final lookup = await _couponRepository.lookup(
      code: state.couponResult.code,
      customerId: state.customer!.id,
    );
    final promoLines = [
      for (final item in state.items)
        PromoLineInput(
          productId: item.productId,
          categoryId: item.categoryId,
          quantity: item.paidQuantity,
          unitPriceSatang: bahtToSatang(item.unitPrice),
        ),
    ];
    final remaining = afterPromoLineSatangs(
      lines: promoLines,
      promotions: rules,
      now: DateTime.now(),
      memberGroup: parseCustomerGroup(state.customer!.customerGroup),
    );
    final lines = [
      for (var i = 0; i < state.items.length; i++)
        CouponLineInput(
          productId: state.items[i].productId,
          categoryId: state.items[i].categoryId,
          lineSatang: remaining[i],
        ),
    ];
    final input = CouponValidateInput(
      code: state.couponResult.code,
      coupon: lookup.coupon,
      campaign: lookup.campaign,
      now: DateTime.now(),
      afterPromoSatang: bahtToSatang(afterPromo),
      lines: lines,
      customerId: state.customer!.id,
      customerGroup: parseCustomerGroup(state.customer!.customerGroup),
      customerUseCount: lookup.customerUseCount,
    );
    final error = validateCoupon(input);
    if (error != null) {
      return state.copyWith(clearCoupon: true, feedbackMessage: error);
    }
    return state.copyWith(couponResult: applyCoupon(input: input));
  }

  Future<void> _onLineDiscountSet(
    CartLineDiscountSet event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final index = current.items.indexWhere(
      (item) => item.productId == event.productId,
    );
    if (index < 0) return;
    final updated = event.kind == ManualDiscountKind.none || event.value <= 0
        ? current.items[index].copyWith(clearManualDiscount: true)
        : current.items[index].copyWith(
            manualDiscountKind: event.kind,
            manualDiscountValue: event.value,
            manualDiscountReason: event.reason,
          );
    await _emitPriced(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        manualDiscountApprovedByUid: event.approvedByUid,
        manualDiscountApprovedByName: event.approvedByName,
        clearFeedback: true,
      ),
      emit,
    );
  }

  Future<void> _onBillDiscountSet(
    CartBillDiscountSet event,
    Emitter<CartState> emit,
  ) async {
    final current = state as CartReady;
    final clear = event.kind == ManualDiscountKind.none || event.value <= 0;
    await _emitPriced(
      current.copyWith(
        clearBillManualDiscount: clear,
        billManualDiscountKind: clear ? null : event.kind,
        billManualDiscountValue: clear ? null : event.value,
        billManualDiscountReason: clear ? null : event.reason,
        manualDiscountApprovedByUid: event.approvedByUid,
        manualDiscountApprovedByName: event.approvedByName,
        clearFeedback: true,
      ),
      emit,
    );
  }
}
