import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'login_form_event.dart';
import 'login_form_state.dart';

@injectable
class LoginFormBloc extends Bloc<LoginFormEvent, LoginFormState> {
  LoginFormBloc() : super(const LoginFormReady()) {
    on<LoginFormStarted>(_onStarted);
    on<LoginFormDigitPressed>(_onDigitPressed);
    on<LoginFormBackspacePressed>(_onBackspacePressed);
    on<LoginFormCleared>(_onCleared);
  }

  void _onStarted(LoginFormStarted event, Emitter<LoginFormState> emit) {
    emit(const LoginFormReady());
  }

  void _onDigitPressed(
    LoginFormDigitPressed event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    if (current.pin.length >= current.maxLength) {
      return;
    }

    emit(current.copyWith(pin: '${current.pin}${event.digit}'));
  }

  void _onBackspacePressed(
    LoginFormBackspacePressed event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady || current.pin.isEmpty) {
      return;
    }

    emit(current.copyWith(pin: current.pin.substring(0, current.pin.length - 1)));
  }

  void _onCleared(LoginFormCleared event, Emitter<LoginFormState> emit) {
    emit(const LoginFormReady());
  }
}
