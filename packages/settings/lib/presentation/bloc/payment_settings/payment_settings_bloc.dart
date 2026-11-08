import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'payment_settings_event.dart';
import 'payment_settings_state.dart';

@injectable
class PaymentSettingsBloc
    extends Bloc<PaymentSettingsEvent, PaymentSettingsState> {
  PaymentSettingsBloc(
    this._getPromptPayIdUseCase,
    this._savePromptPayIdUseCase,
  ) : super(const PaymentSettingsInitial()) {
    on<PaymentSettingsStarted>(_onStarted);
    on<PaymentSettingsPromptPayChanged>(_onPromptPayChanged);
    on<PaymentSettingsSaved>(_onSaved);
  }

  final GetPromptPayIdUseCase _getPromptPayIdUseCase;
  final SavePromptPayIdUseCase _savePromptPayIdUseCase;

  Future<void> _onStarted(
    PaymentSettingsStarted event,
    Emitter<PaymentSettingsState> emit,
  ) async {
    try {
      final promptPayId = await _getPromptPayIdUseCase() ?? '';
      emit(PaymentSettingsReady(promptPayId: promptPayId));
    } on Object catch (error) {
      emit(PaymentSettingsFailure(error.toString()));
    }
  }

  void _onPromptPayChanged(
    PaymentSettingsPromptPayChanged event,
    Emitter<PaymentSettingsState> emit,
  ) {
    final current = state;
    if (current is! PaymentSettingsReady) {
      return;
    }
    emit(current.copyWith(promptPayId: event.value, clearMessage: true));
  }

  Future<void> _onSaved(
    PaymentSettingsSaved event,
    Emitter<PaymentSettingsState> emit,
  ) async {
    final current = state;
    if (current is! PaymentSettingsReady) {
      return;
    }

    emit(current.copyWith(isSaving: true, clearMessage: true));
    try {
      await _savePromptPayIdUseCase(current.promptPayId);
      emit(
        current.copyWith(
          isSaving: false,
          message: 'บันทึก PromptPay แล้ว',
        ),
      );
    } on Object catch (error) {
      emit(
        current.copyWith(
          isSaving: false,
          message: error.toString(),
        ),
      );
    }
  }
}
