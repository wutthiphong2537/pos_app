import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:products/products.dart';

import '../../../domain/entities/location_count_session_entity.dart';
import '../../../domain/usecases/location_count_usecases.dart';
import 'location_count_event.dart';
import 'location_count_state.dart';

@injectable
class LocationCountBloc extends Bloc<LocationCountEvent, LocationCountState> {
  LocationCountBloc(
    this._getProductsAtLocationUseCase,
    this._submitLocationCountUseCase,
    this._parseLocationScanUseCase,
    this._findProductForSaleUseCase,
  ) : super(const LocationCountInitial()) {
    on<LocationCountStarted>(_onStarted);
    on<LocationCountScanSubmitted>(_onScanSubmitted);
    on<LocationCountItemManualEdit>(_onManualEdit);
    on<LocationCountSubmitRequested>(_onSubmitRequested);
  }

  final GetProductsAtLocationUseCase _getProductsAtLocationUseCase;
  final SubmitLocationCountUseCase _submitLocationCountUseCase;
  final ParseLocationScanUseCase _parseLocationScanUseCase;
  final FindProductForSaleUseCase _findProductForSaleUseCase;

  Future<void> _onStarted(
    LocationCountStarted event,
    Emitter<LocationCountState> emit,
  ) async {
    emit(const LocationCountLoading());
    try {
      final session = await _getProductsAtLocationUseCase(event.locationId);
      if (session == null) {
        emit(const LocationCountFailure('ไม่พบตำแหน่งจัดเก็บ'));
        return;
      }
      emit(LocationCountReady(session: session));
    } catch (error) {
      emit(LocationCountFailure(error.toString()));
    }
  }

  Future<void> _onScanSubmitted(
    LocationCountScanSubmitted event,
    Emitter<LocationCountState> emit,
  ) async {
    final current = state;
    if (current is! LocationCountReady) {
      return;
    }

    final trimmed = event.value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final locationId = _parseLocationScanUseCase(trimmed);
    if (locationId != null) {
      add(LocationCountStarted(locationId));
      return;
    }

    final matchedProductId = await _resolveProductId(
      trimmed,
      current.session,
    );
    if (matchedProductId == null) {
      emit(
        current.copyWith(
          message: 'ไม่มีสินค้านี้ในตำแหน่งนี้',
          clearHighlight: true,
        ),
      );
      return;
    }

    final updatedItems = current.session.items.map((item) {
      if (item.productId != matchedProductId) {
        return item;
      }
      return item.copyWith(countedQty: item.countedQty + 1);
    }).toList();

    emit(
      current.copyWith(
        session: current.session.copyWith(items: updatedItems),
        highlightedProductId: matchedProductId,
        clearMessage: true,
      ),
    );
  }

  Future<String?> _resolveProductId(
    String scanValue,
    LocationCountSessionEntity session,
  ) async {
    final directMatch = session.items.where(
      (item) =>
          item.barcode != null &&
          item.barcode!.trim().toLowerCase() == scanValue.toLowerCase(),
    );
    if (directMatch.isNotEmpty) {
      return directMatch.first.productId;
    }

    final product = await _findProductForSaleUseCase(scanValue);
    if (product == null) {
      return null;
    }

    final inSession = session.items.any((item) => item.productId == product.id);
    return inSession ? product.id : null;
  }

  void _onManualEdit(
    LocationCountItemManualEdit event,
    Emitter<LocationCountState> emit,
  ) {
    final current = state;
    if (current is! LocationCountReady) {
      return;
    }

    final updatedItems = current.session.items.map((item) {
      if (item.productId != event.productId) {
        return item;
      }
      return item.copyWith(countedQty: event.countedQty);
    }).toList();

    emit(
      current.copyWith(
        session: current.session.copyWith(items: updatedItems),
        highlightedProductId: event.productId,
        clearMessage: true,
      ),
    );
  }

  Future<void> _onSubmitRequested(
    LocationCountSubmitRequested event,
    Emitter<LocationCountState> emit,
  ) async {
    final current = state;
    if (current is! LocationCountReady) {
      return;
    }

    if (current.session.differenceCount == 0) {
      emit(current.copyWith(message: 'ไม่มีรายการที่ต้องปรับ'));
      return;
    }

    emit(current.copyWith(isSubmitting: true, clearMessage: true));

    try {
      final note =
          'cycle count ${current.session.locationCode} ${DateTime.now().toIso8601String()}';
      await _submitLocationCountUseCase(
        SubmitLocationCountParams(
          session: current.session,
          note: note,
        ),
      );
      emit(const LocationCountSubmitSuccess('บันทึกการนับสำเร็จ'));
    } catch (error) {
      emit(
        LocationCountReady(
          session: current.session,
          message: error.toString(),
        ),
      );
    }
  }
}
