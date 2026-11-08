import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'setup_pin_form_event.dart';
import 'setup_pin_form_state.dart';

@injectable
class SetupPinFormBloc extends Bloc<SetupPinFormEvent, SetupPinFormState> {
  SetupPinFormBloc() : super(const SetupPinFormReady()) {
    on<SetupPinFormStarted>(_onStarted);
    on<SetupPinFormDigitPressed>(_onDigitPressed);
    on<SetupPinFormBackspacePressed>(_onBackspacePressed);
    on<SetupPinFormCleared>(_onCleared);
  }

  void _onStarted(SetupPinFormStarted event, Emitter<SetupPinFormState> emit) {
    emit(const SetupPinFormReady());
  }

  void _onDigitPressed(
    SetupPinFormDigitPressed event,
    Emitter<SetupPinFormState> emit,
  ) {
    final current = state;
    if (current is! SetupPinFormReady) {
      return;
    }

    if (!current.confirming) {
      if (current.pin.length >= current.maxLength) {
        return;
      }
      final next = '${current.pin}${event.digit}';
      emit(
        current.copyWith(
          pin: next,
          confirming: next.length == current.maxLength,
          confirmPin: '',
          clearError: true,
        ),
      );
      return;
    }

    if (current.confirmPin.length >= current.maxLength) {
      return;
    }

    final next = '${current.confirmPin}${event.digit}';
    if (next.length == current.maxLength && next != current.pin) {
      emit(current.copyWith(confirmPin: '', error: SetupPinFormError.mismatch));
      return;
    }

    emit(current.copyWith(confirmPin: next, clearError: true));
  }

  void _onBackspacePressed(
    SetupPinFormBackspacePressed event,
    Emitter<SetupPinFormState> emit,
  ) {
    final current = state;
    if (current is! SetupPinFormReady) {
      return;
    }

    if (current.confirming) {
      if (current.confirmPin.isEmpty) {
        emit(
          current.copyWith(
            confirming: false,
            pin: current.pin.substring(0, current.pin.length - 1),
            clearError: true,
          ),
        );
        return;
      }
      emit(
        current.copyWith(
          confirmPin: current.confirmPin.substring(
            0,
            current.confirmPin.length - 1,
          ),
          clearError: true,
        ),
      );
      return;
    }

    if (current.pin.isEmpty) {
      return;
    }
    emit(
      current.copyWith(
        pin: current.pin.substring(0, current.pin.length - 1),
        clearError: true,
      ),
    );
  }

  void _onCleared(SetupPinFormCleared event, Emitter<SetupPinFormState> emit) {
    emit(const SetupPinFormReady());
  }
}
