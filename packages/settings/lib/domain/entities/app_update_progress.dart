enum AppUpdateProgressStatus {
  downloading,
  installing,
  done,
  error,
}

class AppUpdateProgress {
  const AppUpdateProgress({
    required this.status,
    this.percent,
    this.message,
  });

  final AppUpdateProgressStatus status;
  final int? percent;
  final String? message;
}
