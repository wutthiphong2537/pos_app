import 'package:app_session/app_session.dart';
import 'package:authentication/authentication.dart';
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

import 'splash_event.dart';
import 'splash_state.dart';

@injectable
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc(
    this._getStaffSessionUseCase,
    this._authRepository,
  ) : super(const SplashInitial()) {
    on<SplashStarted>(_onStarted);
  }

  final GetStaffSessionUseCase _getStaffSessionUseCase;
  final AuthRepository _authRepository;

  Future<void> _onStarted(
    SplashStarted event,
    Emitter<SplashState> emit,
  ) async {
    emit(const SplashLoading());
    await _authRepository.ensureDefaultStaff();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final session = await _getStaffSessionUseCase.call();
    emit(
      SplashNavigate(
        session == null ? SplashDestination.login : SplashDestination.sales,
      ),
    );
  }
}
