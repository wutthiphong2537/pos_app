import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/app_update/app_update_bloc.dart';
import '../bloc/app_update/app_update_event.dart';
import '../bloc/app_update/app_update_state.dart';

class AppUpdateSettingsCard extends StatelessWidget {
  const AppUpdateSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUpdateBloc, AppUpdateState>(
      builder: (context, state) {
        final statusText = switch (state) {
          AppUpdateChecking() => 'กำลังตรวจสอบ…',
          AppUpdateUpToDateState(:final currentLabel) =>
            'เป็นเวอร์ชันล่าสุด — $currentLabel',
          AppUpdateAvailableState(:final currentLabel, :final remote) =>
            'มีเวอร์ชันใหม่ ${remote.label} (ตอนนี้ $currentLabel)',
          AppUpdateDownloading(:final percent) => percent == null
              ? 'กำลังดาวน์โหลด…'
              : 'กำลังดาวน์โหลด… $percent%',
          AppUpdateInstalling(:final remote) =>
            'กำลังติดตั้ง ${remote.label}…',
          AppUpdateFailure(:final message) => message,
          AppUpdateDismissedState(:final currentLabel, :final remote) =>
            'มีเวอร์ชันใหม่ ${remote.label} (ตอนนี้ $currentLabel)',
          AppUpdateInitial() => 'ตรวจสอบเวอร์ชันจากเซิร์ฟเวอร์',
        };
        final isError = state is AppUpdateFailure;
        final isBusy = state is AppUpdateChecking ||
            state is AppUpdateDownloading ||
            state is AppUpdateInstalling;
        final canInstall = state is AppUpdateAvailableState ||
            state is AppUpdateDismissedState;

        return CommonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md.r),
                    ),
                    child: Icon(
                      Icons.system_update_alt_outlined,
                      color: AppColors.primary,
                      size: 22.w,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('อัปเดตแอป', style: AppTypography.headingH3),
                        SizedBox(height: AppSpacing.xs.h),
                        Text(
                          statusText,
                          style: AppTypography.bodyM.copyWith(
                            color: isError
                                ? AppColors.error
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.md.w),
                  if (!isBusy)
                    canInstall
                        ? CommonButton(
                            label: 'อัปเดตเลย',
                            expand: false,
                            onPressed: () {
                              context.read<AppUpdateBloc>().add(
                                    const AppUpdateInstallRequested(),
                                  );
                            },
                          )
                        : CommonButton(
                            label: 'ตรวจสอบ',
                            expand: false,
                            variant: CommonButtonVariant.secondary,
                            onPressed: () {
                              context.read<AppUpdateBloc>().add(
                                    const AppUpdateCheckRequested(),
                                  );
                            },
                          ),
                ],
              ),
              if (state is AppUpdateDownloading) ...[
                SizedBox(height: AppSpacing.md.h),
                LinearProgressIndicator(
                  value: state.percent == null ? null : state.percent! / 100,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
