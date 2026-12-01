import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/app_update/app_update_bloc.dart';
import '../bloc/app_update/app_update_state.dart';

bool appUpdateIsBusy(AppUpdateState state) =>
    state is AppUpdateDownloading || state is AppUpdateInstalling;

/// Full-screen blocking layer while APK download / install is in progress.
class AppUpdateBusyOverlay extends StatelessWidget {
  const AppUpdateBusyOverlay({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUpdateBloc, AppUpdateState>(
      buildWhen: (previous, current) =>
          appUpdateIsBusy(previous) != appUpdateIsBusy(current) ||
          previous.runtimeType != current.runtimeType ||
          (current is AppUpdateDownloading &&
              previous is AppUpdateDownloading &&
              previous.percent != current.percent),
      builder: (context, state) {
        final busy = appUpdateIsBusy(state);
        return Stack(
          children: [
            child,
            if (busy) ...[
              const ModalBarrier(
                dismissible: false,
                color: Color(0x99000000),
              ),
              Center(child: _BusyCard(state: state)),
            ],
          ],
        );
      },
    );
  }
}

class _BusyCard extends StatelessWidget {
  const _BusyCard({required this.state});

  final AppUpdateState state;

  @override
  Widget build(BuildContext context) {
    final percent = state is AppUpdateDownloading
        ? (state as AppUpdateDownloading).percent
        : null;
    final title = state is AppUpdateInstalling
        ? 'กำลังติดตั้ง'
        : 'กำลังดาวน์โหลดอัปเดต';
    final subtitle = switch (state) {
      AppUpdateDownloading(:final currentLabel, :final remote) =>
        'จาก $currentLabel → ${remote.label}',
      AppUpdateInstalling(:final remote) =>
        'เปิดหน้าต่างติดตั้ง ${remote.label}',
      _ => null,
    };

    return Material(
      color: AppColors.surface,
      elevation: 8,
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl.w,
          vertical: AppSpacing.xl.h,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: 280.w, maxWidth: 360.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CommonLoader(
                size: 40.w,
                progress: percent == null ? null : percent / 100,
              ),
              SizedBox(height: AppSpacing.lg.h),
              Text(title, style: AppTypography.headingH3),
              if (subtitle != null) ...[
                SizedBox(height: AppSpacing.sm.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
              if (percent != null) ...[
                SizedBox(height: AppSpacing.md.h),
                Text('$percent%', style: AppTypography.captionM),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
