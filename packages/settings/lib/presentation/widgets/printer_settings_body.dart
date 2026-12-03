import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/printer_settings/printer_settings_bloc.dart';
import '../bloc/printer_settings/printer_settings_event.dart';
import '../bloc/printer_settings/printer_settings_state.dart';

class PrinterSettingsBody extends StatelessWidget {
  const PrinterSettingsBody({super.key, required this.state});

  final PrinterSettingsReady state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          state.builtInPrinterReady
              ? 'ใช้เครื่องพิมพ์ในตัวของ iMin พิมพ์ใบเสร็จภาษาไทย ตัดกระดาษ และเปิดลิ้นชักเมื่อรับเงินสด เครื่องพิมพ์ Bluetooth ด้านล่างเป็นตัวสำรอง'
              : (state.builtInPrinterMessage ??
                  'ไม่พบเครื่องพิมพ์ในตัว จับคู่เครื่องพิมพ์ Thermal ผ่าน Bluetooth แล้วเลือกจากรายการ'),
          style: AppTypography.bodyM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppSpacing.lg.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: CommonDropdown<String?>(
                label: 'เครื่องพิมพ์ Bluetooth (สำรอง)',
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
    );
  }
}
