import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:products/products.dart';

import 'sales_catalog_event.dart';
import 'sales_catalog_state.dart';

@injectable
class SalesCatalogBloc extends Bloc<SalesCatalogEvent, SalesCatalogState> {
  SalesCatalogBloc(
    this._watchActiveProductsUseCase,
    this._getCategoriesUseCase,
  ) : super(const SalesCatalogInitial()) {
    on<SalesCatalogStarted>(_onStarted);
    on<SalesCatalogSearchChanged>(_onSearchChanged);
    on<SalesCatalogCategoryChanged>(_onCategoryChanged);
    on<SalesCatalogDataReceived>(_onDataReceived);
    on<SalesCatalogStreamFailed>(_onStreamFailed);
  }

  final WatchActiveProductsUseCase _watchActiveProductsUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  StreamSubscription<List<ProductEntity>>? _subscription;
  List<CategoryEntity> _categories = const [];

  Future<void> _onStarted(
    SalesCatalogStarted event,
    Emitter<SalesCatalogState> emit,
  ) async {
    _categories = await _getCategoriesUseCase();

    await _subscription?.cancel();
    _subscription = _watchActiveProductsUseCase().listen(
      (products) => add(SalesCatalogDataReceived(products)),
      onError: (Object error) => add(SalesCatalogStreamFailed(error.toString())),
    );
  }

  void _onSearchChanged(
    SalesCatalogSearchChanged event,
    Emitter<SalesCatalogState> emit,
  ) {
    final current = state;
    if (current is SalesCatalogReady) {
      emit(current.copyWith(searchQuery: event.query));
    }
  }

  void _onCategoryChanged(
    SalesCatalogCategoryChanged event,
    Emitter<SalesCatalogState> emit,
  ) {
    final current = state;
    if (current is! SalesCatalogReady) {
      return;
    }

    final nextCategoryId = current.selectedCategoryId == event.categoryId
        ? null
        : event.categoryId;

    emit(
      SalesCatalogReady(
        products: current.products,
        categories: current.categories,
        searchQuery: current.searchQuery,
        selectedCategoryId: nextCategoryId,
      ),
    );
  }

  void _onDataReceived(
    SalesCatalogDataReceived event,
    Emitter<SalesCatalogState> emit,
  ) {
    final current = state;
    if (current is SalesCatalogReady) {
      emit(current.copyWith(products: event.products));
      return;
    }

    emit(
      SalesCatalogReady(
        products: event.products,
        categories: _categories,
      ),
    );
  }

  void _onStreamFailed(
    SalesCatalogStreamFailed event,
    Emitter<SalesCatalogState> emit,
  ) {
    emit(SalesCatalogFailure(event.message));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
