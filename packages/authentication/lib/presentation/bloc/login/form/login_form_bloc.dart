import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'login_form_event.dart';
import 'login_form_state.dart';

@injectable
class LoginFormBloc extends Bloc<LoginFormEvent, LoginFormState> {
  LoginFormBloc() : super(const LoginFormReady()) {
    on<LoginFormStarted>(_onStarted);
    on<LoginFormEmailChanged>(_onEmailChanged);
    on<LoginFormPasswordChanged>(_onPasswordChanged);
    on<LoginFormPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginFormPasswordCleared>(_onPasswordCleared);
  }

  void _onStarted(LoginFormStarted event, Emitter<LoginFormState> emit) {
    emit(const LoginFormReady());
  }

  void _onEmailChanged(
    LoginFormEmailChanged event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    emit(current.copyWith(email: event.email));
  }

  void _onPasswordChanged(
    LoginFormPasswordChanged event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    emit(current.copyWith(password: event.password));
  }

  void _onPasswordVisibilityToggled(
    LoginFormPasswordVisibilityToggled event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    emit(current.copyWith(passwordVisible: !current.passwordVisible));
  }

  void _onPasswordCleared(
    LoginFormPasswordCleared event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    emit(current.copyWith(password: ''));
  }
}
