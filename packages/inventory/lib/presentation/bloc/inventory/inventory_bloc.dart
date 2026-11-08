import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/inventory_product_entity.dart';
import '../../../domain/entities/stock_adjustment_type.dart';
import '../../../domain/usecases/inventory_usecases.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

@injectable
class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  InventoryBloc(
    this._watchInventoryProductsUseCase,
    this._adjustStockUseCase,
  ) : super(const InventoryInitial()) {
    on<InventoryStarted>(_onStarted);
    on<InventoryProductsReceived>(_onProductsReceived);
    on<InventoryStreamFailed>(_onStreamFailed);
    on<InventoryStockAdjustRequested>(_onStockAdjustRequested);
  }

  final WatchInventoryProductsUseCase _watchInventoryProductsUseCase;
  final AdjustStockUseCase _adjustStockUseCase;
  StreamSubscription<List<InventoryProductEntity>>? _subscription;

  Future<void> _onStarted(
    InventoryStarted event,
    Emitter<InventoryState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = _watchInventoryProductsUseCase().listen(
      (products) => add(InventoryProductsReceived(products)),
      onError: (Object error) =>
          add(InventoryStreamFailed(error.toString())),
    );
  }

  void _onProductsReceived(
    InventoryProductsReceived event,
    Emitter<InventoryState> emit,
  ) {
    emit(InventoryReady(products: event.products));
  }

  void _onStreamFailed(
    InventoryStreamFailed event,
    Emitter<InventoryState> emit,
  ) {
    emit(InventoryFailure(event.message));
  }

  Future<void> _onStockAdjustRequested(
    InventoryStockAdjustRequested event,
    Emitter<InventoryState> emit,
  ) async {
    final current = state;
    if (current is! InventoryReady) {
      return;
    }

    emit(current.copyWith(
      adjustingProductId: event.productId,
      clearMessage: true,
    ));

    try {
      final type = StockAdjustmentType.values.firstWhere(
        (item) => item.name == event.type,
      );
      await _adjustStockUseCase(
        AdjustStockParams(
          productId: event.productId,
          type: type,
          value: event.value,
          note: event.note,
          expiryDate: event.expiryDate,
          locationId: event.locationId,
        ),
      );
      emit(current.copyWith(
        clearAdjusting: true,
        message: 'ปรับสต็อกสำเร็จ',
      ));
    } catch (e) {
      emit(current.copyWith(
        clearAdjusting: true,
        message: e.toString(),
      ));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
