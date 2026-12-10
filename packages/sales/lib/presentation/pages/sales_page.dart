import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:products/products.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/loyalty/loyalty_points.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../domain/repositories/sales_display_preferences.dart';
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
import '../widgets/confirm_payment_dialog.dart';
import '../widgets/customer_picker_dialog.dart';
import '../widgets/low_stock_notifications_dialog.dart';
import '../widgets/manage_quick_keys_dialog.dart';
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
  var _showCartImages = true;

  TextEditingController get searchController => widget.searchController;
  FocusNode get searchFocusNode => widget.searchFocusNode;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDisplayPreferences());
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

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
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

  Future<void> _onCheckout(BuildContext context, PaymentMethod method) async {
    final cartState = context.read<CartBloc>().state as CartReady;
    final subtotal = cartState.totalAmount;
    final customer = cartState.customer;
    var pointsToRedeem = 0;
    var payable = subtotal;

    if (customer != null) {
      final rules = await GetIt.I<CustomerRepository>().getLoyaltyRules();
      if (!context.mounted) return;
      final redeemed = await RedeemPointsDialog.show(
        context: context,
        customer: customer,
        subtotalBaht: subtotal,
        rules: rules,
      );
      if (!context.mounted || redeemed == null) return;
      pointsToRedeem = redeemed;
      final preview = calculateRedeemDiscount(
        pointsRedeemed: pointsToRedeem,
        pointsBalance: customer.pointsBalance,
        subtotalBaht: subtotal,
        rules: rules,
      );
      payable = subtotal - preview.discountBaht;
    }

    double? amountReceived;

    switch (method) {
      case PaymentMethod.cash:
        amountReceived = await CashPaymentDialog.show(
          context: context,
          totalAmount: payable,
        );
      case PaymentMethod.transfer:
      case PaymentMethod.card:
        final confirmed = await ConfirmPaymentDialog.show(
          context: context,
          title: method.label,
          totalAmount: payable,
        );
        if (confirmed) {
          amountReceived = payable;
        }
      case PaymentMethod.promptPay:
        final promptPayId = await GetIt.I<GetPromptPayIdUseCase>()();
        if (!context.mounted) {
          return;
        }
        if (promptPayId == null || promptPayId.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ตั้งค่า PromptPay ในหน้าตั้งค่าก่อน'),
            ),
          );
          return;
        }
        final confirmed = await PromptPayQrDialog.show(
          context: context,
          totalAmount: payable,
          promptPayId: promptPayId,
        );
        if (confirmed) {
          amountReceived = payable;
        }
    }

    if (!context.mounted || amountReceived == null) {
      return;
    }

    context.read<CheckoutBloc>().add(
      CheckoutSubmitted(
        items: cartState.items,
        amountReceived: amountReceived,
        paymentMethod: method,
        customer: customer,
        pointsToRedeem: pointsToRedeem,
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
                    context.read<CartBloc>().add(const CartCleared());
                    context.read<CheckoutBloc>().add(const CheckoutReset());
                    if (!context.mounted) {
                      return;
                    }
                    if (autoPrint) {
                      unawaited(_onPrintReceipt(context, sale));
                    }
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
              backgroundColor: AppColors.background,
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
                            AppSpacing.md.h,
                            AppSpacing.md.w,
                            AppSpacing.sm.h,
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
                    width: 300.w,
                    child: BlocBuilder<CartBloc, CartState>(
                      builder: (context, cartState) {
                        final cart = cartState as CartReady;
                        final isLoading = context.select<CheckoutBloc, bool>(
                          (bloc) => bloc.state is CheckoutLoading,
                        );

                        return CartPanel(
                          items: cart.items,
                          totalAmount: cart.totalAmount,
                          customer: cart.customer,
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
                          onPay: (method) => _onCheckout(context, method),
                          onSelectCustomer: () async {
                            final selected =
                                await CustomerPickerDialog.show(context);
                            if (!context.mounted || selected == null) {
                              return;
                            }
                            context
                                .read<CartBloc>()
                                .add(CartCustomerSet(selected));
                          },
                          onClearCustomer: () => context
                              .read<CartBloc>()
                              .add(const CartCustomerSet(null)),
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
              padding: EdgeInsets.only(bottom: AppSpacing.md.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: AppSpacing.sm.w,
                mainAxisSpacing: AppSpacing.sm.h,
                childAspectRatio: 0.78,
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
