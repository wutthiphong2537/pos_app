import 'dart:async';

import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

sealed class ShelfLabelSettingsEvent {
  const ShelfLabelSettingsEvent();
}

final class ShelfLabelSettingsLoaded extends ShelfLabelSettingsEvent {
  const ShelfLabelSettingsLoaded();
}

final class ShelfLabelSettingsSelected extends ShelfLabelSettingsEvent {
  const ShelfLabelSettingsSelected(this.profileId);

  final String profileId;
}

class ShelfLabelSettingsState {
  const ShelfLabelSettingsState({
    this.settings,
    this.storeName = '',
    this.selectedId,
  });

  final ShelfLabelSettings? settings;
  final String storeName;
  final String? selectedId;
}

/// Read-only view of shelf label designs edited on the web.
@injectable
class ShelfLabelSettingsBloc
    extends Bloc<ShelfLabelSettingsEvent, ShelfLabelSettingsState> {
  ShelfLabelSettingsBloc(this._getSettings, this._getStore, SyncService sync)
    : super(const ShelfLabelSettingsState()) {
    on<ShelfLabelSettingsLoaded>((event, emit) async {
      final settings = await _getSettings();
      final store = await _getStore();
      emit(
        ShelfLabelSettingsState(
          settings: settings,
          storeName: store.storeName,
          selectedId: state.selectedId,
        ),
      );
    });
    on<ShelfLabelSettingsSelected>(
      (event, emit) => emit(
        ShelfLabelSettingsState(
          settings: state.settings,
          storeName: state.storeName,
          selectedId: event.profileId,
        ),
      ),
    );
    _sub = sync.settingsChangedStream.listen(
      (_) => add(const ShelfLabelSettingsLoaded()),
    );
  }

  final GetShelfLabelSettingsUseCase _getSettings;
  final GetStoreSettingsUseCase _getStore;
  late final StreamSubscription<void> _sub;

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
