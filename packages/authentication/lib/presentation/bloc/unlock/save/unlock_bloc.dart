import 'package:bloc/bloc.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/usecases/sign_out_usecase.dart';
import '../../../../domain/usecases/unlock_with_pin_usecase.dart';
import 'unlock_event.dart';
import 'unlock_state.dart';

@injectable
class UnlockBloc extends Bloc<UnlockEvent, UnlockState> {
  UnlockBloc(this._unlockWithPinUseCase, this._signOutUseCase)
    : super(const UnlockInitial()) {
    on<UnlockSubmitted>(_onSubmitted);
    on<UnlockSignOutRequested>(_onSignOutRequested);
  }

  final UnlockWithPinUseCase _unlockWithPinUseCase;
  final SignOutUseCase _signOutUseCase;

  Future<void> _onSubmitted(
    UnlockSubmitted event,
    Emitter<UnlockState> emit,
  ) async {
    emit(const UnlockLoading());
    final result = await _unlockWithPinUseCase.execute(
      UnlockWithPinParams(pin: event.pin),
    );
    await result.when(
      success: (_) => emit(const UnlockSuccess()),
      failure: (error) => emit(UnlockFailure(error.message)),
    );
  }

  Future<void> _onSignOutRequested(
    UnlockSignOutRequested event,
    Emitter<UnlockState> emit,
  ) async {
    emit(const UnlockLoading());
    final result = await _signOutUseCase.execute(const NoParams());
    await result.when(
      success: (_) => emit(const UnlockSignedOut()),
      failure: (error) => emit(UnlockFailure(error.message)),
    );
  }
}
