import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sales/domain/entities/cart_item_entity.dart';
import 'package:sales/domain/usecases/print_receipt_usecase.dart';

import 'receipt_settings_event.dart';
import 'receipt_settings_state.dart';

@injectable
class ReceiptSettingsBloc
    extends Bloc<ReceiptSettingsEvent, ReceiptSettingsState> {
  ReceiptSettingsBloc(
    this._getActiveProfile,
    this._saveProfile,
    this._getStore,
    this._printerSettings,
    this._printReceipt,
  ) : super(const ReceiptSettingsInitial()) {
    on<ReceiptSettingsStarted>(_onStarted);
    on<ReceiptSettingsLayoutChanged>(_onLayoutChanged);
    on<ReceiptSettingsLabelChanged>(_onLabelChanged);
    on<ReceiptSettingsSaved>(_onSaved);
    on<ReceiptSettingsTestPrintRequested>(_onTestPrint);
    on<ReceiptSettingsResetDefaults>(_onReset);
  }

  final GetActivePrintProfileUseCase _getActiveProfile;
  final SavePrintProfileUseCase _saveProfile;
  final GetStoreSettingsUseCase _getStore;
  final PrinterSettingsRepository _printerSettings;
  final PrintReceiptUseCase _printReceipt;

  Future<void> _onStarted(
    ReceiptSettingsStarted event,
    Emitter<ReceiptSettingsState> emit,
  ) async {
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

  void _onLayoutChanged(
    ReceiptSettingsLayoutChanged event,
    Emitter<ReceiptSettingsState> emit,
  ) {
    final current = state;
    if (current is! ReceiptSettingsReady) {
      return;
    }
    emit(current.copyWith(layout: event.layout, dirty: true, clearMessage: true));
  }

  void _onLabelChanged(
    ReceiptSettingsLabelChanged event,
    Emitter<ReceiptSettingsState> emit,
  ) {
    final current = state;
    if (current is! ReceiptSettingsReady) {
      return;
    }
    final labels = Map<String, String>.from(current.layout.labels)
      ..[event.key] = event.value;
    emit(
      current.copyWith(
        layout: current.layout.copyWith(labels: labels),
        dirty: true,
        clearMessage: true,
      ),
    );
  }

  Future<void> _onSaved(
    ReceiptSettingsSaved event,
    Emitter<ReceiptSettingsState> emit,
  ) async {
    final current = state;
    if (current is! ReceiptSettingsReady) {
      return;
    }
    emit(current.copyWith(isSaving: true, clearMessage: true));
    try {
      final saved = await _saveProfile(
        current.profile.copyWith(
          receiptLayout: current.layout,
          isActive: true,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      emit(
        current.copyWith(
          profile: saved,
          layout: saved.receiptLayout ?? current.layout,
          isSaving: false,
          dirty: false,
          message: 'บันทึกโปรไฟล์ใบเสร็จแล้ว',
        ),
      );
    } on Object catch (error) {
      emit(
        current.copyWith(
          isSaving: false,
          message: 'บันทึกไม่สำเร็จ: $error',
        ),
      );
    }
  }

  Future<void> _onTestPrint(
    ReceiptSettingsTestPrintRequested event,
    Emitter<ReceiptSettingsState> emit,
  ) async {
    final current = state;
    if (current is! ReceiptSettingsReady) {
      return;
    }
    emit(current.copyWith(isPrinting: true, clearMessage: true));
    try {
      // Persist draft so print path reads the same layout.
      await _saveProfile(
        current.profile.copyWith(
          receiptLayout: current.layout,
          isActive: true,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      await _printReceipt(CompletedSaleEntity.sample());
      emit(
        current.copyWith(
          isPrinting: false,
          dirty: false,
          message: 'ส่งใบเสร็จทดสอบแล้ว',
        ),
      );
    } on Object catch (error) {
      emit(
        current.copyWith(
          isPrinting: false,
          message: error.toString().split('\n').first,
        ),
      );
    }
  }

  void _onReset(
    ReceiptSettingsResetDefaults event,
    Emitter<ReceiptSettingsState> emit,
  ) {
    final current = state;
    if (current is! ReceiptSettingsReady) {
      return;
    }
    emit(
      current.copyWith(
        layout: ReceiptLayout.defaults(),
        dirty: true,
        message: 'รีเซ็ตเป็นค่าเริ่มต้นแล้ว (ยังไม่บันทึก)',
      ),
    );
  }
}
