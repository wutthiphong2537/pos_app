import 'package:bloc/bloc.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/usecases/set_device_pin_usecase.dart';
import '../../../../domain/usecases/sign_out_usecase.dart';
import 'setup_pin_event.dart';
import 'setup_pin_state.dart';

@injectable
class SetupPinBloc extends Bloc<SetupPinEvent, SetupPinState> {
  SetupPinBloc(this._setDevicePinUseCase, this._signOutUseCase)
    : super(const SetupPinInitial()) {
    on<SetupPinSubmitted>(_onSubmitted);
    on<SetupPinSignOutRequested>(_onSignOutRequested);
  }

  final SetDevicePinUseCase _setDevicePinUseCase;
  final SignOutUseCase _signOutUseCase;

  Future<void> _onSubmitted(
    SetupPinSubmitted event,
    Emitter<SetupPinState> emit,
  ) async {
    emit(const SetupPinLoading());
    final result = await _setDevicePinUseCase.execute(
      SetDevicePinParams(pin: event.pin),
    );
    await result.when(
      success: (_) => emit(const SetupPinSuccess()),
      failure: (error) => emit(SetupPinFailure(error.message)),
    );
  }

  Future<void> _onSignOutRequested(
    SetupPinSignOutRequested event,
    Emitter<SetupPinState> emit,
  ) async {
    emit(const SetupPinLoading());
    final result = await _signOutUseCase.execute(const NoParams());
    await result.when(
      success: (_) => emit(const SetupPinSignedOut()),
      failure: (error) => emit(SetupPinFailure(error.message)),
    );
  }
}
