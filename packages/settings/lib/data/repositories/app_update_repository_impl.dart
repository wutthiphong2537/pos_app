import 'dart:convert';
import 'dart:io';

import 'package:app_config/app_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../domain/entities/app_update_check_result.dart';
import '../../domain/entities/app_update_info.dart';
import '../../domain/entities/app_update_progress.dart';
import '../../domain/repositories/app_update_repository.dart';

@LazySingleton(as: AppUpdateRepository)
class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl(this._config, this._storage);

  final AppConfig _config;
  final FirebaseStorage _storage;

  String get _manifestPath =>
      'releases/android/${_config.environmentName}/version.json';

  @override
  Future<AppUpdateCheckResult> checkForUpdate() async {
    if (kIsWeb || !Platform.isAndroid) {
      return const AppUpdateUnavailable('รองรับเฉพาะ Android');
    }

    try {
      final info = await PackageInfo.fromPlatform();
      final currentCode = int.tryParse(info.buildNumber) ?? 0;
      final remote = await _fetchRemoteManifest();
      if (remote == null) {
        return AppUpdateUpToDate(
          currentVersionName: info.version,
          currentVersionCode: currentCode,
        );
      }
      if (remote.versionCode > currentCode) {
        return AppUpdateAvailable(
          currentVersionName: info.version,
          currentVersionCode: currentCode,
          remote: remote,
        );
      }
      return AppUpdateUpToDate(
        currentVersionName: info.version,
        currentVersionCode: currentCode,
      );
    } on Object catch (error) {
      return AppUpdateUnavailable(error.toString());
    }
  }

  Future<AppUpdateInfo?> _fetchRemoteManifest() async {
    final data = await _storage.ref(_manifestPath).getData();
    if (data == null || data.isEmpty) {
      return null;
    }
    final json = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
    final apkUrl = (json['apkUrl'] as String?)?.trim() ?? '';
    final versionCode = (json['versionCode'] as num?)?.toInt();
    final versionName = (json['versionName'] as String?)?.trim() ?? '';
    if (apkUrl.isEmpty || versionCode == null || versionName.isEmpty) {
      return null;
    }
    return AppUpdateInfo(
      versionName: versionName,
      versionCode: versionCode,
      flavor: (json['flavor'] as String?)?.trim() ?? _config.environmentName,
      apkUrl: apkUrl,
      objectPath: (json['objectPath'] as String?)?.trim(),
      uploadedAt: DateTime.tryParse(
        (json['uploadedAt'] as String?)?.trim() ?? '',
      ),
    );
  }

  @override
  Stream<AppUpdateProgress> installUpdate({
    required String apkUrl,
    required String destinationFilename,
  }) async* {
    if (kIsWeb || !Platform.isAndroid) {
      yield const AppUpdateProgress(
        status: AppUpdateProgressStatus.error,
        message: 'รองรับเฉพาะ Android',
      );
      return;
    }

    try {
      await for (final event in OtaUpdate().execute(
        apkUrl,
        destinationFilename: destinationFilename,
      )) {
        switch (event.status) {
          case OtaStatus.DOWNLOADING:
            yield AppUpdateProgress(
              status: AppUpdateProgressStatus.downloading,
              percent: int.tryParse(event.value ?? ''),
            );
          case OtaStatus.INSTALLING:
          case OtaStatus.ALREADY_RUNNING_ERROR:
            yield const AppUpdateProgress(
              status: AppUpdateProgressStatus.installing,
            );
          case OtaStatus.INSTALLATION_DONE:
            yield const AppUpdateProgress(
              status: AppUpdateProgressStatus.done,
            );
          case OtaStatus.PERMISSION_NOT_GRANTED_ERROR:
          case OtaStatus.INTERNAL_ERROR:
          case OtaStatus.DOWNLOAD_ERROR:
          case OtaStatus.CHECKSUM_ERROR:
          case OtaStatus.CANCELED:
          case OtaStatus.INSTALLATION_ERROR:
            yield AppUpdateProgress(
              status: AppUpdateProgressStatus.error,
              message: event.value?.isNotEmpty == true
                  ? event.value
                  : event.status.toString(),
            );
        }
      }
    } on Object catch (error) {
      yield AppUpdateProgress(
        status: AppUpdateProgressStatus.error,
        message: error.toString(),
      );
    }
  }
}
