import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/auth_gate.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailParams {
  const SignInWithEmailParams({required this.email, required this.password});

  final String email;
  final String password;
}

@injectable
class SignInWithEmailUseCase
    extends BaseUseCase<SignInWithEmailParams, AuthGate> {
  SignInWithEmailUseCase(this._authRepository);

  final AuthRepository _authRepository;

  @override
  Future<AuthGate> call(SignInWithEmailParams params) {
    return _authRepository.signInWithEmail(
      email: params.email,
      password: params.password,
    );
  }
}
