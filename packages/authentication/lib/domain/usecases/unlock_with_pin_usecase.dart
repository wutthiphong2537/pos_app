import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

class UnlockWithPinParams {
  const UnlockWithPinParams({required this.pin});

  final String pin;
}

@injectable
class UnlockWithPinUseCase
    extends BaseUseCase<UnlockWithPinParams, StaffSession> {
  UnlockWithPinUseCase(this._authRepository);

  final AuthRepository _authRepository;

  @override
  Future<StaffSession> call(UnlockWithPinParams params) {
    return _authRepository.unlockWithPin(params.pin);
  }
}
