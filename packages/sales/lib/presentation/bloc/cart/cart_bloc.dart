import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/cart_item_entity.dart';
import 'cart_event.dart';
import 'cart_state.dart';

@injectable
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartReady()) {
    on<CartProductAdded>(_onProductAdded);
    on<CartQuantityIncreased>(_onQuantityIncreased);
    on<CartQuantityDecreased>(_onQuantityDecreased);
    on<CartQuantitySet>(_onQuantitySet);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartCleared>(_onCleared);
    on<CartFeedbackCleared>(_onFeedbackCleared);
    on<CartCustomerSet>(_onCustomerSet);
  }

  void _onProductAdded(CartProductAdded event, Emitter<CartState> emit) {
    final current = state as CartReady;
    final product = event.product;

    final index = current.items.indexWhere(
      (item) => item.productId == product.id,
    );
    final CartItemEntity updated;
    if (index >= 0) {
      final existing = current.items[index];
      updated = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      updated = CartItemEntity(
        productId: product.id,
        productName: product.name,
        barcode: product.barcode,
        unit: product.unit,
        unitPrice: product.price,
        quantity: 1,
        availableStock: product.stock,
        imageLocalPath: product.imageLocalPath,
        imageUrl: product.imageUrl,
      );
    }

    emit(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
    );
  }

  void _onQuantityIncreased(
    CartQuantityIncreased event,
    Emitter<CartState> emit,
  ) {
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
    emit(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
    );
  }

  void _onQuantityDecreased(
    CartQuantityDecreased event,
    Emitter<CartState> emit,
  ) {
    final current = state as CartReady;
    final index = current.items.indexWhere(
      (item) => item.productId == event.productId,
    );
    if (index < 0) {
      return;
    }

    final item = current.items[index];
    if (item.quantity <= 1) {
      emit(
        current.copyWith(
          items: current.items
              .where((entry) => entry.productId != event.productId)
              .toList(),
          clearFeedback: true,
        ),
      );
      return;
    }

    final updated = item.copyWith(quantity: item.quantity - 1);
    emit(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
    );
  }

  void _onQuantitySet(CartQuantitySet event, Emitter<CartState> emit) {
    final current = state as CartReady;
    final index = current.items.indexWhere(
      (item) => item.productId == event.productId,
    );
    if (index < 0) {
      return;
    }

    if (event.quantity <= 0) {
      emit(
        current.copyWith(
          items: current.items
              .where((entry) => entry.productId != event.productId)
              .toList(),
          clearFeedback: true,
        ),
      );
      return;
    }

    final updated = current.items[index].copyWith(quantity: event.quantity);
    emit(
      current.copyWith(
        items: _withItemMovedToTop(current.items, updated),
        clearFeedback: true,
      ),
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

  void _onItemRemoved(CartItemRemoved event, Emitter<CartState> emit) {
    final current = state as CartReady;
    final items = current.items
        .where((item) => item.productId != event.productId)
        .toList();
    emit(current.copyWith(items: items, clearFeedback: true));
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

  void _onCustomerSet(CartCustomerSet event, Emitter<CartState> emit) {
    final current = state as CartReady;
    if (event.customer == null) {
      emit(current.copyWith(clearCustomer: true, clearFeedback: true));
      return;
    }
    emit(current.copyWith(customer: event.customer, clearFeedback: true));
  }
}
