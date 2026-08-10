import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../domain/usecases/get_categories_usecase.dart';
import '../../../../domain/usecases/get_product_usecase.dart';
import 'product_form_event.dart';
import 'product_form_state.dart';

@injectable
class ProductFormBloc extends Bloc<ProductFormEvent, ProductFormState> {
  ProductFormBloc(
    this._getProductUseCase,
    this._getCategoriesUseCase,
  ) : super(const ProductFormLoading()) {
    on<ProductFormInitialized>(_onInitialized);
    on<ProductFormNameChanged>(_onNameChanged);
    on<ProductFormBarcodeChanged>(_onBarcodeChanged);
    on<ProductFormSkuChanged>(_onSkuChanged);
    on<ProductFormCategoryChanged>(_onCategoryChanged);
    on<ProductFormUnitChanged>(_onUnitChanged);
    on<ProductFormPriceChanged>(_onPriceChanged);
    on<ProductFormCostChanged>(_onCostChanged);
    on<ProductFormStockChanged>(_onStockChanged);
    on<ProductFormImagePicked>(_onImagePicked);
    on<ProductFormImageRemoved>(_onImageRemoved);
    on<ProductFormQuickKeyChanged>(_onQuickKeyChanged);
    on<ProductFormValidationFailed>(_onValidationFailed);
    on<ProductFormLoadFailed>(_onLoadFailed);
  }

  final GetProductUseCase _getProductUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final Uuid _uuid = const Uuid();

  Future<void> _onInitialized(
    ProductFormInitialized event,
    Emitter<ProductFormState> emit,
  ) async {
    emit(const ProductFormLoading());

    try {
      final categories = await _getCategoriesUseCase();
      final productId = event.productId;

      if (productId == null) {
        emit(
          ProductFormReady(
            productId: _uuid.v4(),
            name: '',
            barcode: '',
            sku: '',
            categories: categories,
            unit: 'ชิ้น',
            price: '',
            cost: '',
            stock: '0',
            isEditing: false,
          ),
        );
        return;
      }

      final product = await _getProductUseCase(productId);
      if (product == null) {
        emit(const ProductFormFailure('ไม่พบสินค้า'));
        return;
      }

      emit(
        ProductFormReady(
          productId: product.id,
          name: product.name,
          barcode: product.barcode ?? '',
          sku: product.sku ?? '',
          categories: categories,
          selectedCategoryId: product.categoryId,
          unit: product.unit,
          price: product.price.toString(),
          cost: product.cost?.toString() ?? '',
          stock: product.stock.toString(),
          isEditing: true,
          imageLocalPath: product.imageLocalPath,
          isQuickKey: product.isQuickKey,
        ),
      );
    } catch (error) {
      emit(ProductFormFailure(error.toString()));
    }
  }

  void _onNameChanged(
    ProductFormNameChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(name: event.name, clearFieldError: true));
  }

  void _onBarcodeChanged(
    ProductFormBarcodeChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(barcode: event.barcode, clearFieldError: true),
    );
  }

  void _onSkuChanged(
    ProductFormSkuChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(sku: event.sku, clearFieldError: true));
  }

  void _onCategoryChanged(
    ProductFormCategoryChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(
        selectedCategoryId: event.categoryId,
        clearSelectedCategory: event.categoryId == null,
        clearFieldError: true,
      ),
    );
  }

  void _onUnitChanged(
    ProductFormUnitChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(unit: event.unit, clearFieldError: true));
  }

  void _onPriceChanged(
    ProductFormPriceChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(price: event.price, clearFieldError: true));
  }

  void _onCostChanged(
    ProductFormCostChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(cost: event.cost, clearFieldError: true));
  }

  void _onStockChanged(
    ProductFormStockChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(stock: event.stock, clearFieldError: true));
  }

  void _onImagePicked(
    ProductFormImagePicked event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(
        pendingImagePath: event.path,
        removeImage: false,
        clearFieldError: true,
      ),
    );
  }

  void _onImageRemoved(
    ProductFormImageRemoved event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(
        clearPendingImage: true,
        removeImage: true,
        clearFieldError: true,
      ),
    );
  }

  void _onQuickKeyChanged(
    ProductFormQuickKeyChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(isQuickKey: event.isQuickKey, clearFieldError: true),
    );
  }

  void _onValidationFailed(
    ProductFormValidationFailed event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(emit, (state) => state.copyWith(fieldError: event.error));
  }

  void _onLoadFailed(
    ProductFormLoadFailed event,
    Emitter<ProductFormState> emit,
  ) {
    emit(ProductFormFailure(event.message));
  }

  void _updateReady(
    Emitter<ProductFormState> emit,
    ProductFormReady Function(ProductFormReady state) update,
  ) {
    final current = state;
    if (current is ProductFormReady) {
      emit(update(current));
    }
  }
}
