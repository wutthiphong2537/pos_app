import '../entities/app_update_check_result.dart';
import '../entities/app_update_progress.dart';

abstract interface class AppUpdateRepository {
  Future<AppUpdateCheckResult> checkForUpdate();

  /// Downloads [apkUrl] and launches the system installer.
  Stream<AppUpdateProgress> installUpdate({
    required String apkUrl,
    required String destinationFilename,
  });
}
