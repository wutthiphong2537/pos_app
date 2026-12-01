import 'app_update_info.dart';

sealed class AppUpdateCheckResult {
  const AppUpdateCheckResult();
}

final class AppUpdateUpToDate extends AppUpdateCheckResult {
  const AppUpdateUpToDate({
    required this.currentVersionName,
    required this.currentVersionCode,
  });

  final String currentVersionName;
  final int currentVersionCode;

  String get currentLabel => 'v$currentVersionName ($currentVersionCode)';
}

final class AppUpdateAvailable extends AppUpdateCheckResult {
  const AppUpdateAvailable({
    required this.currentVersionName,
    required this.currentVersionCode,
    required this.remote,
  });

  final String currentVersionName;
  final int currentVersionCode;
  final AppUpdateInfo remote;

  String get currentLabel => 'v$currentVersionName ($currentVersionCode)';
}

final class AppUpdateUnavailable extends AppUpdateCheckResult {
  const AppUpdateUnavailable([this.message]);

  final String? message;
}
