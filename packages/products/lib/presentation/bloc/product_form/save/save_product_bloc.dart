import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/usecases/deactivate_product_usecase.dart';
import '../../../../domain/usecases/save_product_usecase.dart';
import 'save_product_event.dart';
import 'save_product_state.dart';

@injectable
class SaveProductBloc extends Bloc<SaveProductEvent, SaveProductState> {
  SaveProductBloc(
    this._saveProductUseCase,
    this._deactivateProductUseCase,
  ) : super(const SaveProductInitial()) {
    on<SaveProductSubmitted>(_onSaveSubmitted);
    on<DeactivateProductSubmitted>(_onDeactivateSubmitted);
  }

  final SaveProductUseCase _saveProductUseCase;
  final DeactivateProductUseCase _deactivateProductUseCase;

  Future<void> _onSaveSubmitted(
    SaveProductSubmitted event,
    Emitter<SaveProductState> emit,
  ) async {
    emit(const SaveProductLoading());
    final result = await _saveProductUseCase.execute(
      SaveProductParams(
        product: event.product,
        pendingImagePath: event.pendingImagePath,
        removeImage: event.removeImage,
      ),
    );
    await result.when(
      success: (_) => emit(const SaveProductSuccess()),
      failure: (ApiException error) => emit(SaveProductFailure(error.message)),
    );
  }

  Future<void> _onDeactivateSubmitted(
    DeactivateProductSubmitted event,
    Emitter<SaveProductState> emit,
  ) async {
    emit(const SaveProductLoading());
    final result = await _deactivateProductUseCase.execute(
      DeactivateProductParams(id: event.productId),
    );
    await result.when(
      success: (_) => emit(const DeactivateProductSuccess()),
      failure: (error) => emit(SaveProductFailure(error.message)),
    );
  }
}
