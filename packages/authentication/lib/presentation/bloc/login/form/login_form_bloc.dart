import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/repositories/remembered_login_store.dart';
import 'login_form_event.dart';
import 'login_form_state.dart';

@injectable
class LoginFormBloc extends Bloc<LoginFormEvent, LoginFormState> {
  LoginFormBloc(this._rememberedLogin) : super(const LoginFormReady()) {
    on<LoginFormStarted>(_onStarted);
    on<LoginFormEmailChanged>(_onEmailChanged);
    on<LoginFormPasswordChanged>(_onPasswordChanged);
    on<LoginFormPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginFormPasswordCleared>(_onPasswordCleared);
    on<LoginFormRememberMeToggled>(_onRememberMeToggled);
    on<LoginFormPersistRememberMeRequested>(_onPersistRememberMe);
  }

  final RememberedLoginStore _rememberedLogin;

  Future<void> _onStarted(
    LoginFormStarted event,
    Emitter<LoginFormState> emit,
  ) async {
    final rememberMe = await _rememberedLogin.readRememberMe();
    final email = rememberMe ? (await _rememberedLogin.readEmail() ?? '') : '';
    emit(LoginFormReady(email: email, rememberMe: rememberMe));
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

  void _onRememberMeToggled(
    LoginFormRememberMeToggled event,
    Emitter<LoginFormState> emit,
  ) {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    emit(current.copyWith(rememberMe: !current.rememberMe));
  }

  Future<void> _onPersistRememberMe(
    LoginFormPersistRememberMeRequested event,
    Emitter<LoginFormState> emit,
  ) async {
    final current = state;
    if (current is! LoginFormReady) {
      return;
    }
    if (current.rememberMe) {
      await _rememberedLogin.saveEmail(current.email);
    } else {
      await _rememberedLogin.clear();
    }
  }
}
