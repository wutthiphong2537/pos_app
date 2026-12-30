import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:products/products.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/coupons/coupon_code.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/laundry/laundry_math.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/loyalty/loyalty_points.dart';
import '../../domain/repositories/laundry_repository.dart';
import '../../domain/loyalty/member_card_scan.dart';
import '../../domain/manual_discount/manual_discount_engine.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../domain/repositories/sales_display_preferences.dart';
import '../../domain/usecases/print_receipt_coupon_usecase.dart';
import '../../domain/usecases/print_receipt_usecase.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/cart/cart_event.dart';
import '../bloc/cart/cart_state.dart';
import '../bloc/checkout/checkout_bloc.dart';
import '../bloc/checkout/checkout_event.dart';
import '../bloc/checkout/checkout_state.dart';
import '../bloc/sales_catalog/sales_catalog_bloc.dart';
import '../bloc/sales_catalog/sales_catalog_event.dart';
import '../bloc/sales_catalog/sales_catalog_state.dart';
import '../widgets/barcode_key_capture.dart';
import '../widgets/calculator_dialog.dart';
import '../widgets/cart_panel.dart';
import '../widgets/cart_quantity_dialog.dart';
import '../widgets/cash_payment_dialog.dart';
import '../widgets/coupon_code_dialog.dart';
import '../widgets/customer_picker_dialog.dart';
import '../widgets/low_stock_notifications_dialog.dart';
import '../widgets/manage_quick_keys_dialog.dart';
import '../widgets/manual_discount_dialog.dart';
import '../widgets/payment_change_dialog.dart';
import '../widgets/product_grid_tile.dart';
import '../widgets/product_not_found_dialog.dart';
import '../widgets/prompt_pay_qr_dialog.dart';
import '../widgets/quick_settings_dialog.dart';
import '../widgets/redeem_points_dialog.dart';
import '../widgets/sales_toolbar.dart';

class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              GetIt.I<SalesCatalogBloc>()..add(const SalesCatalogStarted()),
        ),
        BlocProvider(create: (_) => GetIt.I<CartBloc>()),
        BlocProvider(create: (_) => GetIt.I<CheckoutBloc>()),
      ],
      child: _SalesView(
        searchController: _searchController,
        searchFocusNode: _searchFocusNode,
      ),
    );
  }
}

