import 'package:equatable/equatable.dart';

import '../../../domain/entities/app_update_info.dart';

sealed class AppUpdateState extends Equatable {
  const AppUpdateState();

  @override
  List<Object?> get props => [];
}

final class AppUpdateInitial extends AppUpdateState {
  const AppUpdateInitial();
}

final class AppUpdateChecking extends AppUpdateState {
  const AppUpdateChecking();
}

final class AppUpdateUpToDateState extends AppUpdateState {
  const AppUpdateUpToDateState({required this.currentLabel});

  final String currentLabel;

  @override
  List<Object?> get props => [currentLabel];
}

final class AppUpdateAvailableState extends AppUpdateState {
  const AppUpdateAvailableState({
    required this.currentLabel,
    required this.remote,
  });

  final String currentLabel;
  final AppUpdateInfo remote;

  @override
  List<Object?> get props => [currentLabel, remote.versionCode, remote.apkUrl];
}

final class AppUpdateDownloading extends AppUpdateState {
  const AppUpdateDownloading({
    required this.currentLabel,
    required this.remote,
    this.percent,
  });

  final String currentLabel;
  final AppUpdateInfo remote;
  final int? percent;

  @override
  List<Object?> get props => [
        currentLabel,
        remote.versionCode,
        percent,
      ];
}

final class AppUpdateInstalling extends AppUpdateState {
  const AppUpdateInstalling({
    required this.currentLabel,
    required this.remote,
  });

  final String currentLabel;
  final AppUpdateInfo remote;

  @override
  List<Object?> get props => [currentLabel, remote.versionCode];
}

final class AppUpdateFailure extends AppUpdateState {
  const AppUpdateFailure(this.message, {this.currentLabel});

  final String message;
  final String? currentLabel;

  @override
  List<Object?> get props => [message, currentLabel];
}

final class AppUpdateDismissedState extends AppUpdateState {
  const AppUpdateDismissedState({
    required this.currentLabel,
    required this.remote,
  });

  final String currentLabel;
  final AppUpdateInfo remote;

  @override
  List<Object?> get props => [currentLabel, remote.versionCode];
}
