import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

class SetDevicePinParams {
  const SetDevicePinParams({required this.pin});

  final String pin;
}

@injectable
class SetDevicePinUseCase
    extends BaseUseCase<SetDevicePinParams, StaffSession> {
  SetDevicePinUseCase(this._authRepository);

  final AuthRepository _authRepository;

  @override
  Future<StaffSession> call(SetDevicePinParams params) {
    return _authRepository.setDevicePin(params.pin);
  }
}