class _SalesView extends StatefulWidget {
  const _SalesView({
    required this.searchController,
    required this.searchFocusNode,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;

  @override
  State<_SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<_SalesView> {
  Timer? _searchDebounce;
  StreamSubscription<void>? _settingsSub;
  StreamSubscription<void>? _customersSub;
  StreamSubscription<void>? _couponsSub;
  var _showCartImages = true;

  TextEditingController get searchController => widget.searchController;
  FocusNode get searchFocusNode => widget.searchFocusNode;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDisplayPreferences());
    unawaited(GetIt.I<LaundryRepository>().recoverAbandonedHold());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CartBloc>().add(const CartPromosRequested());
    });
    _settingsSub = GetIt.I<SyncService>().settingsChangedStream.listen((_) {
      if (!mounted) return;
      context.read<CartBloc>().add(const CartPromosRequested());
      unawaited(_refreshLoyaltyRules());
    });
    _customersSub = GetIt.I<SyncService>().customersChangedStream.listen((_) {
      unawaited(_refreshCartCustomer());
    });
    _couponsSub = GetIt.I<SyncService>().couponsChangedStream.listen((_) {
      if (!mounted) return;
      context.read<CartBloc>().add(const CartPromosRequested());
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    unawaited(_settingsSub?.cancel());
    unawaited(_customersSub?.cancel());
    unawaited(_couponsSub?.cancel());
    super.dispose();
  }

  Future<void> _refreshLoyaltyRules() async {
    final rules = await GetIt.I<CustomerRepository>().getLoyaltyRules();
    if (!mounted) return;
    context.read<CartBloc>().add(CartLoyaltyRulesChanged(rules));
  }

  Future<void> _refreshCartCustomer() async {
    if (!mounted) return;
    final cartState = context.read<CartBloc>().state;
    if (cartState is! CartReady || cartState.customer == null) {
      return;
    }
    final fresh = await GetIt.I<CustomerRepository>().findActiveById(
      cartState.customer!.id,
    );
    if (!mounted) return;
    context.read<CartBloc>().add(CartCustomerSet(fresh));
  }

  Future<void> _loadDisplayPreferences() async {
    final showImages = await GetIt.I<SalesDisplayPreferences>()
        .getShowCartImages();
    if (!mounted) {
      return;
    }
    setState(() => _showCartImages = showImages);
  }

  Future<void> _setShowCartImages(bool value) async {
    setState(() => _showCartImages = value);
    await GetIt.I<SalesDisplayPreferences>().setShowCartImages(value);
  }

  Future<void> _openManageQuickKeys(BuildContext context) async {
    final catalogState = context.read<SalesCatalogBloc>().state;
    if (catalogState is! SalesCatalogReady) {
      return;
    }

    final nextOrder = await ManageQuickKeysDialog.show(
      context: context,
      products: catalogState.products,
      quickKeyOrder: catalogState.quickKeyOrder,
    );
    if (!context.mounted || nextOrder == null) {
      return;
    }
    context.read<SalesCatalogBloc>().add(
      SalesCatalogQuickKeyOrderUpdated(nextOrder),
    );
  }

  void _onSearchTextChanged(BuildContext context, String value) {
    // Debounce so a HID burst into the search field does not filter the grid
    // (and hide other in-cart tiles) on every keystroke.
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<SalesCatalogBloc>().add(SalesCatalogSearchChanged(value));
    });
  }

  void _clearSearchFilter(BuildContext context) {
    _searchDebounce?.cancel();
    searchController.clear();
    context.read<SalesCatalogBloc>().add(const SalesCatalogSearchChanged(''));
    searchFocusNode.unfocus();
  }

  Future<void> _onScanSubmitted(BuildContext context, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    try {
      final memberCode = parseMemberCardCode(trimmed);
      if (memberCode != null) {
        final customer = await GetIt.I<CustomerRepository>().findActiveByCode(
          memberCode,
        );
        if (!context.mounted) {
          return;
        }
        if (customer == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('ไม่พบสมาชิก $memberCode')));
          return;
        }
        context.read<CartBloc>().add(CartCustomerSet(customer));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'เลือกสมาชิก ${customer.name} · แต้ม ${customer.pointsBalance}',
            ),
          ),
        );
        return;
      }

      final couponCode = parseCouponScan(trimmed);
      if (couponCode != null) {
        context.read<CartBloc>().add(CartCouponApplied(couponCode));
        return;
      }

      final product = await GetIt.I<FindProductForSaleUseCase>()(trimmed);
      if (!context.mounted) {
        return;
      }

      if (product == null) {
        await ProductNotFoundDialog.show(context: context, query: trimmed);
        return;
      }

      // (3) Found → add to cart immediately.
      context.read<CartBloc>().add(CartProductAdded(product));
      if (product.hasExpiryWarning) {
        final message = product.expiryStatus == ProductExpiryStatus.expired
            ? '${product.name} — มีล็อตหมดอายุแล้วในคลัง'
            : '${product.name} — ใกล้หมดอายุ';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (context.mounted) {
        _clearSearchFilter(context);
      }
    }
  }

  double _lineDiscountCap(CartReady cart, CartItemEntity item) {
    final otherLines = cart.manualDiscountResult.lines
        .where((line) => line.productId != item.productId)
        .fold<double>(0, (sum, line) => sum + line.discountBaht);
    final remainingTotal =
        (cart.manualDiscountRules.cashierMaxTotalBaht -
                otherLines -
                cart.manualDiscountResult.billDiscountBaht)
            .clamp(0, cart.manualDiscountRules.cashierMaxTotalBaht);
    return [
      item.subtotal,
      cart.manualDiscountRules.cashierMaxLineBaht,
      remainingTotal.toDouble(),
    ].reduce((a, b) => a < b ? a : b);
  }

  double _billDiscountCap(CartReady cart, double baseBaht) {
    final remainingTotal =
        (cart.manualDiscountRules.cashierMaxTotalBaht -
                cart.manualDiscountResult.lineDiscountBaht)
            .clamp(0, cart.manualDiscountRules.cashierMaxTotalBaht);
    return [
      baseBaht,
      cart.manualDiscountRules.cashierMaxBillBaht,
      remainingTotal.toDouble(),
    ].reduce((a, b) => a < b ? a : b);
  }

  ManualDiscountApplyResult _previewManual({
    required CartReady cart,
    String? productId,
    ManualDiscountKind? lineKind,
    double? lineValue,
    String? lineReason,
    ManualDiscountKind? billKind,
    double? billValue,
    String? billReason,
  }) {
    return applyManualDiscounts(
      lines: [
        for (final item in cart.items)
          ManualDiscountLineInput(
            productId: item.productId,
            lineBaht: item.subtotal,
            kind: item.productId == productId
                ? (lineKind ?? item.manualDiscountKind)
                : item.manualDiscountKind,
            value: item.productId == productId
                ? (lineValue ?? item.manualDiscountValue)
                : item.manualDiscountValue,
            reason: item.productId == productId
                ? (lineReason ?? item.manualDiscountReason)
                : item.manualDiscountReason,
          ),
      ],
      afterPromoBaht: cart.afterCouponAmount,
      billKind: billKind ?? cart.billManualDiscountKind,
      billValue: billValue ?? cart.billManualDiscountValue,
      billReason: billReason ?? cart.billManualDiscountReason,
    );
  }

  Future<void> _onLineDiscount(
    BuildContext context,
    CartItemEntity item,
  ) async {
    final cart = context.read<CartBloc>().state as CartReady;
    if (!cart.manualDiscountRules.enabled) return;
    final maxBaht = _lineDiscountCap(cart, item);
    if (maxBaht <= 0 && item.manualDiscountKind == ManualDiscountKind.none) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('วงเงินส่วนลดของบิลนี้เต็มแล้ว')),
      );
      return;
    }
    final draft = await ManualDiscountDialog.show(
      context: context,
      title: 'ลดรายชิ้น · ${item.productName}',
      baseBaht: item.subtotal,
      maxBaht: maxBaht,
      requireReason: cart.manualDiscountRules.requireReason,
      initialKind: item.manualDiscountKind,
      initialValue: item.manualDiscountValue,
      initialReason: item.manualDiscountReason,
    );
    if (!context.mounted || draft == null) return;
    final preview = _previewManual(
      cart: cart,
      productId: item.productId,
      lineKind: draft.kind,
      lineValue: draft.value,
      lineReason: draft.reason,
    );
    final limitError = manualDiscountLimitError(
      rules: cart.manualDiscountRules,
      applied: preview,
    );
    if (limitError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(limitError)));
      return;
    }
    context.read<CartBloc>().add(
      CartLineDiscountSet(
        productId: item.productId,
        kind: draft.kind,
        value: draft.value,
        reason: draft.reason,
      ),
    );
  }

  Future<void> _onBillDiscount(BuildContext context) async {
    final cart = context.read<CartBloc>().state as CartReady;
    if (!cart.manualDiscountRules.enabled || cart.items.isEmpty) return;
    final remaining =
        cart.manualDiscountResult.afterManualBaht(cart.afterCouponAmount) +
        cart.manualDiscountResult.billDiscountBaht;
    final maxBaht = _billDiscountCap(cart, remaining);
    if (maxBaht <= 0 &&
        cart.billManualDiscountKind == ManualDiscountKind.none) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('วงเงินส่วนลดของบิลนี้เต็มแล้ว')),
      );
      return;
    }
    final draft = await ManualDiscountDialog.show(
      context: context,
      title: 'ลดท้ายบิล',
      baseBaht: remaining,
      maxBaht: maxBaht,
      requireReason: cart.manualDiscountRules.requireReason,
      initialKind: cart.billManualDiscountKind,
      initialValue: cart.billManualDiscountValue,
      initialReason: cart.billManualDiscountReason,
    );
    if (!context.mounted || draft == null) return;
    final preview = _previewManual(
      cart: cart,
      billKind: draft.kind,
      billValue: draft.value,
      billReason: draft.reason,
    );
    final limitError = manualDiscountLimitError(
      rules: cart.manualDiscountRules,
      applied: preview,
    );
    if (limitError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(limitError)));
      return;
    }
    context.read<CartBloc>().add(
      CartBillDiscountSet(
        kind: draft.kind,
        value: draft.value,
        reason: draft.reason,
      ),
    );
  }

  Future<void> _onApplyCoupon(BuildContext context) async {
    final cart = context.read<CartBloc>().state as CartReady;
    if (cart.customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ใช้คูปองได้เมื่อเลือกสมาชิกแล้วเท่านั้น'),
        ),
      );
      return;
    }
    final code = await CouponCodeDialog.show(
      context: context,
      initialCode: cart.couponResult.code,
    );
    if (!context.mounted || code == null) return;
    context.read<CartBloc>().add(CartCouponApplied(code));
  }

  Future<void> _onRedeemPoints(BuildContext context) async {
    final cart = context.read<CartBloc>().state as CartReady;
    void notify(String message) => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    final selected = cart.customer;
    if (selected == null) {
      notify('ใช้แต้มได้เมื่อเลือกสมาชิกแล้วเท่านั้น');
      return;
    }
    final repository = GetIt.I<CustomerRepository>();
    final rules = await repository.getLoyaltyRules();
    final customer = await repository.findActiveById(selected.id) ?? selected;
    if (!context.mounted) return;
    if (!rules.redeemEnabled || rules.redeemBahtPerPoint <= 0) {
      notify('ร้านปิดการใช้แต้มอยู่');
      return;
    }
    if (customer.pointsBalance <= 0) {
      notify('${customer.name} ยังไม่มีแต้มสะสม');
      return;
    }
    final maxPoints = maxRedeemablePoints(
      pointsBalance: customer.pointsBalance,
      subtotalBaht: cart.totalAmount,
      rules: rules,
    );
    if (maxPoints <= 0) {
      notify('ยอดบิลไม่พอสำหรับใช้แต้ม');
      return;
    }
    final points = await RedeemPointsDialog.show(
      context: context,
      customer: customer,
      subtotalBaht: cart.totalAmount,
      rules: rules,
      initialPoints: cart.redeem.points,
    );
    if (!context.mounted || points == null) return;
    context.read<CartBloc>().add(
      CartPointsSet(points: points, rules: rules, customer: customer),
    );
  }

  Future<void> _onCheckout(BuildContext context) async {
    final cartState = context.read<CartBloc>().state as CartReady;
    final limitError = manualDiscountLimitError(
      rules: cartState.manualDiscountRules,
      applied: cartState.manualDiscountResult,
    );
    if (limitError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(limitError)));
      return;
    }
    final customer = cartState.customer;
    var pointsToRedeem = 0;
    var payable = cartState.totalAmount;

    if (customer != null && cartState.redeem.points > 0) {
      final repository = GetIt.I<CustomerRepository>();
      final rules = await repository.getLoyaltyRules();
      final fresh = await repository.findActiveById(customer.id);
      if (!context.mounted) return;
      final redeem = calculateRedeemDiscount(
        pointsRedeemed: cartState.redeem.points,
        pointsBalance: fresh?.pointsBalance ?? customer.pointsBalance,
        subtotalBaht: cartState.totalAmount,
        rules: rules,
      );
      if (redeem.discountBaht != cartState.redeem.discountBaht) {
        context.read<CartBloc>().add(
          CartPointsSet(points: redeem.points, rules: rules, customer: fresh),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('แต้มหรือกติกาแต้มเปลี่ยนไป ตรวจสอบยอดอีกครั้ง'),
          ),
        );
        return;
      }
      pointsToRedeem = redeem.points;
      payable = cartState.totalAmount - redeem.discountBaht;
    }

    late final PaymentMethod method;
    var amountReceived = payable;
    if (payable <= 0) {
      method = PaymentMethod.cash;
    } else {
      final result = await CashPaymentDialog.show(
        context: context,
        totalAmount: payable,
      );
      if (!context.mounted || result == null) {
        return;
      }
      method = result.paymentMethod;
      amountReceived = result.amountReceived;
    }

    if (method == PaymentMethod.promptPay) {
      final promptPayId = await GetIt.I<GetPromptPayIdUseCase>()();
      if (!context.mounted) {
        return;
      }
      if (promptPayId == null || promptPayId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ตั้งค่า PromptPay ในหน้าตั้งค่าก่อน')),
        );
        return;
      }
      final confirmed = await PromptPayQrDialog.show(
        context: context,
        totalAmount: payable,
        promptPayId: promptPayId,
      );
      if (!context.mounted || !confirmed) {
        return;
      }
      amountReceived = payable;
    }

    context.read<CheckoutBloc>().add(
      CheckoutSubmitted(
        items: cartState.items,
        amountReceived: amountReceived,
        paymentMethod: method,
        customer: customer,
        pointsToRedeem: pointsToRedeem,
        manualDiscount: cartState.checkoutManualDiscount,
        couponCode: cartState.couponResult.isApplied
            ? cartState.couponResult.code
            : null,
      ),
    );
  }

  Future<void> _onUseLaundryReward(
    BuildContext context,
    LaundryCardView card,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ใช้สิทธิ์บัตรประทับตรา'),
        content: Text(
          'ยืนยันใช้สิทธิ์ 1 ครั้ง ได้ ${card.rewardLabel}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    final cart = context.read<CartBloc>().state;
    final used = cart is CartReady
        ? cart.items
              .where(
                (item) =>
                    item.laundryCardProductId == card.productId ||
                    (item.productId == card.productId &&
                        item.productId == card.rewardProductId),
              )
              .fold<int>(
                0,
                (sum, item) =>
                    sum +
                    item.laundryFreeQuantity ~/
                        (item.laundryRewardQuantity < 1
                            ? 1
                            : item.laundryRewardQuantity),
              )
        : 0;
    context.read<CartBloc>().add(
      CartLaundryFreeSet(
        cardProductId: card.productId,
        rewardCount: used + 1,
      ),
    );
  }

  Future<void> _onEditCartItem(
    BuildContext context,
    CartItemEntity item,
  ) async {
    final quantity = await CartQuantityDialog.show(
      context: context,
      item: item,
    );
    if (!context.mounted || quantity == null) {
      return;
    }

    context.read<CartBloc>().add(
      CartQuantitySet(productId: item.productId, quantity: quantity),
    );
  }

  Future<void> _onPrintReceipt(
    BuildContext context,
    CompletedSaleEntity sale,
  ) async {
    try {
      await GetIt.I<PrintReceiptUseCase>()(sale);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ส่งคำสั่งพิมพ์ใบเสร็จแล้ว')),
      );
    } on Object catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _printAfterCheckout(
    BuildContext context,
    CompletedSaleEntity sale, {
    required bool autoPrint,
    required bool hasCustomer,
  }) async {
    if (autoPrint) {
      await _onPrintReceipt(context, sale);
    }
    final outcome = await GetIt.I<PrintReceiptCouponUseCase>()(
      PrintReceiptCouponParams(
        saleId: sale.saleId,
        totalAmount: sale.totalAmount,
        hasCustomer: hasCustomer,
      ),
    );
    if (!context.mounted) {
      return;
    }
    final message = switch (outcome) {
      ReceiptCouponPrinted(:final code) => 'พิมพ์คูปองท้ายใบเสร็จแล้ว ($code)',
      ReceiptCouponSkipped(:final message) => message,
      ReceiptCouponNotEligible() => null,
    };
    if (message == null) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: outcome is ReceiptCouponSkipped
            ? AppColors.warningDark
            : null,
      ),
    );
  }

  String _categoryLabel(SalesCatalogState state) {
    if (state is! SalesCatalogReady || state.selectedCategoryId == null) {
      return 'ทั้งหมด';
    }

    final match = state.categories.where(
      (category) => category.id == state.selectedCategoryId,
    );
    return match.isEmpty ? 'ทั้งหมด' : match.first.name;
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyF):
            const _FocusSearchIntent(),
      },
      child: Actions(
        actions: {
          _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
            onInvoke: (_) {
              searchFocusNode.requestFocus();
              return null;
            },
          ),
        },
        child: BarcodeKeyCapture(
          onScan: (value) => _onScanSubmitted(context, value),
          child: MultiBlocListener(
            listeners: [
              const BlocListener<CartBloc, CartState>(
                listenWhen: _cartFeedbackListenWhen,
                listener: _onCartFeedback,
              ),
              BlocListener<CheckoutBloc, CheckoutState>(
                listener: (context, state) async {
                  if (state is CheckoutSuccess) {
                    final sale = state.sale;
                    final autoPrint = state.autoPrint;
                    final hasCustomer = state.hasCustomer;
                    context.read<CartBloc>().add(const CartCleared());
                    context.read<CheckoutBloc>().add(const CheckoutReset());
                    if (!context.mounted) {
                      return;
                    }
                    unawaited(
                      _printAfterCheckout(
                        context,
                        sale,
                        autoPrint: autoPrint,
                        hasCustomer: hasCustomer,
                      ),
                    );
                    await PaymentChangeDialog.show(
                      context: context,
                      sale: sale,
                      onPrintReceipt: () => _onPrintReceipt(context, sale),
                    );
                    if (context.mounted) {
                      searchFocusNode.unfocus();
                    }
                  } else if (state is CheckoutFailure) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(state.message)));
                    context.read<CheckoutBloc>().add(const CheckoutReset());
                  }
                },
              ),
            ],
            child: Scaffold(
              backgroundColor: PastelColors.page,
              body: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.md.w,
                            12.h,
                            AppSpacing.md.w,
                            12.h,
                          ),
                          child:
                              BlocBuilder<SalesCatalogBloc, SalesCatalogState>(
                                builder: (context, catalogState) {
                                  final categories =
                                      catalogState is SalesCatalogReady
                                      ? catalogState.categories
                                      : const <CategoryEntity>[];
                                  final lowStock =
                                      catalogState is SalesCatalogReady
                                      ? catalogState.lowStockProducts
                                      : const <ProductEntity>[];

                                  return SalesToolbar(
                                    searchController: searchController,
                                    searchFocusNode: searchFocusNode,
                                    categories: categories,
                                    selectedCategoryId:
                                        catalogState is SalesCatalogReady
                                        ? catalogState.selectedCategoryId
                                        : null,
                                    selectedCategoryLabel: _categoryLabel(
                                      catalogState,
                                    ),
                                    lowStockCount: lowStock.length,
                                    onSearchChanged: (value) =>
                                        _onSearchTextChanged(context, value),
                                    onSearchSubmitted: (value) =>
                                        _onScanSubmitted(context, value),
                                    onCategorySelected: (categoryId) =>
                                        context.read<SalesCatalogBloc>().add(
                                          SalesCatalogCategoryChanged(
                                            categoryId,
                                          ),
                                        ),
                                    onTunePressed: () async {
                                      await QuickSettingsDialog.show(
                                        context: context,
                                        showCartImages: _showCartImages,
                                        onShowCartImagesChanged:
                                            _setShowCartImages,
                                      );
                                    },
                                    onQuickKeysPressed: () => unawaited(
                                      _openManageQuickKeys(context),
                                    ),
                                    onNotificationsPressed: () =>
                                        LowStockNotificationsDialog.show(
                                          context: context,
                                          products: lowStock,
                                        ),
                                    onCalculatorPressed: () =>
                                        CalculatorDialog.show(context: context),
                                  );
                                },
                              ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md.w,
                            ),
                            child: _ProductGrid(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 310.w,
                    child: BlocBuilder<CartBloc, CartState>(
                      builder: (context, cartState) {
                        final cart = cartState as CartReady;
                        final isLoading = context.select<CheckoutBloc, bool>(
                          (bloc) => bloc.state is CheckoutLoading,
                        );

                        return CartPanel(
                          items: cart.items,
                          totalAmount: cart.payableAmount,
                          pointsRedeemed: cart.redeem.points,
                          pointsDiscount: cart.redeem.discountBaht,
                          pointsToEarn: cart.canEarnPoints
                              ? cart.pointsToEarn
                              : null,
                          listSubtotal: cart.listSubtotal,
                          promoDiscount: cart.promoDiscount,
                          couponDiscount: cart.couponDiscount,
                          couponName: cart.couponResult.isApplied
                              ? cart.couponResult.name
                              : null,
                          couponCode: cart.couponResult.isApplied
                              ? cart.couponResult.code
                              : null,
                          appliedPromotions: cart.promoResult.applied,
                          manualDiscount: cart.manualDiscount,
                          lineManualDiscount:
                              cart.manualDiscountResult.lineDiscountBaht,
                          billManualDiscount:
                              cart.manualDiscountResult.billDiscountBaht,
                          manualDiscountEnabled:
                              cart.manualDiscountRules.enabled,
                          lineDiscountByProductId: {
                            for (final line in cart.manualDiscountResult.lines)
                              line.productId: line.discountBaht,
                          },
                          customer: cart.customer,
                          laundryCards: cart.laundryCards,
                          onUseLaundryReward: (item) =>
                              unawaited(_onUseLaundryReward(context, item)),
                          isCheckoutLoading: isLoading,
                          showImages: _showCartImages,
                          onShowImagesChanged: _setShowCartImages,
                          onRemove: (productId) => context.read<CartBloc>().add(
                            CartItemRemoved(productId),
                          ),
                          onIncrease: (productId) => context
                              .read<CartBloc>()
                              .add(CartQuantityIncreased(productId)),
                          onDecrease: (productId) => context
                              .read<CartBloc>()
                              .add(CartQuantityDecreased(productId)),
                          onEdit: (item) => _onEditCartItem(context, item),
                          onLineDiscount: (item) =>
                              unawaited(_onLineDiscount(context, item)),
                          onBillDiscount: () =>
                              unawaited(_onBillDiscount(context)),
                          onApplyCoupon: () =>
                              unawaited(_onApplyCoupon(context)),
                          onClearCoupon: () => context.read<CartBloc>().add(
                            const CartCouponCleared(),
                          ),
                          onRedeemPoints: () =>
                              unawaited(_onRedeemPoints(context)),
                          onClearPoints: () => context.read<CartBloc>().add(
                            CartPointsSet(points: 0, rules: cart.loyaltyRules),
                          ),
                          onPay: () => _onCheckout(context),
                          onSelectCustomer: () async {
                            final selected = await CustomerPickerDialog.show(
                              context,
                            );
                            if (!context.mounted || selected == null) {
                              return;
                            }
                            context.read<CartBloc>().add(
                              CartCustomerSet(selected),
                            );
                          },
                          onClearCustomer: () => context.read<CartBloc>().add(
                            const CartCustomerSet(null),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

bool _cartFeedbackListenWhen(CartState previous, CartState current) {
  return current is CartReady &&
      current.feedbackMessage != null &&
      (previous is! CartReady ||
          previous.feedbackMessage != current.feedbackMessage);
}

void _onCartFeedback(BuildContext context, CartState state) {
  final cart = state as CartReady;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(cart.feedbackMessage!)));
  context.read<CartBloc>().add(const CartFeedbackCleared());
}

class _ProductGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesCatalogBloc, SalesCatalogState>(
      builder: (context, catalogState) {
        return BlocBuilder<CartBloc, CartState>(
          builder: (context, cartState) {
            final cart = cartState as CartReady;
            final quantities = _cartQuantities(cart);

            if (catalogState is SalesCatalogFailure) {
              return Center(child: Text(catalogState.message));
            }

            if (catalogState is SalesCatalogInitial) {
              return Skeletonizer(
                enabled: true,
                child: GridView.builder(
                  padding: EdgeInsets.only(bottom: AppSpacing.md.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: AppSpacing.sm.w,
                    mainAxisSpacing: AppSpacing.sm.h,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: 14,
                  itemBuilder: (context, index) => ProductGridTile(
                    product: ProductGridTile.skeletonPlaceholder,
                    isLoading: true,
                  ),
                ),
              );
            }

            final products = (catalogState as SalesCatalogReady)
                .filteredProducts(pinnedIds: quantities.keys.toSet());

            if (products.isEmpty) {
              return Center(
                child: Text(
                  'ไม่พบสินค้า',
                  style: AppTypography.bodyM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              );
            }

            return GridView.builder(
              padding: EdgeInsets.only(top: 2.h, bottom: AppSpacing.md.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: 0.74,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                final qty = quantities[product.id] ?? 0;

                return ProductGridTile(
                  product: product,
                  cartQuantity: qty,
                  onTap: () =>
                      context.read<CartBloc>().add(CartProductAdded(product)),
                  onRemoveFromCart: qty > 0
                      ? () => context.read<CartBloc>().add(
                          CartItemRemoved(product.id),
                        )
                      : null,
                );
              },
            );
          },
        );
      },
    );
  }

  Map<String, int> _cartQuantities(CartReady cart) {
    return {for (final item in cart.items) item.productId: item.quantity};
  }
}
