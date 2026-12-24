import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'receipt_settings_event.dart';
import 'receipt_settings_state.dart';

/// Read-only receipt profile preview. Layout is edited on the web only.
@injectable
class ReceiptSettingsBloc
    extends Bloc<ReceiptSettingsEvent, ReceiptSettingsState> {
  ReceiptSettingsBloc(
    this._getActiveProfile,
    this._getStore,
    this._printerSettings,
    this._syncService,
  ) : super(const ReceiptSettingsInitial()) {
    on<ReceiptSettingsStarted>(_onStarted);
    on<ReceiptSettingsRemoteApplied>(_onRemoteApplied);
  }

  final GetActivePrintProfileUseCase _getActiveProfile;
  final GetStoreSettingsUseCase _getStore;
  final PrinterSettingsRepository _printerSettings;
  final SyncService _syncService;

  Future<void> _onStarted(
    ReceiptSettingsStarted event,
    Emitter<ReceiptSettingsState> emit,
  ) async {
    try {
      await _syncService.syncEntityTypes(const [
        'receipt_settings',
      ], bucketId: 'settings');
    } on Object {
      // Keep the cached profile if pull fails.
    }
    await _emitReady(emit);
  }

  Future<void> _onRemoteApplied(
    ReceiptSettingsRemoteApplied event,
    Emitter<ReceiptSettingsState> emit,
  ) async {
    if (state is! ReceiptSettingsReady) return;
    await _emitReady(emit);
  }

  Future<void> _emitReady(Emitter<ReceiptSettingsState> emit) async {
    try {
      final profile = await _getActiveProfile(PrintDocumentKind.receipt);
      final store = await _getStore();
      final paper = await _printerSettings.hasSavedPaperWidth()
          ? await _printerSettings.getPaperWidthMm()
          : 80;
      emit(
        ReceiptSettingsReady(
          profile: profile,
          layout: profile.receiptLayout ?? ReceiptLayout.defaults(),
          store: store,
          paperWidthMm: paper,
        ),
      );
    } on Object catch (error) {
      emit(ReceiptSettingsFailure('$error'));
    }
  }
}
