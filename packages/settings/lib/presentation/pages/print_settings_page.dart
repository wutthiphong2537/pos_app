import 'dart:async';

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../bloc/printer_settings/printer_settings_bloc.dart';
import '../bloc/printer_settings/printer_settings_event.dart';
import '../bloc/printer_settings/printer_settings_state.dart';
import '../widgets/printer_settings_body.dart';
import '../widgets/settings_section_card.dart';
import 'label_print_settings_page.dart';
import 'receipt_settings_page.dart';

class PrintSettingsPage extends StatelessWidget {
  const PrintSettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => GetIt.I<PrinterSettingsBloc>()
            ..add(const PrinterSettingsStarted()),
          child: const PrintSettingsPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('พิมพ์และเอกสาร'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.xl.w),
        children: [
          SettingsSectionCard(
            icon: Icons.print_outlined,
            title: 'เครื่องพิมพ์',
            description: 'ใบเสร็จและขนาดกระดาษ',
            child: BlocBuilder<PrinterSettingsBloc, PrinterSettingsState>(
              builder: (context, state) => switch (state) {
                PrinterSettingsInitial() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                PrinterSettingsFailure(:final message) => Text(
                    message,
                    style: AppTypography.bodyM.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                PrinterSettingsReady() => PrinterSettingsBody(state: state),
              },
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          SettingsSectionCard(
            icon: Icons.receipt_outlined,
            title: 'ออกแบบใบเสร็จ',
            description: 'ข้อความ / ทั่วไป / ขนาด + พรีวิว (สไตล์ POSPOS)',
            trailing: CommonButton(
              label: 'เปิด',
              expand: false,
              onPressed: () => unawaited(ReceiptSettingsPage.open(context)),
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          SettingsSectionCard(
            icon: Icons.style_outlined,
            title: 'ป้ายราคา / ป้ายชั้นวาง',
            description: 'โปรไฟล์เลย์เอาต์ PDF สำหรับพิมพ์จากหน้าสินค้า',
            trailing: CommonButton(
              label: 'เปิด',
              expand: false,
              onPressed: () =>
                  unawaited(LabelPrintSettingsPage.open(context)),
            ),
          ),
        ],
      ),
    );
  }
}
