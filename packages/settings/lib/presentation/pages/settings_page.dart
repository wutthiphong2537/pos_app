import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:authentication/authentication.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sales/sales.dart';

import '../bloc/printer_settings/printer_settings_bloc.dart';
import '../bloc/printer_settings/printer_settings_event.dart';
import '../bloc/printer_settings/printer_settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<PrinterSettingsBloc>()..add(const PrinterSettingsStarted()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  StaffSession? _session;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) {
      return;
    }
    setState(() => _session = session);
  }

  Future<void> _logout(BuildContext context) async {
    await GetIt.I<ClearSessionUseCase>().call();
    if (!context.mounted) {
      return;
    }
    context.goToLogin();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final isManager =
        session != null && StaffPermissions.isManager(session.role);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ตั้งค่า',
                style: AppTypography.displayTitle,
              ),
              SizedBox(height: AppSpacing.xl.h),
              if (session != null) ...[
                CommonCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(session.name, style: AppTypography.headingH3),
                            SizedBox(height: AppSpacing.xs.h),
                            Text(
                              isManager ? 'ผู้จัดการ' : 'แคชเชียร์',
                              style: AppTypography.bodyM.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CommonButton(
                        label: 'ออกจากระบบ',
                        expand: false,
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => _logout(context),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.lg.h),
              ],
              if (isManager) ...[
                CommonCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'จัดการบิล',
                              style: AppTypography.headingH3,
                            ),
                            SizedBox(height: AppSpacing.xs.h),
                            Text(
                              'ดูบิลล่าสุดและยกเลิกบิล (คืนสต็อก)',
                              style: AppTypography.bodyM.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CommonButton(
                        label: 'บิลล่าสุด',
                        expand: false,
                        onPressed: () => RecentSalesDialog.show(context),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.lg.h),
              ],
              Expanded(
                child: BlocBuilder<PrinterSettingsBloc, PrinterSettingsState>(
                  builder: (context, state) => switch (state) {
                    PrinterSettingsInitial() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    PrinterSettingsFailure(:final message) => Center(
                        child: Text(
                          message,
                          style: AppTypography.bodyM.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    PrinterSettingsReady() => _PrinterSettingsCard(state: state),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrinterSettingsCard extends StatelessWidget {
  const _PrinterSettingsCard({required this.state});

  final PrinterSettingsReady state;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'เครื่องพิมพ์ใบเสร็จ',
            style: AppTypography.headingH3,
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            'จับคู่เครื่องพิมพ์ Thermal ผ่าน Bluetooth ของระบบก่อน แล้วเลือกจากรายการด้านล่าง',
            style: AppTypography.bodyM.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          Row(
            children: [
              Expanded(
                child: CommonDropdown<String?>(
                  label: 'เครื่องพิมพ์',
                  hintText: state.devices.isEmpty
                      ? 'ไม่พบเครื่องพิมพ์'
                      : 'เลือกเครื่องพิมพ์',
                  value: state.selectedMacAddress,
                  enabled: state.devices.isNotEmpty,
                  items: [
                    const CommonDropdownOption<String?>(
                      value: null,
                      label: 'ไม่ใช้เครื่องพิมพ์',
                    ),
                    ...state.devices.map(
                      (device) => CommonDropdownOption<String?>(
                        value: device.macAddress,
                        label: device.name,
                      ),
                    ),
                  ],
                  onChanged: state.devices.isEmpty
                      ? null
                      : (value) {
                          if (value == null) {
                            context.read<PrinterSettingsBloc>().add(
                                  const PrinterSettingsDeviceSelected(
                                    macAddress: '',
                                    deviceName: '',
                                  ),
                                );
                            return;
                          }

                          final device = state.devices.firstWhere(
                            (item) => item.macAddress == value,
                          );
                          context.read<PrinterSettingsBloc>().add(
                                PrinterSettingsDeviceSelected(
                                  macAddress: device.macAddress,
                                  deviceName: device.name,
                                ),
                              );
                        },
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              CommonButton(
                label: 'รีเฟรช',
                expand: false,
                variant: CommonButtonVariant.secondary,
                isLoading: state.isRefreshingDevices,
                onPressed: () => context.read<PrinterSettingsBloc>().add(
                      const PrinterSettingsDevicesRefreshRequested(),
                    ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg.h),
          CommonDropdown<int>(
            label: 'ขนาดกระดาษ',
            value: state.paperWidthMm,
            items: const [
              CommonDropdownOption(value: 58, label: '58 mm'),
              CommonDropdownOption(value: 80, label: '80 mm'),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }

              context.read<PrinterSettingsBloc>().add(
                    PrinterSettingsPaperWidthChanged(value),
                  );
            },
          ),
          SizedBox(height: AppSpacing.lg.h),
          CommonButton(
            label: 'พิมพ์ทดสอบ',
            expand: false,
            isLoading: state.isPrintingTest,
            onPressed: () => context.read<PrinterSettingsBloc>().add(
                  const PrinterSettingsTestPrintRequested(),
                ),
          ),
          if (state.message != null) ...[
            SizedBox(height: AppSpacing.md.h),
            Text(
              state.message!,
              style: AppTypography.bodyM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
