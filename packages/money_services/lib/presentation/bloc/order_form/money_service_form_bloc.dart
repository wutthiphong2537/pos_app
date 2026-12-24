import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/money_service_type.dart';
import '../../../domain/usecases/money_service_usecases.dart';
import 'money_service_form_event.dart';
import 'money_service_form_state.dart';

@injectable
class MoneyServiceFormBloc
    extends Bloc<MoneyServiceFormEvent, MoneyServiceFormState> {
  MoneyServiceFormBloc(this._getSettingsUseCase)
    : super(const MoneyServiceFormLoading()) {
    on<MoneyServiceFormStarted>(_onStarted);
    on<MoneyServiceFormSettingsRefreshRequested>(_onSettingsRefresh);
    on<MoneyServiceTypeChanged>(_onTypeChanged);
    on<MoneyServicePrincipalChanged>(_onPrincipalChanged);
    on<MoneyServiceFeeDiscountChanged>(_onFeeDiscountChanged);
    on<MoneyServicePhoneChanged>(_onPhoneChanged);
    on<MoneyServiceCarrierChanged>(_onCarrierChanged);
    on<MoneyServiceBankNameChanged>(_onBankNameChanged);
    on<MoneyServiceBankAccountChanged>(_onBankAccountChanged);
    on<MoneyServiceNoteChanged>(_onNoteChanged);
  }

  final GetMoneyServiceSettingsUseCase _getSettingsUseCase;

  Future<void> _onStarted(
    MoneyServiceFormStarted event,
    Emitter<MoneyServiceFormState> emit,
  ) async {
    emit(const MoneyServiceFormLoading());
    try {
      final settings = await _getSettingsUseCase(syncRemote: true);
      final enabled = settings.enabledServices;
      final initialType = enabled.isNotEmpty
          ? enabled.first.type
          : MoneyServiceType.topup;
      emit(
        MoneyServiceFormReady(
          settings: settings,
          selectedType: initialType,
          principalInput: '',
          feeDiscountInput: '',
          phone: '',
          carrierId: settings.enabledCarriers.isNotEmpty
              ? settings.enabledCarriers.first.id
              : null,
          bankName: '',
          bankAccountNumber: '',
          note: '',
        ),
      );
    } on Object catch (error) {
      emit(MoneyServiceFormFailure(error.toString()));
    }
  }

  Future<void> _onSettingsRefresh(
    MoneyServiceFormSettingsRefreshRequested event,
    Emitter<MoneyServiceFormState> emit,
  ) async {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    try {
      final settings = await _getSettingsUseCase();
      final enabled = settings.enabledServices;
      final selectedStillEnabled = enabled.any(
        (service) => service.type == current.selectedType,
      );
      final selectedType = selectedStillEnabled
          ? current.selectedType
          : (enabled.isNotEmpty ? enabled.first.type : current.selectedType);
      final carriers = settings.enabledCarriers;
      final carrierStillEnabled =
          current.carrierId != null &&
          carriers.any((carrier) => carrier.id == current.carrierId);
      emit(
        current.copyWith(
          settings: settings,
          selectedType: selectedType,
          carrierId: carrierStillEnabled
              ? current.carrierId
              : (carriers.isNotEmpty ? carriers.first.id : null),
          clearCarrier: !carrierStillEnabled && carriers.isEmpty,
        ),
      );
    } on Object {
      // Keep the in-progress form if the local cache cannot be read.
    }
  }

  void _onTypeChanged(
    MoneyServiceTypeChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(
      current.copyWith(
        selectedType: event.type,
        clearCarrier: event.type != MoneyServiceType.topup,
      ),
    );
  }

  void _onPrincipalChanged(
    MoneyServicePrincipalChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(principalInput: event.value));
  }

  void _onFeeDiscountChanged(
    MoneyServiceFeeDiscountChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(feeDiscountInput: event.value));
  }

  void _onPhoneChanged(
    MoneyServicePhoneChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(phone: event.value));
  }

  void _onCarrierChanged(
    MoneyServiceCarrierChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(carrierId: event.carrierId));
  }

  void _onBankNameChanged(
    MoneyServiceBankNameChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(bankName: event.value));
  }

  void _onBankAccountChanged(
    MoneyServiceBankAccountChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(bankAccountNumber: event.value));
  }

  void _onNoteChanged(
    MoneyServiceNoteChanged event,
    Emitter<MoneyServiceFormState> emit,
  ) {
    final current = state;
    if (current is! MoneyServiceFormReady) return;
    emit(current.copyWith(note: event.value));
  }
}
