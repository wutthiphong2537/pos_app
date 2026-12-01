import 'package:injectable/injectable.dart';

import '../entities/app_update_check_result.dart';
import '../repositories/app_update_repository.dart';

@injectable
class CheckAppUpdateUseCase {
  const CheckAppUpdateUseCase(this._repository);

  final AppUpdateRepository _repository;

  Future<AppUpdateCheckResult> call() => _repository.checkForUpdate();
}
