import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../domain/usecases/get_active_storage_locations_usecase.dart';
import '../../../../domain/usecases/get_categories_usecase.dart';
import '../../../../domain/usecases/get_product_usecase.dart';
import '../../../../domain/usecases/suggest_next_product_sku_usecase.dart';
import 'product_form_event.dart';
import 'product_form_state.dart';

@injectable
class ProductFormBloc extends Bloc<ProductFormEvent, ProductFormState> {
  ProductFormBloc(
    this._getProductUseCase,
    this._getCategoriesUseCase,
    this._getActiveStorageLocationsUseCase,
    this._suggestNextProductSkuUseCase,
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
    on<ProductFormEarnsPointsChanged>(_onEarnsPointsChanged);
    on<ProductFormTracksExpiryChanged>(_onTracksExpiryChanged);
    on<ProductFormExpiryAlertDaysChanged>(_onExpiryAlertDaysChanged);
    on<ProductFormDefaultShelfLifeDaysChanged>(_onDefaultShelfLifeDaysChanged);
    on<ProductFormPrimaryLocationChanged>(_onPrimaryLocationChanged);
    on<ProductFormAllowedLocationToggled>(_onAllowedLocationToggled);
    on<ProductFormValidationFailed>(_onValidationFailed);
    on<ProductFormLoadFailed>(_onLoadFailed);
  }

  final GetProductUseCase _getProductUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final GetActiveStorageLocationsUseCase _getActiveStorageLocationsUseCase;
  final SuggestNextProductSkuUseCase _suggestNextProductSkuUseCase;
  final Uuid _uuid = const Uuid();

  Future<void> _onInitialized(
    ProductFormInitialized event,
    Emitter<ProductFormState> emit,
  ) async {
    emit(const ProductFormLoading());

    try {
      final categories = await _getCategoriesUseCase();
      final storageLocations = await _getActiveStorageLocationsUseCase();
      final productId = event.productId;

      if (productId == null) {
        final defaultLocationId =
            storageLocations.isEmpty ? null : storageLocations.first.id;
        final sku = await _suggestNextProductSkuUseCase();
        emit(
          ProductFormReady(
            productId: _uuid.v4(),
            name: '',
            barcode: '',
            sku: sku,
            categories: categories,
            unit: 'ชิ้น',
            price: '',
            cost: '',
            stock: '0',
            isEditing: false,
            storageLocations: storageLocations,
            selectedAllowedLocationIds:
                defaultLocationId == null ? const [] : [defaultLocationId],
            selectedPrimaryLocationId: defaultLocationId,
          ),
        );
        return;
      }

      final product = await _getProductUseCase(productId);
      if (product == null) {
        emit(const ProductFormFailure('ไม่พบสินค้า'));
        return;
      }

      final allowed = product.allowedLocationIds.isNotEmpty
          ? product.allowedLocationIds
          : (product.primaryLocationId == null
              ? const <String>[]
              : [product.primaryLocationId!]);
      final primary = product.primaryLocationId ??
          (allowed.isEmpty ? null : allowed.first);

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
          imageUrl: product.imageUrl,
          isQuickKey: product.isQuickKey,
          earnsPoints: product.earnsPoints,
          tracksExpiry: product.tracksExpiry,
          expiryAlertDays: (product.expiryAlertDays ?? 7).toString(),
          defaultShelfLifeDays: product.defaultShelfLifeDays?.toString() ?? '',
          storageLocations: storageLocations,
          selectedAllowedLocationIds: allowed,
          selectedPrimaryLocationId: primary,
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

  void _onEarnsPointsChanged(
    ProductFormEarnsPointsChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) =>
          state.copyWith(earnsPoints: event.earnsPoints, clearFieldError: true),
    );
  }

  void _onTracksExpiryChanged(
    ProductFormTracksExpiryChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(
        tracksExpiry: event.tracksExpiry,
        clearFieldError: true,
      ),
    );
  }

  void _onExpiryAlertDaysChanged(
    ProductFormExpiryAlertDaysChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(
        expiryAlertDays: event.days,
        clearFieldError: true,
      ),
    );
  }

  void _onDefaultShelfLifeDaysChanged(
    ProductFormDefaultShelfLifeDaysChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) => state.copyWith(
        defaultShelfLifeDays: event.days,
        clearFieldError: true,
      ),
    );
  }

  void _onPrimaryLocationChanged(
    ProductFormPrimaryLocationChanged event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) {
        final locationId = event.locationId;
        if (locationId == null) {
          return state.copyWith(
            clearPrimaryLocation: true,
            clearFieldError: true,
          );
        }

        final allowed = [...state.selectedAllowedLocationIds];
        if (!allowed.contains(locationId)) {
          allowed.add(locationId);
        }
        return state.copyWith(
          selectedAllowedLocationIds: allowed,
          selectedPrimaryLocationId: locationId,
          clearFieldError: true,
        );
      },
    );
  }

  void _onAllowedLocationToggled(
    ProductFormAllowedLocationToggled event,
    Emitter<ProductFormState> emit,
  ) {
    _updateReady(
      emit,
      (state) {
        final allowed = [...state.selectedAllowedLocationIds];
        final isSelected = allowed.contains(event.locationId);
        if (isSelected) {
          if (state.selectedPrimaryLocationId == event.locationId) {
            return state.copyWith(
              fieldError: ProductFormFieldError.cannotRemovePrimaryLocation,
            );
          }
          allowed.remove(event.locationId);
          return state.copyWith(
            selectedAllowedLocationIds: allowed,
            clearFieldError: true,
          );
        }

        allowed.add(event.locationId);
        return state.copyWith(
          selectedAllowedLocationIds: allowed,
          selectedPrimaryLocationId:
              state.selectedPrimaryLocationId ?? event.locationId,
          clearFieldError: true,
        );
      },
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
