class AppUpdateInfo {
  const AppUpdateInfo({
    required this.versionName,
    required this.versionCode,
    required this.flavor,
    required this.apkUrl,
    this.objectPath,
    this.uploadedAt,
  });

  final String versionName;
  final int versionCode;
  final String flavor;
  final String apkUrl;
  final String? objectPath;
  final DateTime? uploadedAt;

  String get label => 'v$versionName ($versionCode)';
}
