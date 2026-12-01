import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/app_update/app_update_bloc.dart';
import '../bloc/app_update/app_update_event.dart';
import '../bloc/app_update/app_update_state.dart';

bool appUpdateAvailableListenWhen(
  AppUpdateState previous,
  AppUpdateState current,
) =>
    current is AppUpdateAvailableState && previous is! AppUpdateAvailableState;

bool appUpdateFailureListenWhen(
  AppUpdateState previous,
  AppUpdateState current,
) =>
    current is AppUpdateFailure && previous is! AppUpdateFailure;

Future<void> showAppUpdateFailureDialog(
  BuildContext context,
  String message,
) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('อัปเดตไม่สำเร็จ'),
        content: Text(message, style: AppTypography.bodyM),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('ปิด'),
          ),
        ],
      );
    },
  );
}

Future<void> showAppUpdateDialog(BuildContext context) {
  final bloc = context.read<AppUpdateBloc>();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return BlocProvider.value(
        value: bloc,
        child: BlocConsumer<AppUpdateBloc, AppUpdateState>(
          listener: (context, state) {
            if (state is AppUpdateDismissedState ||
                state is AppUpdateDownloading ||
                state is AppUpdateInstalling) {
              // Busy states use AppUpdateBusyOverlay on the shell / settings.
              if (Navigator.of(dialogContext).canPop()) {
                Navigator.of(dialogContext).pop();
              }
            }
          },
          builder: (context, state) {
            return switch (state) {
              AppUpdateFailure(:final message) => AlertDialog(
                  title: const Text('อัปเดตไม่สำเร็จ'),
                  content: Text(message, style: AppTypography.bodyM),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('ปิด'),
                    ),
                  ],
                ),
              AppUpdateAvailableState(:final currentLabel, :final remote) =>
                AlertDialog(
                  title: const Text('มีเวอร์ชันใหม่'),
                  content: Text(
                    'เวอร์ชันปัจจุบัน $currentLabel\n'
                    'เวอร์ชันใหม่ ${remote.label}\n\n'
                    'ต้องการอัปเดตตอนนี้หรือไม่?',
                    style: AppTypography.bodyM,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        context.read<AppUpdateBloc>().add(
                              const AppUpdateDismissed(),
                            );
                      },
                      child: const Text('ภายหลัง'),
                    ),
                    CommonButton(
                      label: 'อัปเดตเลย',
                      expand: false,
                      onPressed: () {
                        context.read<AppUpdateBloc>().add(
                              const AppUpdateInstallRequested(),
                            );
                      },
                    ),
                  ],
                ),
              _ => const AlertDialog(
                  content: SizedBox(
                    height: 72,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            };
          },
        ),
      );
    },
  );
}
