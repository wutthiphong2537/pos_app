import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/usecases/storage_location_usecases.dart';
import 'storage_location_save_event.dart';
import 'storage_location_save_state.dart';

@injectable
class StorageLocationSaveBloc
    extends Bloc<StorageLocationSaveEvent, StorageLocationSaveState> {
  StorageLocationSaveBloc(
    this._saveStorageLocationUseCase,
    this._deleteStorageLocationUseCase,
  ) : super(const StorageLocationSaveInitial()) {
    on<StorageLocationSaveSubmitted>(_onSaveSubmitted);
    on<StorageLocationDeleteSubmitted>(_onDeleteSubmitted);
  }

  final SaveStorageLocationUseCase _saveStorageLocationUseCase;
  final DeleteStorageLocationUseCase _deleteStorageLocationUseCase;

  Future<void> _onSaveSubmitted(
    StorageLocationSaveSubmitted event,
    Emitter<StorageLocationSaveState> emit,
  ) async {
    emit(const StorageLocationSaveLoading());
    try {
      await _saveStorageLocationUseCase(
        SaveStorageLocationParams(location: event.location),
      );
      emit(const StorageLocationSaveSuccess());
      emit(const StorageLocationSaveInitial());
    } on ApiException catch (error) {
      emit(StorageLocationSaveFailure(error.message));
    } on Object catch (error) {
      emit(StorageLocationSaveFailure(error.toString()));
    }
  }

  Future<void> _onDeleteSubmitted(
    StorageLocationDeleteSubmitted event,
    Emitter<StorageLocationSaveState> emit,
  ) async {
    emit(const StorageLocationSaveLoading());
    try {
      await _deleteStorageLocationUseCase(
        DeleteStorageLocationParams(id: event.location.id),
      );
      emit(const StorageLocationDeleteSuccess());
      emit(const StorageLocationSaveInitial());
    } on ApiException catch (error) {
      emit(StorageLocationSaveFailure(error.message));
    } on Object catch (error) {
      emit(StorageLocationSaveFailure(error.toString()));
    }
  }
}
