import 'package:injectable/injectable.dart';

import '../entities/app_update_progress.dart';
import '../repositories/app_update_repository.dart';

class InstallAppUpdateParams {
  const InstallAppUpdateParams({
    required this.apkUrl,
    required this.destinationFilename,
  });

  final String apkUrl;
  final String destinationFilename;
}

@injectable
class InstallAppUpdateUseCase {
  const InstallAppUpdateUseCase(this._repository);

  final AppUpdateRepository _repository;

  Stream<AppUpdateProgress> call(InstallAppUpdateParams params) =>
      _repository.installUpdate(
        apkUrl: params.apkUrl,
        destinationFilename: params.destinationFilename,
      );
}
