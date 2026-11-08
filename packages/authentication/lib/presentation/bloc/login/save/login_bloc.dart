import 'package:bloc/bloc.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/usecases/sign_in_with_email_usecase.dart';
import 'login_event.dart';
import 'login_state.dart';

@injectable
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._signInWithEmailUseCase) : super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final SignInWithEmailUseCase _signInWithEmailUseCase;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());
    final result = await _signInWithEmailUseCase.execute(
      SignInWithEmailParams(email: event.email, password: event.password),
    );
    await result.when(
      success: (gate) => emit(LoginSuccess(gate)),
      failure: (error) => emit(LoginFailure(error.message)),
    );
  }
}
