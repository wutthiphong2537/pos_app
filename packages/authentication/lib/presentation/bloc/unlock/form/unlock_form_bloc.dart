import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'unlock_form_event.dart';
import 'unlock_form_state.dart';

@injectable
class UnlockFormBloc extends Bloc<UnlockFormEvent, UnlockFormState> {
  UnlockFormBloc() : super(const UnlockFormReady()) {
    on<UnlockFormStarted>(_onStarted);
    on<UnlockFormDigitPressed>(_onDigitPressed);
    on<UnlockFormBackspacePressed>(_onBackspacePressed);
    on<UnlockFormCleared>(_onCleared);
  }

  void _onStarted(UnlockFormStarted event, Emitter<UnlockFormState> emit) {
    emit(const UnlockFormReady());
  }

  void _onDigitPressed(
    UnlockFormDigitPressed event,
    Emitter<UnlockFormState> emit,
  ) {
    final current = state;
    if (current is! UnlockFormReady ||
        current.pin.length >= current.maxLength) {
      return;
    }
    emit(current.copyWith(pin: '${current.pin}${event.digit}'));
  }

  void _onBackspacePressed(
    UnlockFormBackspacePressed event,
    Emitter<UnlockFormState> emit,
  ) {
    final current = state;
    if (current is! UnlockFormReady || current.pin.isEmpty) {
      return;
    }
    emit(
      current.copyWith(pin: current.pin.substring(0, current.pin.length - 1)),
    );
  }

  void _onCleared(UnlockFormCleared event, Emitter<UnlockFormState> emit) {
    emit(const UnlockFormReady());
  }
}
