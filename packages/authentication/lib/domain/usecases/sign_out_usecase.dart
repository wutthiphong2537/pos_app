import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class SignOutUseCase extends BaseUseCase<NoParams, void> {
  SignOutUseCase(this._authRepository);

  final AuthRepository _authRepository;

  @override
  Future<void> call(NoParams params) => _authRepository.signOut();
}
