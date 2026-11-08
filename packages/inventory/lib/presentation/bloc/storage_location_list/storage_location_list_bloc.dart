import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/storage_location_entity.dart';
import '../../../domain/usecases/storage_location_usecases.dart';
import 'storage_location_list_event.dart';
import 'storage_location_list_state.dart';

@injectable
class StorageLocationListBloc
    extends Bloc<StorageLocationListEvent, StorageLocationListState> {
  StorageLocationListBloc(this._watchStorageLocationsUseCase)
      : super(const StorageLocationListInitial()) {
    on<StorageLocationListStarted>(_onStarted);
    on<StorageLocationListSearchChanged>(_onSearchChanged);
    on<StorageLocationListDataReceived>(_onDataReceived);
    on<StorageLocationListStreamFailed>(_onStreamFailed);
  }

  final WatchStorageLocationsUseCase _watchStorageLocationsUseCase;
  StreamSubscription<List<StorageLocationEntity>>? _subscription;

  Future<void> _onStarted(
    StorageLocationListStarted event,
    Emitter<StorageLocationListState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = _watchStorageLocationsUseCase().listen(
      (locations) => add(StorageLocationListDataReceived(locations)),
      onError: (Object error) =>
          add(StorageLocationListStreamFailed(error.toString())),
    );
  }

  void _onSearchChanged(
    StorageLocationListSearchChanged event,
    Emitter<StorageLocationListState> emit,
  ) {
    final current = state;
    if (current is StorageLocationListReady) {
      emit(current.copyWith(searchQuery: event.query));
    }
  }

  void _onDataReceived(
    StorageLocationListDataReceived event,
    Emitter<StorageLocationListState> emit,
  ) {
    final current = state;
    final searchQuery =
        current is StorageLocationListReady ? current.searchQuery : '';
    emit(
      StorageLocationListReady(
        locations: event.locations,
        searchQuery: searchQuery,
      ),
    );
  }

  void _onStreamFailed(
    StorageLocationListStreamFailed event,
    Emitter<StorageLocationListState> emit,
  ) {
    emit(StorageLocationListFailure(event.message));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
