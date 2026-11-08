import 'package:injectable/injectable.dart';

import '../entities/auth_gate.dart';
import '../repositories/auth_repository.dart';

@injectable
class GetAuthGateUseCase {
  GetAuthGateUseCase(this._authRepository);

  final AuthRepository _authRepository;

  Future<AuthGate> call() => _authRepository.currentGate();
}
