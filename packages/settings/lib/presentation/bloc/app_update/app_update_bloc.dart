import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/app_update_check_result.dart';
import '../../../domain/entities/app_update_progress.dart';
import '../../../domain/usecases/check_app_update_usecase.dart';
import '../../../domain/usecases/install_app_update_usecase.dart';
import 'app_update_event.dart';
import 'app_update_state.dart';

@injectable
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc(
    this._checkAppUpdateUseCase,
    this._installAppUpdateUseCase,
  ) : super(const AppUpdateInitial()) {
    on<AppUpdateCheckRequested>(_onCheckRequested);
    on<AppUpdateInstallRequested>(_onInstallRequested);
    on<AppUpdateDismissed>(_onDismissed);
  }

  final CheckAppUpdateUseCase _checkAppUpdateUseCase;
  final InstallAppUpdateUseCase _installAppUpdateUseCase;

  Future<void> _onCheckRequested(
    AppUpdateCheckRequested event,
    Emitter<AppUpdateState> emit,
  ) async {
    emit(const AppUpdateChecking());
    final result = await _checkAppUpdateUseCase();
    switch (result) {
      case AppUpdateUpToDate(
          :final currentVersionName,
          :final currentVersionCode,
        ):
        emit(
          AppUpdateUpToDateState(
            currentLabel: 'v$currentVersionName ($currentVersionCode)',
          ),
        );
      case AppUpdateAvailable(
          :final currentVersionName,
          :final currentVersionCode,
          :final remote,
        ):
        emit(
          AppUpdateAvailableState(
            currentLabel: 'v$currentVersionName ($currentVersionCode)',
            remote: remote,
          ),
        );
      case AppUpdateUnavailable(:final message):
        if (event.silent) {
          emit(const AppUpdateInitial());
        } else {
          emit(AppUpdateFailure(message ?? 'ตรวจสอบอัปเดตไม่สำเร็จ'));
        }
    }
  }

  Future<void> _onInstallRequested(
    AppUpdateInstallRequested event,
    Emitter<AppUpdateState> emit,
  ) async {
    final current = state;
    if (current is AppUpdateDownloading || current is AppUpdateInstalling) {
      return;
    }
    final info = switch (current) {
      AppUpdateAvailableState(:final remote) => remote,
      AppUpdateDismissedState(:final remote) => remote,
      _ => null,
    };
    final currentLabel = switch (current) {
      AppUpdateAvailableState(:final currentLabel) => currentLabel,
      AppUpdateDismissedState(:final currentLabel) => currentLabel,
      _ => null,
    };
    if (info == null || currentLabel == null) {
      return;
    }

    // Emit immediately so UI can show a blocking overlay before the first
    // ota_update event arrives (prevents double-tap).
    emit(
      AppUpdateDownloading(
        currentLabel: currentLabel,
        remote: info,
      ),
    );

    await emit.forEach(
      _installAppUpdateUseCase(
        InstallAppUpdateParams(
          apkUrl: info.apkUrl,
          destinationFilename: 'pos-${info.flavor}.apk',
        ),
      ),
      onData: (progress) => switch (progress.status) {
        AppUpdateProgressStatus.downloading => AppUpdateDownloading(
            currentLabel: currentLabel,
            remote: info,
            percent: progress.percent,
          ),
        AppUpdateProgressStatus.installing ||
        AppUpdateProgressStatus.done =>
          AppUpdateInstalling(
            currentLabel: currentLabel,
            remote: info,
          ),
        AppUpdateProgressStatus.error => AppUpdateFailure(
            progress.message ?? 'อัปเดตไม่สำเร็จ',
            currentLabel: currentLabel,
          ),
      },
    );
  }

  void _onDismissed(
    AppUpdateDismissed event,
    Emitter<AppUpdateState> emit,
  ) {
    final current = state;
    if (current is AppUpdateAvailableState) {
      emit(
        AppUpdateDismissedState(
          currentLabel: current.currentLabel,
          remote: current.remote,
        ),
      );
    }
  }
}
