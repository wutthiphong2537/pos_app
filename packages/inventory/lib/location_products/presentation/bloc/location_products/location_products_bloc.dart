import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/location_products_usecases.dart';
import 'location_products_event.dart';
import 'location_products_state.dart';

@injectable
class LocationProductsBloc
    extends Bloc<LocationProductsEvent, LocationProductsState> {
  LocationProductsBloc(
    this._getLocationByIdUseCase,
    this._getAssignedProductsUseCase,
    this._resolveProductForLocationUseCase,
    this._addProductToLocationUseCase,
    this._removeProductFromLocationUseCase,
  ) : super(const LocationProductsInitial()) {
    on<LocationProductsStarted>(_onStarted);
    on<LocationProductsScanSubmitted>(_onScanSubmitted);
    on<LocationProductsRemoveRequested>(_onRemoveRequested);
  }

  final GetStorageLocationByIdUseCase _getLocationByIdUseCase;
  final GetLocationAssignedProductsUseCase _getAssignedProductsUseCase;
  final ResolveProductForLocationUseCase _resolveProductForLocationUseCase;
  final AddProductToLocationUseCase _addProductToLocationUseCase;
  final RemoveProductFromLocationUseCase _removeProductFromLocationUseCase;

  Future<void> _onStarted(
    LocationProductsStarted event,
    Emitter<LocationProductsState> emit,
  ) async {
    emit(const LocationProductsLoading());
    try {
      final location = await _getLocationByIdUseCase(event.locationId);
      if (location == null) {
        emit(const LocationProductsFailure('ไม่พบตำแหน่งจัดเก็บ'));
        return;
      }

      final products = await _getAssignedProductsUseCase(event.locationId);
      emit(
        LocationProductsReady(
          locationId: location.id,
          locationLabel: location.displayLabel,
          products: products,
        ),
      );
    } catch (error) {
      emit(LocationProductsFailure(error.toString()));
    }
  }

  Future<void> _onScanSubmitted(
    LocationProductsScanSubmitted event,
    Emitter<LocationProductsState> emit,
  ) async {
    final current = state;
    if (current is! LocationProductsReady || current.isBusy) {
      return;
    }

    final trimmed = event.value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    emit(current.copyWith(isBusy: true, clearMessage: true));

    try {
      final productId = await _resolveProductForLocationUseCase(
        ResolveProductForLocationParams(query: trimmed),
      );
      if (productId == null) {
        emit(
          current.copyWith(
            isBusy: false,
            message: 'ไม่พบสินค้า',
          ),
        );
        return;
      }

      final added = await _addProductToLocationUseCase(
        AddProductToLocationParams(
          locationId: current.locationId,
          productId: productId,
        ),
      );

      final products =
          await _getAssignedProductsUseCase(current.locationId);
      emit(
        current.copyWith(
          products: products,
          isBusy: false,
          message: added ? 'เพิ่มสินค้าสำเร็จ' : 'สินค้านี้ผูกตำแหน่งนี้แล้ว',
        ),
      );
    } catch (error) {
      emit(
        current.copyWith(
          isBusy: false,
          message: error.toString(),
        ),
      );
    }
  }

  Future<void> _onRemoveRequested(
    LocationProductsRemoveRequested event,
    Emitter<LocationProductsState> emit,
  ) async {
    final current = state;
    if (current is! LocationProductsReady || current.isBusy) {
      return;
    }

    emit(current.copyWith(isBusy: true, clearMessage: true));

    try {
      await _removeProductFromLocationUseCase(
        RemoveProductFromLocationParams(
          locationId: current.locationId,
          productId: event.productId,
        ),
      );
      final products =
          await _getAssignedProductsUseCase(current.locationId);
      emit(
        current.copyWith(
          products: products,
          isBusy: false,
          message: 'ถอดสินค้าออกแล้ว',
        ),
      );
    } catch (error) {
      emit(
        current.copyWith(
          isBusy: false,
          message: error.toString(),
        ),
      );
    }
  }
}
