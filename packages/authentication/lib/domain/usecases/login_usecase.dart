import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams({required this.pin});

  final String pin;
}

@injectable
class LoginUseCase extends BaseUseCase<LoginParams, StaffSession> {
  LoginUseCase(this._authRepository);

  final AuthRepository _authRepository;

  @override
  Future<StaffSession> call(LoginParams params) =>
      _authRepository.loginWithPin(params.pin);
}
