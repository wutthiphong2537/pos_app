import 'package:authentication/authentication.dart';
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'splash_event.dart';
import 'splash_state.dart';

@injectable
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc(this._getAuthGateUseCase) : super(const SplashInitial()) {
    on<SplashStarted>(_onStarted);
  }

  final GetAuthGateUseCase _getAuthGateUseCase;

  Future<void> _onStarted(
    SplashStarted event,
    Emitter<SplashState> emit,
  ) async {
    emit(const SplashLoading());
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final gate = await _getAuthGateUseCase.call();
    emit(
      SplashNavigate(switch (gate) {
        AuthGate.signedOut => SplashDestination.login,
        AuthGate.needsPinSetup => SplashDestination.setupPin,
        AuthGate.locked => SplashDestination.unlock,
        AuthGate.unlocked => SplashDestination.sales,
      }),
    );
  }
}
