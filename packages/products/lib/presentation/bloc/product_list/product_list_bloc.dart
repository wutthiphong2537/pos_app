import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/product_entity.dart';
import '../../../domain/usecases/get_categories_usecase.dart';
import '../../../domain/usecases/watch_products_usecase.dart';
import 'product_list_event.dart';
import 'product_list_state.dart';

@injectable
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(
    this._watchProductsUseCase,
    this._getCategoriesUseCase,
  ) : super(const ProductListInitial()) {
    on<ProductListStarted>(_onStarted);
    on<ProductListSearchChanged>(_onSearchChanged);
    on<ProductListCategoryChanged>(_onCategoryChanged);
    on<ProductListStatusFilterChanged>(_onStatusFilterChanged);
    on<ProductListCategoriesReceived>(_onCategoriesReceived);
    on<ProductListDataReceived>(_onDataReceived);
    on<ProductListStreamFailed>(_onStreamFailed);
  }

  final WatchProductsUseCase _watchProductsUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  StreamSubscription<List<ProductEntity>>? _subscription;

  Future<void> _onStarted(
    ProductListStarted event,
    Emitter<ProductListState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = _watchProductsUseCase().listen(
      (products) => add(ProductListDataReceived(products)),
      onError: (Object error) => add(ProductListStreamFailed(error.toString())),
    );

    try {
      final categories = await _getCategoriesUseCase();
      add(ProductListCategoriesReceived(categories));
    } on Object catch (error) {
      add(ProductListStreamFailed(error.toString()));
    }
  }

  void _onSearchChanged(
    ProductListSearchChanged event,
    Emitter<ProductListState> emit,
  ) {
    final current = state;
    if (current is ProductListReady) {
      emit(current.copyWith(searchQuery: event.query));
    }
  }

  void _onCategoryChanged(
    ProductListCategoryChanged event,
    Emitter<ProductListState> emit,
  ) {
    final current = state;
    if (current is ProductListReady) {
      emit(
        current.copyWith(
          selectedCategoryId: event.categoryId,
          clearCategoryFilter: event.categoryId == null,
        ),
      );
    }
  }

  void _onStatusFilterChanged(
    ProductListStatusFilterChanged event,
    Emitter<ProductListState> emit,
  ) {
    final current = state;
    if (current is ProductListReady) {
      emit(current.copyWith(statusFilter: event.statusFilter));
    }
  }

  void _onCategoriesReceived(
    ProductListCategoriesReceived event,
    Emitter<ProductListState> emit,
  ) {
    final current = state;
    if (current is ProductListReady) {
      emit(current.copyWith(categories: event.categories));
      return;
    }

    emit(
      ProductListReady(
        products: const [],
        categories: event.categories,
      ),
    );
  }

  void _onDataReceived(
    ProductListDataReceived event,
    Emitter<ProductListState> emit,
  ) {
    final current = state;
    if (current is ProductListReady) {
      emit(current.copyWith(products: event.products));
      return;
    }

    emit(ProductListReady(products: event.products));
  }

  void _onStreamFailed(
    ProductListStreamFailed event,
    Emitter<ProductListState> emit,
  ) {
    emit(ProductListFailure(event.message));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
