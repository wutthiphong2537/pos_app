import 'package:bloc/bloc.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/usecases/login_usecase.dart';
import 'login_event.dart';
import 'login_state.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._loginUseCase) : super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUseCase _loginUseCase;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());
    final result = await _loginUseCase.execute(LoginParams(pin: event.pin));
    await result.when(
      success: (session) => emit(LoginSuccess(session)),
      failure: (error) => emit(LoginFailure(error.message)),
    );
  }
}
