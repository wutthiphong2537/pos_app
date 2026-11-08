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
  }

  void _onProductAdded(CartProductAdded event, Emitter<CartState> emit) {
    final current = state as CartReady;
    final product = event.product;

    final items = List<CartItemEntity>.from(current.items);
    final index = items.indexWhere((item) => item.productId == product.id);

    if (index >= 0) {
      final existing = items[index];
      items[index] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      items.add(
        CartItemEntity(
          productId: product.id,
          productName: product.name,
          barcode: product.barcode,
          unit: product.unit,
          unitPrice: product.price,
          quantity: 1,
          availableStock: product.stock,
          imageLocalPath: product.imageLocalPath,
          imageUrl: product.imageUrl,
        ),
      );
    }

    emit(current.copyWith(items: items, clearFeedback: true));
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

    final item = current.items[index];
    final items = List<CartItemEntity>.from(current.items);
    items[index] = item.copyWith(quantity: item.quantity + 1);
    emit(current.copyWith(items: items, clearFeedback: true));
  }

  void _onQuantityDecreased(
    CartQuantityDecreased event,
    Emitter<CartState> emit,
  ) {
    final current = state as CartReady;
    final items = <CartItemEntity>[];

    for (final item in current.items) {
      if (item.productId != event.productId) {
        items.add(item);
        continue;
      }
      if (item.quantity <= 1) {
        continue;
      }
      items.add(item.copyWith(quantity: item.quantity - 1));
    }

    emit(current.copyWith(items: items, clearFeedback: true));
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

    final item = current.items[index];
    final items = List<CartItemEntity>.from(current.items);
    items[index] = item.copyWith(quantity: event.quantity);
    emit(current.copyWith(items: items, clearFeedback: true));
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
}
